import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/storefront/section_config.dart';
import '../../../../themes/app_theme.dart';

/// Collects an email and shows a confirmation - there's no
/// `NewsletterSubscribers` collection defined by either app yet, so this
/// intentionally doesn't persist anything (see storefront plan's
/// "explicitly out of scope" notes).
class NewsletterSection extends StatefulWidget {
  final String shopId;
  final NewsletterSectionConfig config;
  const NewsletterSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  State<NewsletterSection> createState() => _NewsletterSectionState();
}

class _NewsletterSectionState extends State<NewsletterSection> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.config.title, style: Theme.of(context).textTheme.titleMedium),
            if (widget.config.subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(widget.config.subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(hintText: 'Email address'.tr),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_emailController.text.trim().isEmpty) return;
                  BotToast.showText(
                    text: 'Thanks for subscribing!'.tr,
                    duration: 2.seconds,
                  );
                  _emailController.clear();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(widget.config.buttonText),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
