import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';

/// Standard page heading inside [AppShell]:
/// - Desktop/Tablet: Web H1 (32/40 Plus Jakarta Sans) + Body subtitle (16/24 Inter)
/// - Mobile: Mobile H1 (28/36 Plus Jakarta Sans) + Body subtitle (16/24 Inter)
/// Optional [trailing] aligns right on desktop/tablet and stacks cleanly on mobile
/// when [stackTrailingOnMobile] is true.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.stackTrailingOnMobile = true,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool stackTrailingOnMobile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isMobile = ResponsiveHelper.isMobile(context);
    final titleStyle = (isMobile ? AppTextStyles.h1Mobile : AppTextStyles.h1)
        .copyWith(color: scheme.onSurface);

    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: titleStyle),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: Dimensions.spaceXs),
          Text(
            subtitle!,
            style: AppTextStyles.body.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );

    if (trailing == null) return textBlock;

    if (isMobile && stackTrailingOnMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          textBlock,
          const SizedBox(height: Dimensions.spaceMd),
          trailing!,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: textBlock),
        const SizedBox(width: Dimensions.spaceMd),
        trailing!,
      ],
    );
  }
}
