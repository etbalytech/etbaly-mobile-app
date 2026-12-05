import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../routing/app_routes.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('privacy.title')),
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                for (final section in [
                  'application',
                  'contact',
                  'device',
                  'sharing',
                  'rights'
                ]) ...[
                  Semantics(
                    header: true,
                    child: Text(context.tr('privacy.$section.heading'),
                        style: textTheme.titleLarge),
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr('privacy.$section.body'),
                      style: textTheme.bodyLarge),
                  const SizedBox(height: 24),
                ],
                const SelectableText('support@etba3ly-dm.com'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
