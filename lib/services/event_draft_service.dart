import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../models/event_draft.dart';
import '../utils/image_preparation.dart';
import '../utils/ui_yield.dart';

/// A photo in the form; [path] is set once it is stored with the draft.
class DraftPhoto {
  const DraftPhoto(this.image, {this.path});

  final PreparedImage image;
  final String? path;
}

enum DraftSaveResult {
  saved,

  /// Queued on this device; Firestore sends it once there is a connection.
  savedOffline,

  /// The draft itself is stored, but one or more new photos are not.
  photosFailed,
}

/// Photo paths to store: those in the form, in its order, then photos an API
/// client added since the form was loaded. [known] are the paths the form has
/// seen, so that one it no longer has was removed there.
@visibleForTesting
List<String> mergeDraftPhotoPaths({
  required Iterable<String> stored,
  required List<String> inForm,
  required Set<String> known,
}) => [
  ...inForm,
  for (final path in stored)
    if (!known.contains(path) && !inForm.contains(path)) path,
];

/// Private event drafts of a signed-in user (`users/{uid}/drafts`). A Cloud
/// Function deletes the photos of a deleted draft.
class EventDraftService {
  EventDraftService({FirebaseFirestore? firestore, FirebaseStorage? storage})
    : _firestoreOverride = firestore,
      _storageOverride = storage;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;
  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;

  static const int _maxPhotoBytes = 20 * 1024 * 1024;

  /// A write only completes once the server has it, so without a connection it
  /// would keep the user waiting.
  static const Duration _writeTimeout = Duration(seconds: 10);

  CollectionReference<Map<String, dynamic>> _drafts(String userId) =>
      _firestore.collection('users').doc(userId).collection('drafts');

  String newDraftId(String userId) => _drafts(userId).doc().id;

  /// Last changed first.
  Stream<List<EventDraft>> watchDrafts(String userId) {
    return _drafts(
      userId,
    ).where('kind', isEqualTo: EventDraft.kind).snapshots().map((snapshot) {
      final drafts = [
        for (final doc in snapshot.docs) EventDraft.fromMap(doc.id, doc.data()),
      ];
      // A change still waiting for the server has no time yet: newest.
      final now = DateTime.now();
      drafts.sort((a, b) => (b.updatedAt ?? now).compareTo(a.updatedAt ?? now));
      return drafts;
    });
  }

  /// Null when the draft no longer exists, e.g. because it was submitted.
  Future<EventDraft?> getDraft(String userId, String draftId) async {
    final doc = await _drafts(userId).doc(draftId).get();
    final data = doc.data();
    if (data == null || data['kind'] != EventDraft.kind) return null;
    return EventDraft.fromMap(doc.id, data);
  }

  /// Photos of a draft in order. One that no longer exists is skipped; any
  /// other failure throws, so that saving cannot drop a photo that is there.
  Future<List<DraftPhoto>> loadPhotos(EventDraft draft) async {
    final photos = await Future.wait(
      draft.photoPaths.map((path) async {
        try {
          final bytes = await _storage.ref(path).getData(_maxPhotoBytes);
          if (bytes == null) throw StateError('No data for $path');
          final type = detectContentType(bytes);
          return DraftPhoto(
            PreparedImage(
              bytes: bytes,
              contentType: type.isEmpty ? 'image/jpeg' : type,
            ),
            path: path,
          );
        } on FirebaseException catch (e) {
          if (e.code == 'object-not-found') return null;
          rethrow;
        }
      }),
    );
    return photos.whereType<DraftPhoto>().toList();
  }

  /// Stores the draft first and its new photos after, so a bad connection
  /// costs the photos at most. [onPhotoStored] reports each stored photo, for a
  /// retry to skip it. [knownPhotoPaths] are all stored photos the form has
  /// seen, also removed ones; others stay with the draft. Throws when the draft
  /// itself could not be stored.
  Future<DraftSaveResult> saveDraft(
    String userId,
    EventDraft draft, {
    required bool isNew,
    required List<DraftPhoto> photos,
    required Set<String> knownPhotoPaths,
    void Function(PreparedImage image, String path)? onPhotoStored,
    void Function(int current, int total)? onPhotoProgress,
  }) async {
    final ref = _drafts(userId).doc(draft.id);
    final paths = [for (final photo in photos) photo.path];
    final newPhotoCount = paths.where((path) => path == null).length;

    final fields = <String, dynamic>{
      for (final MapEntry(:key, :value) in draft.toEditableFields().entries)
        key: value ?? FieldValue.delete(),
      'kind': EventDraft.kind,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final stored = await _write(
      _setWithPhotoPaths(
        ref,
        fields,
        paths.whereType<String>().toList(),
        knownPhotoPaths,
      ),
    );
    if (!stored) {
      // The web app keeps no local copy: closing the tab would lose it.
      if (kIsWeb) throw TimeoutException('Draft not stored', _writeTimeout);
      // A transaction needs a connection; a plain write waits for one.
      unawaited(
        ref
            .set({
              ...fields,
              'photoPaths': paths.whereType<String>().toList(),
            }, SetOptions(merge: true))
            .catchError(
              (Object e) =>
                  debugPrint('EventDraftService: queued save failed: $e'),
            ),
      );
      return newPhotoCount == 0
          ? DraftSaveResult.savedOffline
          : DraftSaveResult.photosFailed;
    }

    if (newPhotoCount > 0) {
      try {
        var uploaded = 0;
        for (var i = 0; i < photos.length; i++) {
          if (paths[i] != null) continue;
          onPhotoProgress?.call(++uploaded, newPhotoCount);
          await yieldToUi();
          final image = photos[i].image;
          final path =
              'userDrafts/$userId/${draft.id}/'
              '${DateTime.now().microsecondsSinceEpoch}_$i';
          await _storage
              .ref(path)
              .putData(
                image.bytes,
                SettableMetadata(contentType: image.contentType),
              );
          paths[i] = path;
          onPhotoStored?.call(image, path);
        }
        final linked = await _write(
          _setWithPhotoPaths(
            ref,
            {
              'kind': EventDraft.kind,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            paths.whereType<String>().toList(),
            knownPhotoPaths,
          ),
        );
        if (!linked) return DraftSaveResult.photosFailed;
      } catch (e) {
        debugPrint('EventDraftService: photo upload failed: $e');
        return DraftSaveResult.photosFailed;
      }
    }
    return DraftSaveResult.saved;
  }

  /// Reads the stored photos in the same transaction, so that one an API client
  /// adds at that moment is not lost.
  Future<void> _setWithPhotoPaths(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic> fields,
    List<String> inForm,
    Set<String> known,
  ) => _firestore.runTransaction((transaction) async {
    final data = (await transaction.get(ref)).data();
    final stored = data?['photoPaths'];
    transaction.set(ref, {
      ...fields,
      'photoPaths': mergeDraftPhotoPaths(
        stored: stored is List ? stored.whereType<String>() : const [],
        inForm: inForm,
        known: known,
      ),
    }, SetOptions(merge: true));
  });

  /// False without a connection.
  Future<bool> _write(Future<void> write) async {
    try {
      await write.timeout(_writeTimeout);
      return true;
    } on TimeoutException {
      return false;
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        return false;
      }
      rethrow;
    }
  }

  /// Photos taken out of a draft. A leftover file is harmless: it goes when
  /// the draft does.
  Future<void> deletePhotos(Iterable<String> paths) async {
    for (final path in paths) {
      try {
        await _storage.ref(path).delete();
      } catch (e) {
        debugPrint('EventDraftService: could not delete $path: $e');
      }
    }
  }

  Future<void> deleteDraft(String userId, String draftId) =>
      _drafts(userId).doc(draftId).delete().timeout(_writeTimeout);
}
