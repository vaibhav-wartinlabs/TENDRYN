import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/suppliers_controller.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/features/pharmacy/views/create_po_view.dart';
import 'package:tendryn/features/pharmacy/views/po_details_view.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/features/pharmacy/widgets/supplier_form_panel.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens Supplier Details (`s2,s6,s13`) inside [AppShell] with bottom nav and
/// mobile header hidden on Tablet & Mobile.
void openSupplierDetailsPage(
  BuildContext context, {
  required PharmacySupplierModel supplier,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.supplierDetails),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.supplierDetails,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: SupplierDetailsView(
          supplier: supplier,
          onBack: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class SupplierDetailsView extends StatefulWidget {
  const SupplierDetailsView({
    super.key,
    required this.supplier,
    this.onBack,
  });

  final PharmacySupplierModel supplier;
  final VoidCallback? onBack;

  @override
  State<SupplierDetailsView> createState() => _SupplierDetailsViewState();
}

class _SupplierDetailsViewState extends State<SupplierDetailsView> {
  bool _showUpdatedBanner = false;

  @override
  Widget build(BuildContext context) {
    final controller = SuppliersController.to;
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);
    final handleBack = widget.onBack ?? () => Navigator.of(context).maybePop();

    return Obx(() {
      final current = controller.resolveSupplier(widget.supplier);
      final orders = controller.ordersForSupplier(current.id);
      final (bg, fg) = current.status.badgeColors;

      void onEdit() => showSupplierFormPanel(
            context,
            existingSupplier: current,
            onSaved: (_) => setState(() => _showUpdatedBanner = true),
          );
      void onCreatePo() => openCreatePurchaseOrderPage(
            context,
            initialSupplier: current,
          );

      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_showUpdatedBanner) ...[
            const StockNoticeBanner(
              variant: StockBannerVariant.success,
              title: 'Supplier details updated successfully.',
              message:
                  'Existing purchase orders keep the details recorded when they were placed.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          StockCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Supplier information',
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                if (isDesktop || isTablet) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Supplier name',
                          value: current.name,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Contact person',
                          value: current.contactPerson,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status',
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
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Phone number',
                          value: current.phone,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Email address',
                          value: current.email,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Business address',
                          value: current.address,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Supplier name',
                          value: current.name,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StockStatusBadge(
                        label: current.status.label,
                        backgroundColor: bg,
                        textColor: fg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Contact person',
                          value: current.contactPerson,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StockFieldMetric(
                          label: 'Phone number',
                          value: current.phone,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StockFieldMetric(label: 'Email address', value: current.email),
                  const SizedBox(height: 12),
                  StockFieldMetric(
                    label: 'Business address',
                    value: current.address,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Dimensions.spaceMd),
          _RelatedPurchaseOrdersCard(
            supplierName: current.name,
            orders: orders,
            isDesktop: isDesktop,
            onViewPo: (po) => openPurchaseOrderDetailsPage(context, order: po),
          ),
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
              StockBackPill(onTap: handleBack, label: 'Back to Suppliers'),
              const SizedBox(height: Dimensions.spaceMd),
              AppPageHeader(
                title: 'Supplier Details',
                subtitle:
                    'Review supplier information and associated purchase orders.',
                trailing: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppButton.secondary(
                      label: 'Edit Supplier',
                      height: Dimensions.buttonMinHeight,
                      onPressed: onEdit,
                    ),
                    AppButton.primary(
                      label: 'Create Purchase Order',
                      height: Dimensions.buttonMinHeight,
                      onPressed: onCreatePo,
                    ),
                  ],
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
              title: 'Supplier Details',
              subtitle: isTablet
                  ? 'Review supplier information and associated purchase orders.'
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
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton.secondary(
                        label: 'Edit Supplier',
                        expand: true,
                        height: Dimensions.buttonMinHeight,
                        onPressed: onEdit,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton.primary(
                        label: 'Create Purchase Order',
                        expand: true,
                        height: Dimensions.buttonMinHeight,
                        onPressed: onCreatePo,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _RelatedPurchaseOrdersCard extends StatelessWidget {
  const _RelatedPurchaseOrdersCard({
    required this.supplierName,
    required this.orders,
    required this.isDesktop,
    required this.onViewPo,
  });

  final String supplierName;
  final List<PharmacyPurchaseOrderModel> orders;
  final bool isDesktop;
  final ValueChanged<PharmacyPurchaseOrderModel> onViewPo;

  @override
  Widget build(BuildContext context) {
    final headerStyle = AppTextStyles.caption.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    );

    return StockCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Related purchase orders',
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${orders.length} ${orders.length == 1 ? 'order' : 'orders'}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isDesktop)
            Container(
              height: Dimensions.tableHeaderHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                color: AppColors.surfaceMuted,
                border: Border(
                  top: BorderSide(color: AppColors.borderDefault),
                  bottom: BorderSide(color: AppColors.borderDefault),
                ),
              ),
              child: Row(
                children: [
                  Expanded(flex: 3, child: Text('Purchase Order Reference', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Order Date', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Number of Items', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Total Amount', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Order Status', style: headerStyle)),
                  Expanded(flex: 2, child: Text('Action', style: headerStyle)),
                ],
              ),
            ),
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.feedbackInfoTint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.infoBorder),
                    ),
                    child: const Icon(
                      AppIcons.info,
                      size: 20,
                      color: AppColors.feedbackInfo,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No purchase orders yet',
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Purchase orders placed with $supplierName will appear here.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else if (isDesktop)
            for (var i = 0; i < orders.length; i++) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  border: i == orders.length - 1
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
                        orders[i].poNumber,
                        style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        orders[i].orderDate,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${orders[i].totalItems}',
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
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Builder(
                          builder: (_) {
                            final (bg, fg) = orders[i].status.badgeColors;
                            return StockStatusBadge(
                              label: orders[i].status.label,
                              backgroundColor: bg,
                              textColor: fg,
                            );
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => onViewPo(orders[i]),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'View PO',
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
              ),
            ]
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  for (var i = 0; i < orders.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _MobilePoCard(
                      order: orders[i],
                      onViewPo: () => onViewPo(orders[i]),
                    ),
                  ],
                ],
              ),
            ),
          if (orders.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.borderDefault)),
              ),
              child: Text(
                'Total amount shows only when pricing is configured for the order.',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MobilePoCard extends StatelessWidget {
  const _MobilePoCard({
    required this.order,
    required this.onViewPo,
  });

  final PharmacyPurchaseOrderModel order;
  final VoidCallback onViewPo;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = order.status.badgeColors;
    return StockCard(
      padding: const EdgeInsets.all(14),
      color: AppColors.backgroundApp,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.poNumber,
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              StockStatusBadge(
                label: order.status.label,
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
                  label: 'Order Date',
                  value: order.orderDate,
                ),
              ),
              Expanded(
                child: StockFieldMetric(
                  label: 'Items',
                  value: '${order.totalItems}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton.secondary(
            label: 'View PO',
            expand: true,
            height: 40,
            onPressed: onViewPo,
          ),
        ],
      ),
    );
  }
}
