import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shows a dialog displaying [error] as selectable text with a Copy button,
/// so users can share the details of a failure.
Future<void> showCopyableErrorDialog(
  BuildContext context, {
  required String title,
  required Object error,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _CopyableErrorDialog(title: title, message: '$error'),
  );
}

class _CopyableErrorDialog extends StatelessWidget {
  const _CopyableErrorDialog({required this.title, required this.message});

  final String title;
  final String message;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: SelectableText(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy, size: 18),
          label: const Text('Copy'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
