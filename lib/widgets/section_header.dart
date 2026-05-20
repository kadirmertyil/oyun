import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Ekranlar arası tutarlı bölüm başlığı.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.action});
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                  color: AppColors.textHi, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, style: const TextStyle(color: AppColors.textMed, fontSize: 12)),
                  ),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Glass benzeri yumuşak bilgi kartı.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.height});
  final Widget child;
  final EdgeInsets padding;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: padding,
      decoration: AppTheme.panelDecoration,
      child: child,
    );
  }
}

/// Üst boşluğu rahatlatan separator
class TopBarSpacer extends StatelessWidget {
  const TopBarSpacer({super.key});
  @override Widget build(BuildContext context) => const SizedBox(height: 12);
}
