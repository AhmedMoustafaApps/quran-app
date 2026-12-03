import 'package:flutter/material.dart';

class FailureView extends StatelessWidget {
  const FailureView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('تعذر التحميل، تأكد من الاتصال بالإنترنت'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
