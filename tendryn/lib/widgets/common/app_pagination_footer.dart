import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/widgets/common/app_button.dart';

/// Shared pagination footer across Desktop, Tablet, and Mobile:
/// - Desktop/Tablet: tabular range summary on left + numeric page pills on right.
/// - Mobile: full-width Previous / Next [AppButton] pair (with optional range summary).
class AppPaginationFooter extends StatelessWidget {
  const AppPaginationFooter({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageSelected,
    this.rangeLabel,
    this.onPrevious,
    this.onNext,
    this.showMobileRange = false,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageSelected;
  final String? rangeLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool showMobileRange;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isMobile = ResponsiveHelper.isMobile(context);
    final safeTotal = totalPages < 1 ? 1 : totalPages;
    final canPrev = currentPage > 1;
    final canNext = currentPage < safeTotal;
    final handlePrev = canPrev ? (onPrevious ?? () => onPageSelected(currentPage - 1)) : null;
    final handleNext = canNext ? (onNext ?? () => onPageSelected(currentPage + 1)) : null;

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showMobileRange && rangeLabel != null) ...[
            Text(
              rangeLabel!,
              textAlign: TextAlign.center,
              style: AppTextStyles.tabular(
                AppTextStyles.caption.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: Dimensions.spaceSm),
          ],
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: 'Previous',
                  onPressed: handlePrev,
                  expand: true,
                ),
              ),
              const SizedBox(width: Dimensions.spaceSm),
              Expanded(
                child: AppButton.primary(
                  label: 'Next',
                  onPressed: handleNext,
                  expand: true,
                ),
              ),
            ],
          ),
        ],
      );
    }

    final pages = _visiblePages(safeTotal, currentPage);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: Dimensions.spaceSm,
      spacing: Dimensions.spaceMd,
      children: [
        if (rangeLabel != null)
          Text(
            rangeLabel!,
            style: AppTextStyles.tabular(
              AppTextStyles.caption.copyWith(color: scheme.onSurfaceVariant),
            ),
          )
        else
          const SizedBox.shrink(),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _NavTextLink(
              label: 'Previous',
              enabled: canPrev,
              onTap: handlePrev,
            ),
            const SizedBox(width: 8),
            for (var i = 0; i < pages.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              if (pages[i] == null)
                Container(
                  width: 40,
                  height: Dimensions.buttonMinHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(Dimensions.radiusControl),
                    border: Border.all(
                      color: scheme.outline,
                      width: Dimensions.strokeDivider,
                    ),
                  ),
                  child: Text(
                    '...',
                    style: AppTextStyles.caption.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                _PageNumberButton(
                  page: pages[i]!,
                  isActive: pages[i] == currentPage,
                  onTap: () => onPageSelected(pages[i]!),
                ),
            ],
            const SizedBox(width: 8),
            _NavTextLink(
              label: 'Next',
              enabled: canNext,
              onTap: handleNext,
            ),
          ],
        ),
      ],
    );
  }

  List<int?> _visiblePages(int total, int current) {
    if (total <= 5) {
      return [for (var i = 1; i <= total; i++) i];
    }
    if (current <= 3) {
      return [1, 2, 3, null, total];
    }
    if (current >= total - 2) {
      return [1, null, total - 2, total - 1, total];
    }
    return [1, null, current - 1, current, current + 1, null, total];
  }
}

class _NavTextLink extends StatelessWidget {
  const _NavTextLink({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: Dimensions.buttonMinHeight,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(Dimensions.radiusControl),
            border: Border.all(
              color: scheme.outline,
              width: Dimensions.strokeDivider,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(
              fontSize: 13.5,
              color: enabled ? scheme.primary : Theme.of(context).disabledColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageNumberButton extends StatelessWidget {
  const _PageNumberButton({
    required this.page,
    required this.isActive,
    required this.onTap,
  });

  final int page;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: page >= 10 ? 44 : 40,
          height: Dimensions.buttonMinHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? scheme.primary : scheme.surface,
            borderRadius: BorderRadius.circular(Dimensions.radiusControl),
            border: Border.all(
              color: isActive ? scheme.primary : scheme.outline,
              width: Dimensions.strokeDivider,
            ),
          ),
          child: Text(
            '$page',
            style: AppTextStyles.tabular(
              AppTextStyles.label.copyWith(
                fontSize: 13.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
