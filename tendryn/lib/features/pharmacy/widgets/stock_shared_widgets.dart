import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

enum StockBannerVariant { info, warning, error, success }

/// Soft-tinted status badge pill matching Tendryn Stock and Batch screens.
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.badgePaddingX,
        vertical: Dimensions.badgePaddingY,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusPill),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Reusable contextual banner for info notes, expiry warnings, offline status,
/// sync conflicts, and expired batch alerts.
class StockNoticeBanner extends StatelessWidget {
  const StockNoticeBanner({
    super.key,
    required this.message,
    this.title,
    this.variant = StockBannerVariant.info,
    this.icon,
  });

  final String? title;
  final String message;
  final StockBannerVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, defaultIcon) = switch (variant) {
      StockBannerVariant.info => (
          AppColors.feedbackInfoTint,
          AppColors.infoBorder,
          AppColors.feedbackInfo,
          AppIcons.info,
        ),
      StockBannerVariant.warning => (
          AppColors.feedbackWarningTint,
          AppColors.warningAlertBorder,
          AppColors.feedbackWarning,
          AppIcons.alert,
        ),
      StockBannerVariant.error => (
          AppColors.statusCancelledTint,
          AppColors.errorAlertBorder,
          AppColors.safetyCriticalText,
          AppIcons.conflict,
        ),
      StockBannerVariant.success => (
          AppColors.feedbackSuccessTint,
          AppColors.borderActiveTint,
          AppColors.feedbackSuccess,
          AppIcons.circleCheck,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment:
            title != null ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: title != null ? 2 : 0),
            child: Icon(icon ?? defaultIcon, size: 18, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: title != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title!,
                        style: AppTextStyles.label.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: AppTextStyles.bodySmall.copyWith(color: fg),
                      ),
                    ],
                  )
                : Text(
                    message,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Desktop teal-tinted `< Back to Stock` pill matching pharmacy sub-views.
class StockBackPill extends StatelessWidget {
  const StockBackPill({
    super.key,
    required this.onTap,
    this.label = 'Back to Stock',
  });

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.brandTint,
      borderRadius: BorderRadius.circular(Dimensions.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                AppIcons.chevronLeft,
                size: 16,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White bordered square `<` button shown in Tablet/Mobile sub-page headers.
class StockBoxedBackButton extends StatelessWidget {
  const StockBoxedBackButton({
    super.key,
    required this.onTap,
    this.size = 40,
  });

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: const Center(
            child: Icon(
              AppIcons.chevronLeft,
              size: 20,
              color: AppColors.brandPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Standard white top header bar for Tablet and Mobile Stock sub-pages.
class StockSubPageHeader extends StatelessWidget {
  const StockSubPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.onBack,
    this.horizontalPadding = 16,
    this.backButtonSize = 40,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final double horizontalPadding;
  final double backButtonSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            StockBoxedBackButton(onTap: onBack, size: backButtonSize),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White bordered surface card matching Tendryn card tokens.
class StockCard extends StatelessWidget {
  const StockCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.borderColor = AppColors.borderDefault,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Dimensions.radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

/// Stacked small label above prominent value used in Stock detail & list cards.
class StockFieldMetric extends StatelessWidget {
  const StockFieldMetric({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.fontSize = 14,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.tabular(
            AppTextStyles.label.copyWith(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Read-only key-value summary card used in Batch details & Movement detail.
class StockKeyValueCard extends StatelessWidget {
  const StockKeyValueCard({super.key, required this.rows});

  final List<({String label, String value, Color? valueColor})> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.backgroundApp,
        borderRadius: BorderRadius.circular(Dimensions.radius),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    rows[i].label,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.tabular(
                      AppTextStyles.label.copyWith(
                        fontWeight: FontWeight.w500,
                        color: rows[i].valueColor ?? AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared form field decoration across Receive, Adjust, Transfer, and Stocktake panels.
InputDecoration stockInputDecoration({bool hasError = false}) {
  final borderColor =
      hasError ? AppColors.fieldErrorBorder : AppColors.borderDefault;
  final focusedColor =
      hasError ? AppColors.fieldErrorBorder : AppColors.brandPrimary;
  return InputDecoration(
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusControl),
      borderSide: BorderSide(color: borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusControl),
      borderSide: BorderSide(color: focusedColor, width: 1.5),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusControl),
      borderSide: const BorderSide(color: AppColors.borderDefault),
    ),
  );
}

/// Opens a Stock panel in the right responsive container:
/// - Desktop: 460px right-side drawer
/// - Tablet: full page inside [AppShell] with bottom navigation hidden
/// - Mobile: 90% modal bottom sheet
Future<T?> showStockResponsivePanel<T>(
  BuildContext context, {
  required String routeName,
  required Widget Function(BuildContext ctx, VoidCallback close) builder,
}) {
  if (ResponsiveHelper.isDesktop(context)) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: AppColors.scrim,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: Colors.white,
          elevation: 8,
          child: SizedBox(
            width: Dimensions.drawerWidth,
            height: MediaQuery.of(ctx).size.height,
            child: SafeArea(
              child: builder(ctx, () => Navigator.of(ctx).pop()),
            ),
          ),
        ),
      ),
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final offset = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        return SlideTransition(position: offset, child: child);
      },
    );
  }

  if (ResponsiveHelper.isTablet(context)) {
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        settings: RouteSettings(name: routeName),
        pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
          route: AppRoutes.pharmacyStock,
          hideBottomNavigation: true,
          hideMobileHeader: true,
          child: builder(ctx, () => Navigator.of(ctx).pop()),
        ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.scrim,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: FractionallySizedBox(
        heightFactor: 0.90,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Dimensions.radiusModalTop),
            ),
          ),
          child: SafeArea(
            top: false,
            child: builder(ctx, () => Navigator.of(ctx).pop()),
          ),
        ),
      ),
    ),
  );
}

/// Shared layout shell inside [showStockResponsivePanel]:
/// renders a Tablet boxed-back white bar, or Desktop/Mobile close-X header,
/// scrollable content body, and optional pinned footer bar.
class StockPanelScaffold extends StatelessWidget {
  const StockPanelScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.onClose,
    required this.body,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onClose;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTablet(context);
    if (isTablet) {
      return Scaffold(
        backgroundColor: AppColors.backgroundApp,
        body: Column(
          children: [
            StockSubPageHeader(
              title: title,
              subtitle: subtitle,
              onBack: onClose,
              horizontalPadding: Dimensions.pageMarginTablet,
              backButtonSize: 44,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.pageMarginTablet,
                  vertical: 20,
                ),
                child: body,
              ),
            ),
            if (footer != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.pageMarginTablet,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: AppColors.borderDefault),
                  ),
                ),
                child: SafeArea(top: false, child: footer!),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                tooltip: 'Close',
                icon: const Icon(
                  AppIcons.close,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.borderDefault),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: body,
          ),
        ),
        if (footer != null)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
            child: footer,
          ),
      ],
    );
  }
}
