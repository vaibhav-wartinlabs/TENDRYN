import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/features/pharmacy/views/create_po_view.dart';
import 'package:tendryn/features/pharmacy/views/stock_movements_view.dart';
import 'package:tendryn/features/pharmacy/widgets/adjust_stock_panel.dart';
import 'package:tendryn/features/pharmacy/widgets/receive_stock_panel.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_detail_panels.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/features/pharmacy/widgets/transfer_stock_panel.dart';
import 'package:tendryn/routes/app_navigation.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens Medicine stock details inside [AppShell] with bottom navigation and
/// mobile brand header hidden on Tablet & Mobile.
void openMedicineStockDetailsPage(
  BuildContext context, {
  required StockMedicineModel medicine,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.medicineStockDetails),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.pharmacyStock,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: MedicineStockDetailsView(
          medicine: medicine,
          onClose: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class MedicineStockDetailsView extends StatelessWidget {
  const MedicineStockDetailsView({
    super.key,
    required this.medicine,
    this.onClose,
  });

  final StockMedicineModel medicine;
  final VoidCallback? onClose;

  VoidCallback _resolveClose(BuildContext context) {
    return onClose ?? () => Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = StockController.to;
    final handleClose = _resolveClose(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);

    return Obx(() {
      final current = controller.resolveMedicine(medicine);
      final subtitle = '${current.fullTitle} — inventory, batches, and actions.';

      void onReceive() =>
          showReceiveStockPanel(context, initialMedicine: current);
      void onAdjust() =>
          showAdjustStockPanel(context, initialMedicine: current);
      void onTransfer() =>
          showTransferStockPanel(context, initialMedicine: current);
      void onViewMovements() =>
          openStockMovementsPage(context, medicineId: current.id);

      final bodyColumn = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._buildStatusBanner(current),
          _MedicineOverviewCard(
            medicine: current,
            isMobile: !isDesktop && !isTablet,
          ),
          const SizedBox(height: Dimensions.spaceSm + 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton.secondary(
                label: 'View Suppliers',
                height: 40,
                onPressed: () =>
                    AppNavigation.goTo(AppRoutes.pharmacySuppliers),
              ),
              AppButton.primary(
                label: 'Create Purchase Order',
                height: 40,
                onPressed: () => openCreatePurchaseOrderPage(
                  context,
                  initialMedicine: current,
                  startedFromStock: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.spaceMd),
          _BatchesCard(
            medicine: current,
            isDesktop: isDesktop,
            isMobile: !isDesktop && !isTablet,
            onViewBatch: (batch) => showBatchDetailsPanel(
              context,
              medicine: current,
              batch: batch,
            ),
          ),
          if (!isDesktop && !isTablet) ...[
            const SizedBox(height: 20),
            AppButton.primary(
              label: 'View Movements',
              expand: true,
              height: Dimensions.buttonMinHeight,
              onPressed: onViewMovements,
            ),
            const SizedBox(height: 10),
            AppButton.secondary(
              label: 'Adjust',
              expand: true,
              height: Dimensions.buttonMinHeight,
              onPressed: onAdjust,
            ),
            const SizedBox(height: 10),
            AppButton.secondary(
              label: 'Receive',
              expand: true,
              height: Dimensions.buttonMinHeight,
              onPressed: onReceive,
            ),
          ],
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
              StockBackPill(onTap: handleClose),
              const SizedBox(height: Dimensions.spaceMd),
              AppPageHeader(
                title: 'Medicine stock details',
                subtitle: subtitle,
                trailing: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppButton.secondary(
                      label: 'Receive',
                      height: Dimensions.buttonMinHeight,
                      onPressed: onReceive,
                    ),
                    AppButton.secondary(
                      label: 'Adjust',
                      height: Dimensions.buttonMinHeight,
                      onPressed: onAdjust,
                    ),
                    AppButton.secondary(
                      label: 'Transfer',
                      height: Dimensions.buttonMinHeight,
                      onPressed: onTransfer,
                    ),
                    AppButton.primary(
                      label: 'View Movements',
                      height: Dimensions.buttonMinHeight,
                      onPressed: onViewMovements,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Dimensions.spaceLg),
              bodyColumn,
            ],
          ),
        );
        if (Scaffold.maybeOf(context) != null) return content;
        return Scaffold(
          backgroundColor: AppColors.backgroundApp,
          body: SafeArea(child: content),
        );
      }

      if (isTablet) {
        return Scaffold(
          backgroundColor: AppColors.backgroundApp,
          body: Column(
            children: [
              StockSubPageHeader(
                title: 'Medicine stock details',
                subtitle: subtitle,
                onBack: handleClose,
                horizontalPadding: Dimensions.pageMarginTablet,
                backButtonSize: 44,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.pageMarginTablet,
                    vertical: 20,
                  ),
                  child: bodyColumn,
                ),
              ),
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
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppButton.secondary(
                              label: 'Transfer',
                              height: Dimensions.buttonMinHeight,
                              expand: true,
                              onPressed: onTransfer,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton.primary(
                              label: 'View Movements',
                              height: Dimensions.buttonMinHeight,
                              expand: true,
                              onPressed: onViewMovements,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton.secondary(
                              label: 'Receive',
                              height: Dimensions.buttonMinHeight,
                              expand: true,
                              onPressed: onReceive,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton.secondary(
                              label: 'Adjust',
                              height: Dimensions.buttonMinHeight,
                              expand: true,
                              onPressed: onAdjust,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Scaffold(
        backgroundColor: AppColors.backgroundApp,
        body: Column(
          children: [
            StockSubPageHeader(
              title: 'Medicine stock details',
              onBack: handleClose,
              horizontalPadding: Dimensions.pageMarginMobile,
              backButtonSize: 38,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Dimensions.pageMarginMobile),
                  child: bodyColumn,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  List<Widget> _buildStatusBanner(StockMedicineModel m) {
    final Widget? banner = switch (m.status) {
      MedicineStockStatus.expiringSoon => StockNoticeBanner(
          variant: StockBannerVariant.warning,
          title: 'Expiring soon',
          message:
              'Nearest in-date expiry is ${m.nearestExpiry} (within 90 days). Available quantity is above the reorder level of ${m.reorderLevel}.',
        ),
      MedicineStockStatus.lowStock => StockNoticeBanner(
          variant: StockBannerVariant.warning,
          title: 'Low stock',
          message:
              'Available quantity (${m.availableQty}) is at or below the reorder level of ${m.reorderLevel}.',
        ),
      MedicineStockStatus.outOfStock => StockNoticeBanner(
          variant: StockBannerVariant.error,
          title: 'Out of stock',
          message:
              'No stock available at ${m.location}. Receive incoming stock to replenish.',
        ),
      MedicineStockStatus.inStock => null,
    };
    if (banner == null) return const [];
    return [banner, const SizedBox(height: Dimensions.spaceMd)];
  }
}

class _MedicineOverviewCard extends StatelessWidget {
  const _MedicineOverviewCard({
    required this.medicine,
    required this.isMobile,
  });

  final StockMedicineModel medicine;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = medicine.status.badgeColors;
    return StockCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Medicine',
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              StockStatusBadge(
                label: medicine.status.label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (isMobile) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StockFieldMetric(
                    label: 'Medicine',
                    value: medicine.fullTitle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StockFieldMetric(
                    label: 'Form',
                    value: medicine.form,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            StockFieldMetric(
              label: 'Stock location',
              value: medicine.location,
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StockFieldMetric(
                    label: 'Medicine',
                    value: medicine.fullTitle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StockFieldMetric(
                    label: 'Stock location',
                    value: medicine.location,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StockFieldMetric(
                    label: 'Form',
                    value: medicine.form,
                  ),
                ),
              ],
            ),
          const Divider(height: 24, color: AppColors.borderDefault),
          Row(
            children: [
              Expanded(
                child: StockFieldMetric(
                  label: 'Available',
                  value: '${medicine.availableQty}',
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StockFieldMetric(
                  label: 'Reorder level',
                  value: '${medicine.reorderLevel}',
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StockFieldMetric(
                  label: 'Active batches',
                  value: '${medicine.activeBatchesCount}',
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BatchesCard extends StatelessWidget {
  const _BatchesCard({
    required this.medicine,
    required this.isDesktop,
    required this.isMobile,
    required this.onViewBatch,
  });

  final StockMedicineModel medicine;
  final bool isDesktop;
  final bool isMobile;
  final ValueChanged<StockBatchModel> onViewBatch;

  @override
  Widget build(BuildContext context) {
    final batches = medicine.batches;

    return StockCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Batches',
            style: AppTextStyles.h3.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Expired batches are listed for history and cannot be used for dispensing, transfer, or adjustment that would issue stock.',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          if (batches.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(Dimensions.radiusControl),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Text(
                'No batches recorded for this medicine yet.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else if (isMobile)
            for (var i = 0; i < batches.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _MobileBatchCard(
                batch: batches[i],
                onViewBatch: () => onViewBatch(batches[i]),
              ),
            ]
          else ...[
            _BatchTableHeader(),
            const SizedBox(height: 8),
            for (var i = 0; i < batches.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _DesktopTabletBatchRow(
                batch: batches[i],
                isDesktop: isDesktop,
                onViewBatch: () => onViewBatch(batches[i]),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _BatchTableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final headerStyle = AppTextStyles.caption.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('Batch', style: headerStyle)),
          Expanded(flex: 2, child: Text('Available Qty', style: headerStyle)),
          Expanded(flex: 2, child: Text('Expiry', style: headerStyle)),
          Expanded(flex: 2, child: Text('Status', style: headerStyle)),
          Expanded(flex: 2, child: Text('Action', style: headerStyle)),
        ],
      ),
    );
  }
}

class _DesktopTabletBatchRow extends StatelessWidget {
  const _DesktopTabletBatchRow({
    required this.batch,
    required this.isDesktop,
    required this.onViewBatch,
  });

  final StockBatchModel batch;
  final bool isDesktop;
  final VoidCallback onViewBatch;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = batch.status.pillColors;
    final rowBg = batch.isExpired ? AppColors.statusCancelledTint : Colors.white;
    final rowBorder = batch.isExpired
        ? AppColors.errorAlertBorder
        : AppColors.borderDefault;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: rowBg,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: rowBorder),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              batch.batchCode,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${batch.availableQty}',
              style: AppTextStyles.tabular(
                AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              batch.expiryDate,
              style: AppTextStyles.tabular(
                AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StockStatusBadge(
                label: batch.status.label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: isDesktop
                  ? OutlinedButton(
                      onPressed: onViewBatch,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('View Batch'),
                    )
                  : TextButton(
                      onPressed: onViewBatch,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'View Batch',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileBatchCard extends StatelessWidget {
  const _MobileBatchCard({
    required this.batch,
    required this.onViewBatch,
  });

  final StockBatchModel batch;
  final VoidCallback onViewBatch;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = batch.status.pillColors;
    final rowBg = batch.isExpired ? AppColors.statusCancelledTint : Colors.white;
    final rowBorder = batch.isExpired
        ? AppColors.errorAlertBorder
        : AppColors.borderDefault;

    return StockCard(
      color: rowBg,
      borderColor: rowBorder,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  batch.batchCode,
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StockStatusBadge(
                label: batch.status.label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StockFieldMetric(
                  label: 'Available Qty',
                  value: '${batch.availableQty}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StockFieldMetric(
                  label: 'Expiry',
                  value: batch.expiryDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton.secondary(
            label: 'View Batch',
            expand: true,
            height: 40,
            onPressed: onViewBatch,
          ),
        ],
      ),
    );
  }
}
