import 'package:flutter/material.dart';

import 'fx.dart';

/// شاشة خطأ موحّدة: رسالة مفهومة وزر واحد للخروج من الحالة السيئة،
/// بدل انهيار التطبيق أو شاشة بيضاء.
class ErrorView extends StatelessWidget {
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final IconData icon;

  const ErrorView({
    super.key,
    this.title = 'حصلت مشكلة',
    required this.message,
    this.actionLabel = 'حاول تاني',
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.icon = Icons.error_outline_rounded,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: GC.bg,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 64, color: GC.orange),
                  const SizedBox(height: 16),
                  Text(title, textAlign: TextAlign.center, style: const TextStyle(color: GC.ink, fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  Text(message, textAlign: TextAlign.center, style: const TextStyle(color: GC.muted, fontSize: 16, fontWeight: FontWeight.w600, height: 1.6)),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: onAction,
                    style: FilledButton.styleFrom(backgroundColor: GC.teal, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
                    child: Text(actionLabel, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  ),
                  if (secondaryLabel != null && onSecondary != null)
                    TextButton(
                      onPressed: onSecondary,
                      child: Text(secondaryLabel!, style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w800)),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}
