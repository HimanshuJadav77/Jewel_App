import 'package:flutter/material.dart';

/// Reusable loading overlay component.
class LoadingOverlayWidget extends StatelessWidget {
  final String? message;
  const LoadingOverlayWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Color(0xFFF4C07A)),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(
              message!,
              style: const TextStyle(color: Color(0xFFF3E5AB), fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }
}
