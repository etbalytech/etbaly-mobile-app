import 'package:flutter/material.dart';

import '../../../../extensions/context_extension.dart';

class PreparationPage extends StatelessWidget {
  const PreparationPage({
    super.key,
    required this.title,
    required this.intro,
    required this.children,
  });

  final String title;
  final String intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.etbalyColors;
    return Material(
      color: colors.bgMain,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              children: [
                Semantics(
                  header: true,
                  child: Text(title,
                      style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold, color: colors.textMain)),
                ),
                const SizedBox(height: 8),
                Text(intro,
                    style: context.textTheme.bodyMedium
                        ?.copyWith(height: 1.55, color: colors.textMuted)),
                const SizedBox(height: 22),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
