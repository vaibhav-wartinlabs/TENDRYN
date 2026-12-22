import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/widgets/common/app_button.dart';

/// Shared centered dialog styled for Tendryn pharmacy alerts and confirmations.
Future<T?> _showPharmacyModalDialog<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required Widget body,
  required Widget footer,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: AppColors.scrim,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radius),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                        if (subtitle != null && subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      AppIcons.close,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Dimensions.spaceMd),
              body,
              const SizedBox(height: 20),
              footer,
            ],
          ),
        ),
      ),
    ),
  );
}

/// `Purchasing permission required` dialog (`s22`).
Future<void> showPurchasingPermissionDialog(BuildContext context) {
  return _showPharmacyModalDialog<void>(
    context,
    title: 'Purchasing permission required',
    subtitle: 'Your role can view purchase orders.',
    body: const StockNoticeBanner(
      variant: StockBannerVariant.warning,
      message:
          'Creating or submitting purchase orders needs purchasing permission. Ask your Unit Admin for access.',
    ),
    footer: AppButton.primary(
      label: 'Close',
      expand: true,
      height: Dimensions.buttonMinHeight,
      onPressed: () => Navigator.of(context).pop(),
    ),
  );
}

/// `Purchase order not submitted` error dialog (`s23`).
Future<void> showPoNotSubmittedDialog(
  BuildContext context, {
  required VoidCallback onTryAgain,
}) {
  return _showPharmacyModalDialog<void>(
    context,
    title: 'Purchase order not submitted',
    subtitle: 'Nothing was recorded.',
    body: const StockNoticeBanner(
      variant: StockBannerVariant.error,
      message:
          'The order could not be submitted. Your entries are kept. Check the connection and try again.',
    ),
    footer: Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Back to Review',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'Try Again',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () {
              Navigator.of(context).pop();
              onTryAgain();
            },
          ),
        ),
      ],
    ),
  );
}

/// `Cancel purchase order?` confirmation dialog (`s25`).
Future<bool?> showCancelPoDialog(
  BuildContext context, {
  required PharmacyPurchaseOrderModel order,
}) {
  return _showPharmacyModalDialog<bool>(
    context,
    title: 'Cancel purchase order?',
    subtitle: '${order.poNumber} · ${order.supplierName}',
    body: const StockNoticeBanner(
      variant: StockBannerVariant.warning,
      message:
          "Cancelling keeps the order for history. It can't be edited or received afterwards. Stock is not changed.",
    ),
    footer: Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Keep Order',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'Cancel Order',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    ),
  );
}

/// `Receipt not recorded` error dialog (`s32`).
Future<void> showReceiptNotRecordedDialog(
  BuildContext context, {
  required VoidCallback onTryAgain,
}) {
  return _showPharmacyModalDialog<void>(
    context,
    title: 'Receipt not recorded',
    subtitle: 'Inventory was not changed.',
    body: const StockNoticeBanner(
      variant: StockBannerVariant.error,
      message: 'The receipt could not be saved. Your entries are kept — try again.',
    ),
    footer: Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Back to Review',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'Try Again',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () {
              Navigator.of(context).pop();
              onTryAgain();
            },
          ),
        ),
      ],
    ),
  );
}

/// `Receipt already recorded` duplicate-guard dialog (`s33`).
Future<void> showReceiptAlreadyRecordedDialog(
  BuildContext context, {
  required String poNumber,
  required PurchaseOrderReceiptModel receipt,
  required VoidCallback onViewPo,
}) {
  return _showPharmacyModalDialog<void>(
    context,
    title: 'Receipt already recorded',
    subtitle: '${receipt.receiptRef} was confirmed at 12:05.',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StockKeyValueCard(
          rows: [
            (label: 'Receipt', value: receipt.receiptRef, valueColor: null),
            (label: 'PO', value: poNumber, valueColor: null),
            (
              label: 'Quantity',
              value: '${receipt.quantity} units',
              valueColor: null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const StockNoticeBanner(
          variant: StockBannerVariant.info,
          message: 'Stock was not added again. Each receipt is recorded once.',
        ),
      ],
    ),
    footer: Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Close',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'View Purchase Order',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () {
              Navigator.of(context).pop();
              onViewPo();
            },
          ),
        ),
      ],
    ),
  );
}

/// `Sync conflict` dialog (`s51`).
Future<void> showSupplierSyncConflictDialog(
  BuildContext context, {
  required String supplierName,
  required String fieldLabel,
  required String deviceValue,
  required String syncedValue,
  required VoidCallback onKeepSynced,
}) {
  return _showPharmacyModalDialog<void>(
    context,
    title: 'Sync conflict',
    subtitle: 'This supplier changed on another device while you were offline.',
    body: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StockKeyValueCard(
          rows: [
            (label: 'Supplier', value: supplierName, valueColor: null),
            (label: 'Field', value: fieldLabel, valueColor: null),
            (label: 'Saved on this device', value: deviceValue, valueColor: null),
            (label: 'Already synced', value: syncedValue, valueColor: null),
          ],
        ),
        const SizedBox(height: 12),
        const StockNoticeBanner(
          variant: StockBannerVariant.info,
          message:
              'Only one version is kept. Keep the synced record, or review the supplier before deciding.',
        ),
      ],
    ),
    footer: Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Review Later',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'Keep Synced Record',
            expand: true,
            height: Dimensions.buttonMinHeight,
            onPressed: () {
              Navigator.of(context).pop();
              onKeepSynced();
            },
          ),
        ),
      ],
    ),
  );
}

/// `Session expired` dialog (`s53`).
Future<void> showSessionExpiredDialog(
  BuildContext context, {
  VoidCallback? onSignIn,
}) {
  return _showPharmacyModalDialog<void>(
    context,
    title: 'Session expired',
    subtitle: 'Sign in again to continue.',
    body: const StockNoticeBanner(
      variant: StockBannerVariant.info,
      message: 'Changes saved on this device are kept and will sync after you sign in.',
    ),
    footer: AppButton.primary(
      label: 'Sign In',
      expand: true,
      height: Dimensions.buttonMinHeight,
      onPressed: () {
        Navigator.of(context).pop();
        onSignIn?.call();
      },
    ),
  );
}

/// `Outstanding Quantity` responsive panel (`s39`).
Future<void> showOutstandingQuantityPanel(
  BuildContext context, {
  required PharmacyPurchaseOrderModel order,
  required VoidCallback onReceiveRemaining,
}) {
  final firstItem = order.items.first;
  return showStockResponsivePanel<void>(
    context,
    routeName: '/pharmacy/po/outstanding',
    builder: (ctx, close) => StockPanelScaffold(
      title: 'Outstanding Quantity',
      subtitle: '${order.poNumber} · ${firstItem.displayLabel}',
      onClose: close,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StockKeyValueCard(
            rows: [
              (
                label: 'Ordered',
                value: '${order.totalOrdered} units',
                valueColor: null,
              ),
              (
                label: 'Received',
                value: '${order.totalReceived} units',
                valueColor: null,
              ),
              (
                label: 'Outstanding',
                value: '${order.totalOutstanding} units',
                valueColor: null,
              ),
            ],
          ),
          if (order.receipts.isNotEmpty) ...[
            const SizedBox(height: Dimensions.spaceMd),
            Text(
              'Receipts so far',
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            for (final r in order.receipts) ...[
              StockKeyValueCard(
                rows: [
                  (label: 'Receipt', value: r.receiptRef, valueColor: null),
                  (label: 'Quantity', value: '${r.quantity} units', valueColor: null),
                  (label: 'Batch', value: r.batchCode, valueColor: null),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: Dimensions.spaceMd),
          StockNoticeBanner(
            variant: StockBannerVariant.info,
            message:
                'Record the remaining ${order.totalOutstanding} units when the supplier delivers them. No backorder or refund is created automatically.',
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: AppButton.secondary(
              label: 'Close',
              expand: true,
              height: Dimensions.buttonMinHeight,
              onPressed: close,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton.primary(
              label: 'Receive Remaining Stock',
              expand: true,
              height: Dimensions.buttonMinHeight,
              onPressed: () {
                close();
                onReceiveRemaining();
              },
            ),
          ),
        ],
      ),
    ),
  );
}
