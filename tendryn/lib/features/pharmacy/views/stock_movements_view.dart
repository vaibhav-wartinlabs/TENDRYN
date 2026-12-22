import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_detail_panels.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens Stock movements page inside [AppShell] with bottom navigation and
/// mobile brand header hidden on Tablet & Mobile.
void openStockMovementsPage(
  BuildContext context, {
  String? medicineId,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.stockMovements),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.pharmacyStock,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: StockMovementsView(
          medicineId: medicineId,
          onClose: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class StockMovementsView extends StatelessWidget {
  const StockMovementsView({
    super.key,
    this.medicineId,
    this.onClose,
  });

  final String? medicineId;
  final VoidCallback? onClose;

  static const _subtitle =
      'Read-only history of quantity changes. Movements cannot be edited or deleted.';

  VoidCallback _resolveClose(BuildContext context) {
    return onClose ?? () => Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = StockController.to;
    final handleClose = _resolveClose(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);

    final listContent = Obx(() {
      final list = controller.movementsForMedicine(medicineId);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isDesktop && !isTablet) ...[
            Text(
              _subtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'Recent movements',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${list.length} movements · demo receipt dated 31 Oct 2026',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.spaceSm + 4),
          for (final movement in list) ...[
            _MovementCard(
              movement: movement,
              isMobile: !isDesktop && !isTablet,
              onView: () => showMovementDetailPanel(context, movement: movement),
            ),
            const SizedBox(height: Dimensions.spaceSm + 4),
          ],
          const StockNoticeBanner(
            variant: StockBannerVariant.info,
            message: 'No delete or edit actions are available on movement history.',
          ),
        ],
      );
    });

    if (isDesktop) {
      final content = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.pageMarginDesktop,
          vertical: Dimensions.pageSectionGap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StockBackPill(onTap: handleClose),
            const SizedBox(height: Dimensions.spaceMd),
            const AppPageHeader(
              title: 'Stock movements',
              subtitle: _subtitle,
            ),
            const SizedBox(height: Dimensions.spaceLg),
            listContent,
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
            title: 'Stock movements',
            subtitle: isTablet ? _subtitle : null,
            onBack: handleClose,
            horizontalPadding: isTablet
                ? Dimensions.pageMarginTablet
                : Dimensions.pageMarginMobile,
            backButtonSize: isTablet ? 44 : 38,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet
                      ? Dimensions.pageMarginTablet
                      : Dimensions.pageMarginMobile,
                  vertical: 20,
                ),
                child: listContent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovementCard extends StatelessWidget {
  const _MovementCard({
    required this.movement,
    required this.isMobile,
    required this.onView,
  });

  final StockMovementModel movement;
  final bool isMobile;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final qtyColor = movement.qtyChange.startsWith('+')
        ? AppColors.feedbackSuccess
        : AppColors.textPrimary;

    return StockCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  movement.timestamp,
                  style: AppTextStyles.tabular(
                    AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: onView,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'View',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.brandPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16, color: AppColors.borderDefault),
          if (isMobile) ...[
            _twoColRow(
              StockFieldMetric(label: 'Medicine', value: movement.medicineLabel),
              StockFieldMetric(label: 'Batch', value: movement.batchCode),
            ),
            const SizedBox(height: 10),
            _twoColRow(
              StockFieldMetric(label: 'Type', value: movement.type),
              StockFieldMetric(
                label: 'Qty change',
                value: movement.qtyChange,
                valueColor: qtyColor,
              ),
            ),
            const SizedBox(height: 10),
            _twoColRow(
              StockFieldMetric(label: 'Location', value: movement.location),
              StockFieldMetric(label: 'Staff', value: movement.staff),
            ),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: StockFieldMetric(
                    label: 'Medicine',
                    value: movement.medicineLabel,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: StockFieldMetric(
                    label: 'Batch',
                    value: movement.batchCode,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StockFieldMetric(label: 'Type', value: movement.type),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StockFieldMetric(
                    label: 'Qty change',
                    value: movement.qtyChange,
                    valueColor: qtyColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: StockFieldMetric(
                    label: 'Location',
                    value: movement.location,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: StockFieldMetric(label: 'Staff', value: movement.staff),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _twoColRow(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }
}
