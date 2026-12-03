import 'package:material_ui/material_ui.dart';

import '../../services/api_client_service.dart';

/// Lets an admin choose what an API key may call. Pops the chosen grants.
class ApiGrantsDialog extends StatefulWidget {
  const ApiGrantsDialog({
    super.key,
    required this.clientName,
    required this.initialGrants,
    required this.confirmLabel,
  });

  final String clientName;
  final Set<ApiGrant> initialGrants;
  final String confirmLabel;

  @override
  State<ApiGrantsDialog> createState() => _ApiGrantsDialogState();
}

class _ApiGrantsDialogState extends State<ApiGrantsDialog> {
  late final Set<ApiGrant> _grants = {...widget.initialGrants};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API grants'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What ${widget.clientName} can read'),
            const SizedBox(height: 8),
            for (final grant in ApiGrant.values)
              CheckboxListTile(
                title: Text(grant.label),
                subtitle: Text(grant.description),
                value: _grants.contains(grant),
                onChanged: (selected) => setState(() {
                  if (selected ?? false) {
                    _grants.add(grant);
                  } else {
                    _grants.remove(grant);
                  }
                }),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
            if (_grants.isEmpty) ...[
              const SizedBox(height: 8),
              const Text('With no grants, every call is refused.'),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_grants),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
