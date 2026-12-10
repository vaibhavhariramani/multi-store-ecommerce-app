import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/app_theme.dart';

/// One consistent "couldn't load this" layout for failed fetches - never
/// surfaces the raw exception, always offers a retry.
class AppErrorState extends StatelessWidget {
  final String? title;
  final String? message;
  final VoidCallback onRetry;
  final bool offline;

  const AppErrorState({
    Key? key,
    this.title,
    this.message,
    required this.onRetry,
    this.offline = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
              size: 40,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              (title ?? (offline ? "You're offline" : 'Something went wrong')).tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              (message ??
                      (offline
                          ? 'Check your connection and try again.'
                          : "We couldn't load this. Please try again."))
                  .tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).disabledColor,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onRetry,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                child: Text('Try Again'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
