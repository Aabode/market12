import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';

/// Returns true only when the owner explicitly confirms deletion.
Future<bool?> deleteAdDiaglog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: TextWidget(
        text: 'Delete this advertisement?',
        fontWeight: FontWeight.w700,
      ),
      content: TextWidget(
        text: 'This action cannot be undone.',
        fontSize: 14,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: TextWidget(text: 'Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Yes', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}
