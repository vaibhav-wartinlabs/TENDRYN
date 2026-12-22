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
import 'package:tendryn/features/pharmacy/views/supplier_details_view.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/features/pharmacy/widgets/supplier_form_panel.dart';
import 'package:tendryn/features/pharmacy/widgets/suppliers_dialogs.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_search_toolbar.dart';

/// Top-level Pharmacist Suppliers & Purchase Orders hub (`s1,s5,s11,s12,s14,s20,s48,s49,s52`).
/// Keeps [AppBottomNavigation] visible on Tablet & Mobile.
class SuppliersView extends StatelessWidget {
  const SuppliersView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SuppliersController.to;
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);

    final horizontalPad = isDesktop
        ? Dimensions.pageMarginDesktop
        : isTablet
            ? Dimensions.pageMarginTablet
            : Dimensions.pageMarginMobile;
    final verticalPad = isDesktop
        ? Dimensions.pageSectionGap
        : isTablet
            ? 20.0
            : 16.0;

    return Obx(() {
      final isSuppliersTab = controller.selectedTab.value == 0;
      final isLoading = controller.isLoading.value;
      final isViewOnly = controller.isViewOnly.value;
      final isOffline = controller.isOffline;
      final bannerTitle = controller.hubBannerTitle.value;
      final bannerMsg = controller.hubBannerMessage.value;

      void onPrimaryAction() {
        if (isViewOnly) {
          showPurchasingPermissionDialog(context);
          return;
        }
        if (isSuppliersTab) {
          showSupplierFormPanel(
            context,
            onViewExisting: (dup) =>
                openSupplierDetailsPage(context, supplier: dup),
          );
        } else {
          openCreatePurchaseOrderPage(context);
        }
      }

      final primaryLabel =
          isSuppliersTab ? 'Add Supplier' : 'Create Purchase Order';

      final scrollBody = SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPad,
          vertical: verticalPad,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isOffline) ...[
              const StockNoticeBanner(
                variant: StockBannerVariant.warning,
                title: "You're offline.",
                message:
                    'Supplier and purchase order changes are saved on this device and will sync when the connection returns.',
              ),
              const SizedBox(height: Dimensions.spaceMd),
            ] else if (isViewOnly) ...[
              const StockNoticeBanner(
                variant: StockBannerVariant.info,
                title: 'View only',
                message:
                    'Your role can view suppliers and purchase orders. Adding or editing suppliers and creating purchase orders needs purchasing permission.',
              ),
              const SizedBox(height: Dimensions.spaceMd),
            ] else if (bannerTitle != null) ...[
              StockNoticeBanner(
                variant: StockBannerVariant.success,
                title: bannerTitle,
                message: bannerMsg ?? '',
              ),
              const SizedBox(height: Dimensions.spaceMd),
            ],
            AppPageHeader(
              title: 'Suppliers',
              subtitle:
                  'View suppliers and manage pharmacy purchasing activities.',
              trailing: isDesktop
                  ? AppButton.primary(
                      label: primaryLabel,
                      height: Dimensions.buttonMinHeight,
                      onPressed: isLoading ? null : onPrimaryAction,
                    )
                  : null,
            ),
            const SizedBox(height: Dimensions.spaceMd),
            _SegmentedTabs(
              selectedIndex: controller.selectedTab.value,
              onSelect: (idx) {
                controller.clearHubBanner();
                controller.selectedTab.value = idx;
              },
            ),
            const SizedBox(height: Dimensions.spaceMd),
            if (isSuppliersTab)
              _buildSuppliersTab(
                context,
                controller: controller,
                isDesktop: isDesktop,
                isTablet: isTablet,
                isLoading: isLoading,
                onAddSupplier: onPrimaryAction,
              )
            else
              _buildPurchaseOrdersTab(
                context,
                controller: controller,
                isDesktop: isDesktop,
                isTablet: isTablet,
                isLoading: isLoading,
                onCreatePo: onPrimaryAction,
              ),
          ],
        ),
      );

      final content = isDesktop
          ? scrollBody
          : Column(
              children: [
                Expanded(child: scrollBody),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPad,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: AppColors.borderDefault),
                    ),
                  ),
                  child: AppButton.primary(
                    label: primaryLabel,
                    expand: true,
                    height: Dimensions.buttonMinHeight,
                    onPressed: isLoading ? null : onPrimaryAction,
                  ),
                ),
              ],
            );

      if (Scaffold.maybeOf(context) != null) return content;
      return Scaffold(
        backgroundColor: AppColors.backgroundApp,
        body: SafeArea(child: content),
      );
    });
  }

  Widget _buildSuppliersTab(
    BuildContext context, {
    required SuppliersController controller,
    required bool isDesktop,
    required bool isTablet,
    required bool isLoading,
    required VoidCallback onAddSupplier,
  }) {
    final rows = controller.filteredSuppliers;
    final query = controller.supplierSearchQuery.value.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSearchToolbar(
          controller: controller.supplierSearchController,
          hint: 'Search suppliers by name or contact',
          showFilter: false,
        ),
        const SizedBox(height: Dimensions.spaceLg),
        if (isLoading)
          _LoadingSkeletonCard(label: 'Loading suppliers...')
        else if (isDesktop)
          _buildSuppliersDesktopCard(
            context,
            rows: rows,
            query: query,
            onClearSearch: controller.clearSupplierSearch,
            onAddSupplier: onAddSupplier,
          )
        else if (rows.isEmpty)
          StockCard(
            padding: EdgeInsets.zero,
            child: _SuppliersEmptyState(
              query: query,
              onClearSearch: controller.clearSupplierSearch,
              onAddSupplier: onAddSupplier,
            ),
          )
        else if (isTablet)
          _buildTwoColumnGrid(
            items: rows,
            itemBuilder: (sup) => _SupplierCard(
              supplier: sup,
              onViewDetails: () =>
                  openSupplierDetailsPage(context, supplier: sup),
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _SupplierCard(
                  supplier: rows[i],
                  onViewDetails: () =>
                      openSupplierDetailsPage(context, supplier: rows[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildSuppliersDesktopCard(
    BuildContext context, {
    required List<PharmacySupplierModel> rows,
    required String query,
    required VoidCallback onClearSearch,
    required VoidCallback onAddSupplier,
  }) {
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
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Suppliers',
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  query.isNotEmpty && rows.isEmpty
                      ? '0 results'
                      : '${rows.length} ${rows.length == 1 ? 'supplier' : 'suppliers'}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: Dimensions.tableHeaderHeight,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              border: Border(
                top: BorderSide(color: AppColors.borderDefault),
                bottom: BorderSide(color: AppColors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text('Supplier Name', style: headerStyle)),
                Expanded(flex: 3, child: Text('Contact Person', style: headerStyle)),
                Expanded(flex: 4, child: Text('Contact Information', style: headerStyle)),
                Expanded(flex: 2, child: Text('Status', style: headerStyle)),
                Expanded(flex: 2, child: Text('Action', style: headerStyle)),
              ],
            ),
          ),
          if (rows.isEmpty)
            _SuppliersEmptyState(
              query: query,
              onClearSearch: onClearSearch,
              onAddSupplier: onAddSupplier,
            )
          else ...[
            for (var i = 0; i < rows.length; i++) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  border: i == rows.length - 1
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
                        rows[i].name,
                        style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        rows[i].contactPerson,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rows[i].phone,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            rows[i].email,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Builder(
                          builder: (_) {
                            final (bg, fg) = rows[i].status.badgeColors;
                            return StockStatusBadge(
                              label: rows[i].status.label,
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
                          onPressed: () => openSupplierDetailsPage(
                            context,
                            supplier: rows[i],
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'View Details',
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
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.borderDefault)),
              ),
              child: Text(
                'Showing 1-${rows.length} of ${rows.length} ${rows.length == 1 ? 'supplier' : 'suppliers'}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPurchaseOrdersTab(
    BuildContext context, {
    required SuppliersController controller,
    required bool isDesktop,
    required bool isTablet,
    required bool isLoading,
    required VoidCallback onCreatePo,
  }) {
    final rows = controller.filteredPurchaseOrders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: isDesktop ? 520 : double.infinity,
              child: AppSearchToolbar(
                controller: controller.poSearchController,
                hint: 'Search by PO number or supplier',
                showFilter: false,
              ),
            ),
            _FilterDropdown<String>(
              label:
                  'Status: ${controller.poStatusFilter.value?.label ?? 'All'}',
              items: [
                const DropdownMenuItem(value: 'all', child: Text('All')),
                for (final st in PurchaseOrderStatus.values)
                  DropdownMenuItem(value: st.name, child: Text(st.label)),
              ],
              value: controller.poStatusFilter.value?.name ?? 'all',
              onChanged: (val) {
                if (val == null || val == 'all') {
                  controller.poStatusFilter.value = null;
                } else {
                  controller.poStatusFilter.value = PurchaseOrderStatus.values
                      .firstWhere((s) => s.name == val);
                }
              },
            ),
            _FilterDropdown<String>(
              label: 'Order date: ${controller.poDateFilter.value}',
              items: const [
                DropdownMenuItem(value: 'Any', child: Text('Any')),
                DropdownMenuItem(
                  value: 'Last 7 days',
                  child: Text('Last 7 days'),
                ),
                DropdownMenuItem(
                  value: 'Last 30 days',
                  child: Text('Last 30 days'),
                ),
              ],
              value: controller.poDateFilter.value,
              onChanged: (val) {
                if (val != null) controller.poDateFilter.value = val;
              },
            ),
          ],
        ),
        const SizedBox(height: Dimensions.spaceLg),
        if (isLoading)
          _LoadingSkeletonCard(label: 'Loading purchase orders...')
        else if (isDesktop)
          _buildPoDesktopCard(context, rows: rows, onCreatePo: onCreatePo)
        else if (rows.isEmpty)
          StockCard(
            padding: EdgeInsets.zero,
            child: _PoEmptyState(onCreatePo: onCreatePo),
          )
        else ...[
          if (isTablet)
            _buildTwoColumnGrid(
              items: rows,
              itemBuilder: (po) => _PoCard(
                order: po,
                onViewPo: () =>
                    openPurchaseOrderDetailsPage(context, order: po),
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _PoCard(
                    order: rows[i],
                    onViewPo: () =>
                        openPurchaseOrderDetailsPage(context, order: rows[i]),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 12),
          Text(
            'Purchase order status is separate from stock status. Stock changes only when a delivery is received.',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPoDesktopCard(
    BuildContext context, {
    required List<PharmacyPurchaseOrderModel> rows,
    required VoidCallback onCreatePo,
  }) {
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
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Purchase orders',
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${rows.length} ${rows.length == 1 ? 'order' : 'orders'}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: Dimensions.tableHeaderHeight,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              border: Border(
                top: BorderSide(color: AppColors.borderDefault),
                bottom: BorderSide(color: AppColors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text('PO Number', style: headerStyle)),
                Expanded(flex: 3, child: Text('Supplier', style: headerStyle)),
                Expanded(flex: 2, child: Text('Order Date', style: headerStyle)),
                Expanded(flex: 2, child: Text('Total Items', style: headerStyle)),
                Expanded(flex: 2, child: Text('Total Amount', style: headerStyle)),
                Expanded(flex: 2, child: Text('Status', style: headerStyle)),
                Expanded(flex: 2, child: Text('Action', style: headerStyle)),
              ],
            ),
          ),
          if (rows.isEmpty)
            _PoEmptyState(onCreatePo: onCreatePo)
          else
            for (var i = 0; i < rows.length; i++) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  border: i == rows.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: AppColors.borderDefault),
                        ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        rows[i].poNumber,
                        style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        rows[i].supplierName,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        rows[i].orderDate,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${rows[i].totalItems}',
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
                            final (bg, fg) = rows[i].status.badgeColors;
                            return StockStatusBadge(
                              label: rows[i].status.label,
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
                          onPressed: () => openPurchaseOrderDetailsPage(
                            context,
                            order: rows[i],
                          ),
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
            ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
            child: Text(
              'Purchase order status is separate from stock status. Stock changes only when a delivery is received.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTwoColumnGrid<T>({
    required List<T> items,
    required Widget Function(T item) itemBuilder,
  }) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: itemBuilder(items[i])),
              const SizedBox(width: 14),
              Expanded(
                child: i + 1 < items.length
                    ? itemBuilder(items[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    Widget tab(String label, int index) {
      final selected = selectedIndex == index;
      final button = InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        onTap: () => onSelect(index),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 10 : 20,
            vertical: 10,
          ),
          alignment: isMobile ? Alignment.center : null,
          decoration: BoxDecoration(
            color: selected ? AppColors.brandTint : Colors.transparent,
            borderRadius: BorderRadius.circular(Dimensions.radiusControl),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(
              color: selected ? AppColors.brandPrimary : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      );
      return isMobile ? Expanded(child: button) : button;
    }

    return Container(
      width: isMobile ? double.infinity : null,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radius),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisSize: isMobile ? MainAxisSize.max : MainAxisSize.min,
        children: [
          tab('Suppliers', 0),
          const SizedBox(width: 4),
          tab('Purchase Orders', 1),
        ],
      ),
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Dimensions.touchTarget,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          icon: const Icon(
            AppIcons.chevronDown,
            size: 16,
            color: AppColors.textSecondary,
          ),
          selectedItemBuilder: (_) => items
              .map(
                (_) => Center(
                  child: Text(
                    label,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _SupplierCard extends StatelessWidget {
  const _SupplierCard({
    required this.supplier,
    required this.onViewDetails,
  });

  final PharmacySupplierModel supplier;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = supplier.status.badgeColors;
    return StockCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  supplier.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StockStatusBadge(
                label: supplier.status.label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.borderDefault),
          StockFieldMetric(
            label: 'Contact Person',
            value: supplier.contactPerson,
          ),
          const SizedBox(height: 8),
          StockFieldMetric(label: 'Phone', value: supplier.phone),
          const SizedBox(height: 4),
          Text(
            supplier.email,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          AppButton.secondary(
            label: 'View Details',
            expand: true,
            height: 40,
            onPressed: onViewDetails,
          ),
        ],
      ),
    );
  }
}

class _PoCard extends StatelessWidget {
  const _PoCard({
    required this.order,
    required this.onViewPo,
  });

  final PharmacyPurchaseOrderModel order;
  final VoidCallback onViewPo;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = order.status.badgeColors;
    return StockCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.poNumber,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StockStatusBadge(
                label: order.status.label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.borderDefault),
          StockFieldMetric(label: 'Supplier', value: order.supplierName),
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
                  label: 'Total Items',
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

class _SuppliersEmptyState extends StatelessWidget {
  const _SuppliersEmptyState({
    required this.query,
    required this.onClearSearch,
    required this.onAddSupplier,
  });

  final String query;
  final VoidCallback onClearSearch;
  final VoidCallback onAddSupplier;

  @override
  Widget build(BuildContext context) {
    final isSearch = query.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSearch
                    ? AppColors.feedbackInfoTint
                    : AppColors.brandTint,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSearch
                      ? AppColors.infoBorder
                      : AppColors.borderActiveTint,
                ),
              ),
              child: Icon(
                isSearch ? AppIcons.info : Icons.add,
                size: 22,
                color: isSearch
                    ? AppColors.feedbackInfo
                    : AppColors.brandPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isSearch ? 'No suppliers match “$query”' : 'No suppliers yet',
              textAlign: TextAlign.center,
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isSearch
                  ? 'Check the spelling or search by contact person.'
                  : 'Add a supplier to start recording purchase orders.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            isSearch
                ? AppButton.secondary(
                    label: 'Clear Search',
                    height: 40,
                    onPressed: onClearSearch,
                  )
                : AppButton.primary(
                    label: 'Add Supplier',
                    height: 40,
                    onPressed: onAddSupplier,
                  ),
          ],
        ),
      ),
    );
  }
}

class _PoEmptyState extends StatelessWidget {
  const _PoEmptyState({required this.onCreatePo});

  final VoidCallback onCreatePo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.brandTint,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderActiveTint),
              ),
              child: const Icon(
                Icons.add,
                size: 22,
                color: AppColors.brandPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No purchase orders yet',
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Create a purchase order when stock needs replenishing.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            AppButton.primary(
              label: 'Create Purchase Order',
              height: 40,
              onPressed: onCreatePo,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingSkeletonCard extends StatelessWidget {
  const _LoadingSkeletonCard({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return StockCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(height: 18),
            Container(
              height: 14,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
