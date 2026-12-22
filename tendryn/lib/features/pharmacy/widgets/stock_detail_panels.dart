import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/widgets/common/app_button.dart';

/// Opens the read-only Batch details view:
/// Desktop right drawer, Tablet full-page without bottom nav, Mobile sheet.
Future<void> showBatchDetailsPanel(
  BuildContext context, {
  required StockMedicineModel medicine,
  required StockBatchModel batch,
}) {
  return showStockResponsivePanel<void>(
    context,
    routeName: '/pharmacy/stock/batch-details',
    builder: (ctx, close) => _BatchDetailsPanel(
      medicine: medicine,
      batch: batch,
      onClose: close,
    ),
  );
}

class _BatchDetailsPanel extends StatelessWidget {
  const _BatchDetailsPanel({
    required this.medicine,
    required this.batch,
    required this.onClose,
  });

  final StockMedicineModel medicine;
  final StockBatchModel batch;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isExpired = batch.isExpired;
    final (_, statusColor) = batch.status.pillColors;

    return StockPanelScaffold(
      title: 'Batch details',
      subtitle: '${medicine.fullTitle} · history is read-only.',
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isExpired) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.error,
              title: 'Expired batch — not usable',
              message:
                  '${batch.batchCode} expired on ${batch.expiryDate}. Expired batches cannot be used for dispensing, receiving against, transfer, or issue adjustments.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          StockKeyValueCard(
            rows: [
              (label: 'Batch', value: batch.batchCode, valueColor: null),
              (label: 'Expiry', value: batch.expiryDate, valueColor: null),
              (
                label: 'Available',
                value: '${batch.availableQty}',
                valueColor: null,
              ),
              (label: 'Location', value: batch.location, valueColor: null),
              (
                label: 'Status',
                value: batch.status.detailStatusLabel,
                valueColor: statusColor,
              ),
            ],
          ),
          if (batch.status == BatchStatus.expiringSoon) ...[
            const SizedBox(height: Dimensions.spaceMd),
            StockNoticeBanner(
              variant: StockBannerVariant.warning,
              title: 'Expiring within 90 days',
              message:
                  'This batch remains usable until ${batch.expiryDate}. It is included in available stock.',
            ),
          ],
          const SizedBox(height: Dimensions.spaceMd),
          StockNoticeBanner(
            variant: StockBannerVariant.info,
            message: isExpired
                ? 'This quantity is excluded from available stock (${medicine.availableQty}). Batch history cannot be edited.'
                : 'Batch history cannot be edited or deleted from this view.',
          ),
        ],
      ),
      footer: AppButton.secondary(
        label: 'Close',
        expand: true,
        height: Dimensions.buttonMinHeight,
        onPressed: onClose,
      ),
    );
  }
}

/// Opens the read-only Movement detail view:
/// Desktop right drawer, Tablet full-page without bottom nav, Mobile sheet.
Future<void> showMovementDetailPanel(
  BuildContext context, {
  required StockMovementModel movement,
}) {
  return showStockResponsivePanel<void>(
    context,
    routeName: '/pharmacy/stock/movement-detail',
    builder: (ctx, close) => _MovementDetailPanel(
      movement: movement,
      onClose: close,
    ),
  );
}

class _MovementDetailPanel extends StatelessWidget {
  const _MovementDetailPanel({
    required this.movement,
    required this.onClose,
  });

  final StockMovementModel movement;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final qtyColor = movement.qtyChange.startsWith('+')
        ? AppColors.feedbackSuccess
        : AppColors.textPrimary;

    return StockPanelScaffold(
      title: 'Movement detail',
      subtitle: 'Read-only record. This movement cannot be edited or deleted.',
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StockKeyValueCard(
            rows: [
              (label: 'Date / Time', value: movement.timestamp, valueColor: null),
              (
                label: 'Medicine',
                value: movement.fullMedicineLabel,
                valueColor: null,
              ),
              (label: 'Batch', value: movement.batchCode, valueColor: null),
              (label: 'Type', value: movement.type, valueColor: null),
              (
                label: 'Quantity change',
                value: movement.qtyChange,
                valueColor: qtyColor,
              ),
              (label: 'Location', value: movement.location, valueColor: null),
              (label: 'Staff', value: movement.staff, valueColor: null),
            ],
          ),
          const SizedBox(height: Dimensions.spaceMd),
          const StockNoticeBanner(
            variant: StockBannerVariant.info,
            message:
                'Movement history is auditable and cannot be changed from this screen.',
          ),
        ],
      ),
      footer: AppButton.secondary(
        label: 'Close',
        expand: true,
        height: Dimensions.buttonMinHeight,
        onPressed: onClose,
      ),
    );
  }
}
