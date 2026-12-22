import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/suppliers_controller.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/features/pharmacy/views/receive_against_po_view.dart';
import 'package:tendryn/features/pharmacy/views/supplier_details_view.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/features/pharmacy/widgets/suppliers_dialogs.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens Purchase Order Details (`s19,s24–s28,s35,s38,s43,s50`) inside
/// [AppShell] with bottom nav and mobile header hidden on Tablet & Mobile.
void openPurchaseOrderDetailsPage(
  BuildContext context, {
  required PharmacyPurchaseOrderModel order,
  bool replaceCurrent = false,
  String? successBannerTitle,
  String? successBannerMessage,
}) {
  final route = PageRouteBuilder<void>(
    settings: const RouteSettings(name: AppRoutes.purchaseOrderDetails),
    pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
      route: AppRoutes.purchaseOrderDetails,
      hideBottomNavigation: true,
      hideMobileHeader: true,
      child: PurchaseOrderDetailsView(
        order: order,
        successBannerTitle: successBannerTitle,
        successBannerMessage: successBannerMessage,
        onBack: () => Navigator.of(ctx).pop(),
      ),
    ),
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
  if (replaceCurrent) {
    Navigator.of(context).pushReplacement<void, void>(route);
  } else {
    Navigator.of(context).push<void>(route);
  }
}

class PurchaseOrderDetailsView extends StatefulWidget {
  const PurchaseOrderDetailsView({
    super.key,
    required this.order,
    this.successBannerTitle,
    this.successBannerMessage,
    this.onBack,
  });

  final PharmacyPurchaseOrderModel order;
  final String? successBannerTitle;
  final String? successBannerMessage;
  final VoidCallback? onBack;

  @override
  State<PurchaseOrderDetailsView> createState() =>
      _PurchaseOrderDetailsViewState();
}

class _PurchaseOrderDetailsViewState extends State<PurchaseOrderDetailsView> {
  String? _bannerTitle;
  String? _bannerMessage;

  @override
  void initState() {
    super.initState();
    _bannerTitle = widget.successBannerTitle;
    _bannerMessage = widget.successBannerMessage;
  }

  @override
  Widget build(BuildContext context) {
    final controller = SuppliersController.to;
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);
    final handleBack = widget.onBack ?? () => Navigator.of(context).maybePop();

    return Obx(() {
      final current = controller.resolveOrder(widget.order);
      final (bg, fg) = current.status.badgeColors;
      final isDraft = current.status == PurchaseOrderStatus.draft;
      final isSubmitted = current.status == PurchaseOrderStatus.submitted;
      final isPartial =
          current.status == PurchaseOrderStatus.partiallyReceived;
      final isReceived = current.status == PurchaseOrderStatus.received;
      final isCancelled = current.status == PurchaseOrderStatus.cancelled;

      void onViewSupplier() {
        final sup = controller.findSupplierById(current.supplierId) ??
            controller.suppliers.first;
        openSupplierDetailsPage(context, supplier: sup);
      }

      Future<void> onCancelOrder() async {
        final confirmed = await showCancelPoDialog(context, order: current);
        if (confirmed == true) {
          controller.cancelPurchaseOrder(current);
          setState(() {
            _bannerTitle = 'Purchase order cancelled.';
            _bannerMessage =
                '${current.poNumber} is kept for history and can\'t be received.';
          });
        }
      }

      void onReceiveStock() => openReceiveAgainstPoPage(context, order: current);

      void onViewOutstanding() => showOutstandingQuantityPanel(
            context,
            order: current,
            onReceiveRemaining: onReceiveStock,
          );

      final actionButtons = <Widget>[
        AppButton.secondary(
          label: 'View Supplier',
          height: Dimensions.buttonMinHeight,
          onPressed: onViewSupplier,
        ),
        if (isDraft)
          AppButton.secondary(
            label: 'Cancel Order',
            height: Dimensions.buttonMinHeight,
            onPressed: onCancelOrder,
          ),
        if (isPartial) ...[
          AppButton.secondary(
            label: 'View Outstanding',
            height: Dimensions.buttonMinHeight,
            onPressed: onViewOutstanding,
          ),
          AppButton.primary(
            label: 'Receive Remaining Stock',
            height: Dimensions.buttonMinHeight,
            onPressed: current.isSyncPending ? null : onReceiveStock,
          ),
        ],
        if (isSubmitted)
          AppButton.primary(
            label: 'Receive Stock',
            height: Dimensions.buttonMinHeight,
            onPressed: current.isSyncPending ? null : onReceiveStock,
          ),
      ];

      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_bannerTitle != null) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.success,
              title: _bannerTitle,
              message: _bannerMessage ?? '',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          if (current.isSyncPending) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.info,
              title: 'Sync pending',
              message:
                  '${current.poNumber} was saved on this device and will sync when the connection returns. Stock can be received after it syncs.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          if (isPartial) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.warning,
              title:
                  'Outstanding: ${current.totalOutstanding} units of ${current.items.first.medicineName}',
              message: 'Outstanding quantities are not added to inventory.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          StockCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order information',
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 28,
                  runSpacing: 12,
                  children: [
                    StockFieldMetric(
                      label: 'PO reference',
                      value: current.poNumber,
                    ),
                    StockFieldMetric(
                      label: 'Supplier',
                      value: current.supplierName,
                    ),
                    StockFieldMetric(
                      label: 'Order date',
                      value: current.orderDate,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order status',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        StockStatusBadge(
                          label: current.status.label,
                          backgroundColor: bg,
                          textColor: fg,
                        ),
                      ],
                    ),
                    const StockFieldMetric(
                      label: 'Total',
                      value: 'Not available',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Dimensions.spaceMd),
          StockCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ordered medicines',
                        style: AppTextStyles.h3.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${current.items.length} ${current.items.length == 1 ? 'item' : 'items'}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isDesktop)
                  _OrderedItemsTable(
                    items: current.items,
                    isCancelled: isCancelled,
                  )
                else
                  for (var i = 0; i < current.items.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _OrderedItemCard(
                      item: current.items[i],
                      isCancelled: isCancelled,
                    ),
                  ],
              ],
            ),
          ),
          if (current.receipts.isNotEmpty) ...[
            const SizedBox(height: Dimensions.spaceMd),
            StockCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Receipts',
                          style: AppTextStyles.h3.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${current.receipts.length} ${current.receipts.length == 1 ? 'receipt' : 'receipts'}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < current.receipts.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    StockKeyValueCard(
                      rows: [
                        (
                          label: 'Receipt',
                          value: current.receipts[i].receiptRef,
                          valueColor: null,
                        ),
                        (
                          label: 'Date',
                          value: current.receipts[i].date,
                          valueColor: null,
                        ),
                        (
                          label: 'Batch',
                          value: current.receipts[i].batchCode,
                          valueColor: null,
                        ),
                        (
                          label: 'Expiry',
                          value: current.receipts[i].expiryDate,
                          valueColor: null,
                        ),
                        (
                          label: 'Quantity',
                          value: '${current.receipts[i].quantity} units',
                          valueColor: null,
                        ),
                        (
                          label: 'Location',
                          value: current.receipts[i].location,
                          valueColor: null,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (isDraft) ...[
            const SizedBox(height: Dimensions.spaceMd),
            const StockNoticeBanner(
              variant: StockBannerVariant.info,
              message:
                  'Draft orders are not sent or received. Only orders with nothing received can be cancelled.',
            ),
          ] else if (isReceived && current.receipts.length >= 2) ...[
            const SizedBox(height: Dimensions.spaceMd),
            StockNoticeBanner(
              variant: StockBannerVariant.info,
              message:
                  'All ${current.totalOrdered} units are received across ${current.receipts.length} receipts. The order is now read-only.',
            ),
          ] else if (isReceived) ...[
            const SizedBox(height: Dimensions.spaceMd),
            const StockNoticeBanner(
              variant: StockBannerVariant.info,
              message:
                  'This order is fully received. Received orders can\'t be edited.',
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
              StockBackPill(onTap: handleBack, label: 'Back to Purchase Orders'),
              const SizedBox(height: Dimensions.spaceMd),
              AppPageHeader(
                title: 'Purchase Order Details',
                subtitle: '${current.poNumber} · ${current.supplierName}',
                trailing: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: actionButtons,
                ),
              ),
              const SizedBox(height: Dimensions.spaceLg),
              body,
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
              title: 'Purchase Order Details',
              subtitle: isTablet
                  ? '${current.poNumber} · ${current.supplierName}'
                  : null,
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
                child: body,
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
                child: actionButtons.length == 1
                    ? AppButton.secondary(
                        label: 'View Supplier',
                        expand: true,
                        height: Dimensions.buttonMinHeight,
                        onPressed: onViewSupplier,
                      )
                    : Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: actionButtons,
                      ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _OrderedItemsTable extends StatelessWidget {
  const _OrderedItemsTable({
    required this.items,
    required this.isCancelled,
  });

  final List<PurchaseOrderItemModel> items;
  final bool isCancelled;

  @override
  Widget build(BuildContext context) {
    final headerStyle = AppTextStyles.caption.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    );
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(Dimensions.radiusControl),
          ),
          child: Row(
            children: [
              Expanded(flex: 3, child: Text('Medicine', style: headerStyle)),
              Expanded(flex: 2, child: Text('Strength', style: headerStyle)),
              Expanded(flex: 2, child: Text('Ordered', style: headerStyle)),
              Expanded(flex: 2, child: Text('Received', style: headerStyle)),
              Expanded(flex: 2, child: Text('Outstanding', style: headerStyle)),
              Expanded(flex: 2, child: Text('Line total', style: headerStyle)),
            ],
          ),
        ),
        for (var i = 0; i < items.length; i++) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: i == items.length - 1
                  ? null
                  : const Border(
                      bottom: BorderSide(color: AppColors.borderDefault),
                    ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    items[i].medicineName,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    items[i].strength,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${items[i].orderedQty} units',
                    style: AppTextStyles.tabular(
                      AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${items[i].receivedQty} units',
                    style: AppTextStyles.tabular(
                      AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    isCancelled ? '—' : '${items[i].outstandingQty} units',
                    style: AppTextStyles.tabular(
                      AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '—',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OrderedItemCard extends StatelessWidget {
  const _OrderedItemCard({
    required this.item,
    required this.isCancelled,
  });

  final PurchaseOrderItemModel item;
  final bool isCancelled;

  @override
  Widget build(BuildContext context) {
    return StockCard(
      padding: const EdgeInsets.all(14),
      color: AppColors.backgroundApp,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.displayLabel,
            style: AppTextStyles.label.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StockFieldMetric(
                  label: 'Ordered',
                  value: '${item.orderedQty} units',
                ),
              ),
              Expanded(
                child: StockFieldMetric(
                  label: 'Received',
                  value: '${item.receivedQty} units',
                ),
              ),
              Expanded(
                child: StockFieldMetric(
                  label: 'Outstanding',
                  value: isCancelled ? '—' : '${item.outstandingQty} units',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
