import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/features/pharmacy/views/medicine_stock_details_view.dart';
import 'package:tendryn/features/pharmacy/views/stocktake_view.dart';
import 'package:tendryn/features/pharmacy/widgets/adjust_stock_panel.dart';
import 'package:tendryn/features/pharmacy/widgets/receive_stock_panel.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/widgets/common/app_action_menu.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_search_toolbar.dart';

/// Pharmacist Stock overview screen across Desktop, Tablet, and Mobile.
class StockView extends StatefulWidget {
  const StockView({super.key});

  @override
  State<StockView> createState() => _StockViewState();
}

class _StockViewState extends State<StockView> {
  late final StockController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<StockController>()
        ? Get.find<StockController>()
        : Get.put(StockController());
  }

  void _openReceiveStock() => showReceiveStockPanel(context);
  void _onAdjustTap() => showAdjustStockPanel(context);
  void _onStartStocktakeTap() => openStocktakePage(context);

  @override
  Widget build(BuildContext context) {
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

    final scrollBody = SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPad,
        vertical: verticalPad,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPageHeader(
            title: 'Stock',
            subtitle:
                'Monitor medicine quantities, stock levels, and expiry dates.',
            trailing: isDesktop ? _buildDesktopHeaderActions() : null,
          ),
          Obx(_buildStatusBanners),
          const SizedBox(height: Dimensions.spaceMd),
          _buildSearchToolbar(),
          const SizedBox(height: Dimensions.spaceLg),
          Obx(() {
            final rows = controller.filteredMedicines;
            if (isDesktop) {
              return _buildDesktopStockCard(rows);
            }
            if (rows.isEmpty) {
              return StockCard(
                padding: EdgeInsets.zero,
                child: _buildEmptyState(),
              );
            }
            if (isTablet) {
              return _buildTabletGrid(rows);
            }
            return _buildMobileList(rows);
          }),
        ],
      ),
    );

    final Widget content = isDesktop
        ? scrollBody
        : Column(
            children: [
              Expanded(child: scrollBody),
              _buildBottomActionBar(isTablet: isTablet),
            ],
          );

    if (Scaffold.maybeOf(context) != null) return content;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(child: content),
    );
  }

  Widget _buildDesktopHeaderActions() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        AppButton.secondary(
          label: 'Receive Stock',
          height: Dimensions.buttonMinHeight,
          onPressed: _openReceiveStock,
        ),
        AppButton.secondary(
          label: 'Adjust',
          height: Dimensions.buttonMinHeight,
          onPressed: _onAdjustTap,
        ),
        AppButton.primary(
          label: 'Start Stocktake',
          height: Dimensions.buttonMinHeight,
          onPressed: _onStartStocktakeTap,
        ),
      ],
    );
  }

  Widget _buildBottomActionBar({required bool isTablet}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal:
            isTablet ? Dimensions.pageMarginTablet : Dimensions.pageMarginMobile,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderDefault)),
      ),
      child: isTablet
          ? Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: 'Receive Stock',
                    height: Dimensions.buttonMinHeight,
                    expand: true,
                    onPressed: _openReceiveStock,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton.secondary(
                    label: 'Adjust',
                    height: Dimensions.buttonMinHeight,
                    expand: true,
                    onPressed: _onAdjustTap,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton.primary(
                    label: 'Start Stocktake',
                    height: Dimensions.buttonMinHeight,
                    expand: true,
                    onPressed: _onStartStocktakeTap,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppButton.secondary(
                        label: 'Receive Stock',
                        height: 44,
                        expand: true,
                        onPressed: _openReceiveStock,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton.secondary(
                        label: 'Adjust',
                        height: 44,
                        expand: true,
                        onPressed: _onAdjustTap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AppButton.primary(
                  label: 'Start Stocktake',
                  height: 44,
                  expand: true,
                  onPressed: _onStartStocktakeTap,
                ),
              ],
            ),
    );
  }

  Widget _buildStatusBanners() {
    final isOffline = controller.isOffline;
    final hasConflict = controller.hasSyncConflict.value;
    if (!isOffline && !hasConflict) return const SizedBox.shrink();

    return Column(
      children: [
        if (isOffline) ...[
          const SizedBox(height: Dimensions.spaceMd),
          const StockNoticeBanner(
            variant: StockBannerVariant.warning,
            title: 'Offline / sync pending',
            message:
                'You are offline. Stock changes will be queued and synced when the connection returns. Inventory is not updated on the server until sync completes.',
          ),
        ],
        if (hasConflict) ...[
          const SizedBox(height: Dimensions.spaceMd),
          const StockNoticeBanner(
            variant: StockBannerVariant.error,
            title: 'Sync conflict',
            message:
                'A later change was saved on another device. Review this stock record before applying a queued change. No quantity has been overwritten.',
          ),
        ],
      ],
    );
  }

  Widget _buildSearchToolbar() {
    return Obx(
      () => AppSearchToolbar(
        controller: controller.searchController,
        hint: 'Search Medicines',
        filterWidget: PopupMenuButton<String>(
          tooltip: 'Filter medicines',
          position: PopupMenuPosition.under,
          offset: const Offset(0, 6),
          menuPadding: const EdgeInsets.symmetric(vertical: 4),
          color: Colors.white,
          elevation: 4,
          shadowColor: AppColors.shadowMenu,
          surfaceTintColor: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          constraints: const BoxConstraints.tightFor(width: 212),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusControl),
            side: const BorderSide(color: AppColors.borderDefault),
          ),
          onSelected: (value) {
            if (value == 'all') {
              controller.setStatusFilter(null);
            } else {
              final status = MedicineStockStatus.values
                  .firstWhere((s) => s.name == value);
              controller.setStatusFilter(status);
            }
          },
          itemBuilder: (context) {
            final current = controller.selectedStatusFilter.value;
            return [
              _filterMenuItem('all', 'All Medicines', current == null),
              for (final status in MedicineStockStatus.values)
                _filterMenuItem(
                  status.name,
                  status.label,
                  current == status,
                ),
            ];
          },
          child: IgnorePointer(
            child: AppFilterButton(
              isActive: controller.selectedStatusFilter.value != null,
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuEntry<String> _filterMenuItem(
    String value,
    String label,
    bool isSelected,
  ) {
    return AppActionMenuItem<String>(
      value: value,
      label: label,
      height: 44,
      alignment: Alignment.center,
      isHighlighted: isSelected,
      trailingIcon: isSelected ? AppIcons.check : null,
    );
  }

  Widget _buildDesktopStockCard(List<StockMedicineModel> rows) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'Medicines',
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${rows.length} medicines',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _buildDesktopTableHeader(),
          if (rows.isEmpty)
            _buildEmptyState()
          else
            Column(
              children: List.generate(rows.length, (index) {
                return _buildDesktopTableRow(
                  rows[index],
                  isLast: index == rows.length - 1,
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopTableHeader() {
    Text headerLabel(String label) => Text(
          label,
          style: AppTextStyles.label.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        );

    return Container(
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
          Expanded(flex: 2, child: headerLabel('Medicine')),
          Expanded(flex: 2, child: headerLabel('Strength')),
          Expanded(flex: 3, child: headerLabel('Stock Location')),
          Expanded(flex: 2, child: headerLabel('Available Qty')),
          Expanded(flex: 2, child: headerLabel('Reorder Level')),
          Expanded(flex: 2, child: headerLabel('Expiry')),
          Expanded(flex: 2, child: headerLabel('Stock Status')),
          Expanded(flex: 2, child: headerLabel('Action')),
        ],
      ),
    );
  }

  Widget _buildDesktopTableRow(
    StockMedicineModel medicine, {
    required bool isLast,
  }) {
    final (bg, fg) = medicine.status.badgeColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              medicine.name,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              medicine.strength,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              medicine.location,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${medicine.availableQty}',
              style: AppTextStyles.tabular(
                AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${medicine.reorderLevel}',
              style: AppTextStyles.tabular(
                AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              medicine.nearestExpiry,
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
                label: medicine.status.label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => openMedicineStockDetailsPage(
                  context,
                  medicine: medicine,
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
    );
  }

  Widget _buildTabletGrid(List<StockMedicineModel> rows) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StockMedicineCard(
                  medicine: rows[i],
                  onViewDetails: () => openMedicineStockDetailsPage(
                    context,
                    medicine: rows[i],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: i + 1 < rows.length
                    ? _StockMedicineCard(
                        medicine: rows[i + 1],
                        onViewDetails: () => openMedicineStockDetailsPage(
                          context,
                          medicine: rows[i + 1],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildMobileList(List<StockMedicineModel> rows) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _StockMedicineCard(
            medicine: rows[i],
            onViewDetails: () => openMedicineStockDetailsPage(
              context,
              medicine: rows[i],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    final hasFilter = controller.hasActiveFilter;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: const Icon(
                AppIcons.stock,
                size: 24,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No medicines',
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'No medicines are recorded at this location yet.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (hasFilter) ...[
              const SizedBox(height: 16),
              AppButton.secondary(
                label: 'Clear filters',
                height: 40,
                onPressed: controller.clearFilters,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StockMedicineCard extends StatelessWidget {
  const _StockMedicineCard({
    required this.medicine,
    required this.onViewDetails,
  });

  final StockMedicineModel medicine;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = medicine.status.badgeColors;
    return StockCard(
      padding: const EdgeInsets.all(16),
      child: Column(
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
                      medicine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      medicine.strength,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StockStatusBadge(
                label: medicine.status.label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.borderDefault),
          StockFieldMetric(label: 'Location', value: medicine.location),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StockFieldMetric(
                  label: 'Available Qty',
                  value: '${medicine.availableQty}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StockFieldMetric(
                  label: 'Reorder Level',
                  value: '${medicine.reorderLevel}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StockFieldMetric(
                  label: 'Expiry',
                  value: medicine.nearestExpiry,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
