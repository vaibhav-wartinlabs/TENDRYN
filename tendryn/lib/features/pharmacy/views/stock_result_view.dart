import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens a reusable Stock result page (Stock received, Receive failed,
/// Adjustment completed/approval, Stocktake submitted/approval/failed,
/// Transfer confirmation) with bottom nav hidden on Tablet & Mobile.
void openStockResultPage(
  BuildContext context, {
  required StockResultConfig config,
  bool replaceCurrent = false,
  NavigatorState? navigator,
}) {
  final nav = navigator ?? Navigator.of(context);
  final route = PageRouteBuilder<void>(
    settings: const RouteSettings(name: AppRoutes.stockResult),
    pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
      route: AppRoutes.pharmacyStock,
      hideBottomNavigation: true,
      hideMobileHeader: true,
      child: StockResultView(
        config: config,
        onBack: () => Navigator.of(ctx).pop(),
      ),
    ),
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
  if (replaceCurrent) {
    nav.pushReplacement<void, void>(route);
  } else {
    nav.push<void>(route);
  }
}

class StockResultConfig {
  const StockResultConfig({
    required this.title,
    required this.subtitle,
    required this.bannerVariant,
    required this.bannerTitle,
    required this.bannerMessage,
    required this.rows,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.backLabel = 'Back to Stock',
    this.placePrimaryInHeader = false,
  });

  final String title;
  final String subtitle;
  final StockBannerVariant bannerVariant;
  final String bannerTitle;
  final String bannerMessage;
  final List<({String label, String value, Color? valueColor})> rows;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String backLabel;
  final bool placePrimaryInHeader;
}

class StockResultView extends StatelessWidget {
  const StockResultView({
    super.key,
    required this.config,
    this.onBack,
  });

  final StockResultConfig config;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);
    final handleBack = onBack ?? () => Navigator.of(context).maybePop();

    final summaryContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StockNoticeBanner(
          variant: config.bannerVariant,
          title: config.bannerTitle,
          message: config.bannerMessage,
        ),
        const SizedBox(height: Dimensions.spaceMd),
        StockKeyValueCard(rows: config.rows),
      ],
    );

    if (isDesktop) {
      final content = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.pageMarginDesktop,
          vertical: Dimensions.pageSectionGap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StockBackPill(onTap: handleBack, label: config.backLabel),
            const SizedBox(height: Dimensions.spaceMd),
            AppPageHeader(
              title: config.title,
              subtitle: config.subtitle,
              trailing: config.placePrimaryInHeader
                  ? AppButton.primary(
                      label: config.primaryLabel,
                      height: Dimensions.buttonMinHeight,
                      onPressed: config.onPrimary,
                    )
                  : null,
            ),
            const SizedBox(height: Dimensions.spaceLg),
            summaryContent,
            if (!config.placePrimaryInHeader) ...[
              const SizedBox(height: 20),
              _buildActionButtons(),
            ],
          ],
        ),
      );
      if (Scaffold.maybeOf(context) != null) return content;
      return Scaffold(
        backgroundColor: AppColors.backgroundApp,
        body: SafeArea(child: content),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundApp,
      body: Column(
        children: [
          StockSubPageHeader(
            title: config.title,
            subtitle: isTablet ? config.subtitle : null,
            onBack: handleBack,
            horizontalPadding: isTablet
                ? Dimensions.pageMarginTablet
                : Dimensions.pageMarginMobile,
            backButtonSize: isTablet ? 44 : 38,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet
                    ? Dimensions.pageMarginTablet
                    : Dimensions.pageMarginMobile,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isTablet) ...[
                    Text(
                      config.subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: Dimensions.spaceMd),
                  ],
                  summaryContent,
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet
                  ? Dimensions.pageMarginTablet
                  : Dimensions.pageMarginMobile,
              vertical: 14,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
            child: SafeArea(
              top: false,
              child: _buildActionButtons(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    if (config.secondaryLabel == null || config.onSecondary == null) {
      return AppButton.primary(
        label: config.primaryLabel,
        expand: true,
        height: Dimensions.buttonMinHeight,
        onPressed: config.onPrimary,
      );
    }

    return Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: config.secondaryLabel!,
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: config.onSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: config.primaryLabel,
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: config.onPrimary,
          ),
        ),
      ],
    );
  }
}
