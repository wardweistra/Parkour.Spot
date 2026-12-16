import Flutter
import UIKit

/// Tells Flutter about screen areas the system covers that `safeAreaInsets` leave out.
///
/// On iPhone Duo's outer display the clock, battery and connection pill sits in the
/// top-right corner. iOS reports it as an occlusion region (iOS 27.1+) instead of a
/// safe-area inset, and the Flutter engine reads only the safe area, so the app would
/// otherwise draw controls underneath it. `lib/services/reserved_regions.dart` reads these.
class RunnerViewController: FlutterViewController {
  private lazy var channel = FlutterMethodChannel(
    name: "parkour_spot/reserved_regions",
    binaryMessenger: binaryMessenger
  )
  private var sent: [[String: Double]] = []

  override func viewDidLoad() {
    super.viewDidLoad()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self, call.method == "get" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(self.occlusionRegions())
    }
  }

  // UIKit calls this again when the regions change: reading them here opts in
  // to automatic observation tracking.
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    let regions = occlusionRegions()
    guard regions != sent else { return }
    sent = regions
    channel.invokeMethod("update", arguments: regions)
  }

  /// Active occlusion regions in points, in the Flutter view's coordinates,
  /// including the margins UIKit asks interactive content to keep clear.
  private func occlusionRegions() -> [[String: Double]] {
    guard #available(iOS 27.1, *) else { return [] }
    return view.reservedRegions(kind: .occlusion).filter(\.isActive).map { region in
      [
        "left": region.frame.minX,
        "top": region.frame.minY,
        "right": region.frame.maxX,
        "bottom": region.frame.maxY,
      ]
    }
  }
}
