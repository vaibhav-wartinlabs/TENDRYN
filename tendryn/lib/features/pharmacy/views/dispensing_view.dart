import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/core/utils/app_notice.dart';
import 'package:tendryn/features/pharmacy/controllers/dispensing_controller.dart';
import 'package:tendryn/features/pharmacy/models/dispensing_model.dart';
import 'package:tendryn/features/pharmacy/views/prescription_details_view.dart';
import 'package:tendryn/features/pharmacy/views/stock_check_view.dart';
import 'package:tendryn/widgets/common/app_action_menu.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_pagination_footer.dart';
import 'package:tendryn/widgets/common/app_search_toolbar.dart';

/// Pharmacist Dispensing queue screen across Desktop, Tablet, and Mobile.
class DispensingView extends StatefulWidget {
  const DispensingView({super.key});

  @override
  State<DispensingView> createState() => _DispensingViewState();
}

class _DispensingViewState extends State<DispensingView> {
  late final DispensingController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<DispensingController>()
        ? Get.find<DispensingController>()
        : Get.put(DispensingController());
  }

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

    final body = SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPad,
        vertical: verticalPad,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPageHeader(
            title: 'Dispensing',
            subtitle: 'Review prescriptions and dispense medication to patients.',
            trailing: isTablet
                ? AppButton.primary(
                    label: 'Search',
                    onPressed: controller.focusSearch,
                  )
                : null,
          ),
          const SizedBox(height: Dimensions.spaceMd),
          _buildSearchToolbar(),
          const SizedBox(height: Dimensions.spaceLg),
          if (isDesktop)
            _buildDesktopQueueCard()
          else if (isTablet)
            _buildTabletContent()
          else
            _buildMobileContent(),
        ],
      ),
    );

    if (Scaffold.maybeOf(context) != null) return body;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(child: body),
    );
  }

  Widget _buildSearchToolbar() {
    return Obx(
      () => AppSearchToolbar(
        controller: controller.searchController,
        focusNode: controller.searchFocusNode,
        hint: 'Search patient, prescription or doctor',
        filterWidget: PopupMenuButton<String>(
          tooltip: 'Filter prescriptions',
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
            } else if (value == 'awaiting') {
              controller.setStatusFilter(DispensingStatus.awaitingDispensing);
            } else if (value == 'dispensed') {
              controller.setStatusFilter(DispensingStatus.dispensed);
            }
          },
          itemBuilder: (context) {
            final current = controller.selectedStatusFilter.value;
            return [
              _filterMenuItem('all', 'All Prescriptions', current == null),
              _filterMenuItem(
                'awaiting',
                'Awaiting Dispensing',
                current == DispensingStatus.awaitingDispensing,
              ),
              _filterMenuItem(
                'dispensed',
                'Dispensed',
                current == DispensingStatus.dispensed,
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

  // ── Desktop Table Card ────────────────────────────────────────────────────
  Widget _buildDesktopQueueCard() {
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
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Dispensing queue',
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${controller.awaitingCount} awaiting dispensing · ${controller.dispensedCount} dispensed',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildDesktopTableHeader(),
          Obx(() {
            final rows = controller.pagedPrescriptions;
            if (rows.isEmpty) {
              return _buildEmptyState();
            }
            return Column(
              children: List.generate(rows.length, (index) {
                return _buildDesktopTableRow(
                  rows[index],
                  isLast: index == rows.length - 1,
                );
              }),
            );
          }),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
            child: Obx(
              () => AppPaginationFooter(
                currentPage: controller.currentPage.value,
                totalPages: controller.totalPages,
                rangeLabel: controller.rangeLabel,
                onPageSelected: (page) => controller.currentPage.value = page,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTableHeader() {
    Text headerLabel(String label, {TextAlign align = TextAlign.start}) => Text(
          label,
          textAlign: align,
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
          Expanded(flex: 3, child: headerLabel('Patient')),
          Expanded(flex: 3, child: headerLabel('Medicine')),
          Expanded(flex: 2, child: headerLabel('Prescribed')),
          Expanded(flex: 2, child: headerLabel('Status')),
          SizedBox(
            width: 64,
            child: headerLabel('Action', align: TextAlign.center),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTableRow(
    DispensingPrescriptionModel item, {
    required bool isLast,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: isLast
          ? null
          : const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.borderDefault),
              ),
            ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.patientName,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.folderNumber,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                item.medicine,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              item.prescribedDate,
              style: AppTextStyles.body.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _DispensingStatusPill(status: item.status),
            ),
          ),
          SizedBox(
            width: 64,
            child: Center(child: _buildActionMenu(item)),
          ),
        ],
      ),
    );
  }

  // ── Tablet 2-Column Card Grid ─────────────────────────────────────────────
  Widget _buildTabletContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dispensing queue',
          style: AppTextStyles.h3.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final rows = controller.pagedPrescriptions;
          if (rows.isEmpty) return _buildEmptyState();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: rows.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 172,
                ),
                itemBuilder: (context, index) =>
                    _buildQueueCard(rows[index]),
              ),
              const SizedBox(height: 16),
              AppPaginationFooter(
                currentPage: controller.currentPage.value,
                totalPages: controller.totalPages,
                rangeLabel: controller.rangeLabel,
                onPageSelected: (page) => controller.currentPage.value = page,
              ),
            ],
          );
        }),
      ],
    );
  }

  // ── Mobile Stacked Cards ──────────────────────────────────────────────────
  Widget _buildMobileContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dispensing queue',
          style: AppTextStyles.h3.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final rows = controller.pagedPrescriptions;
          if (rows.isEmpty) return _buildEmptyState();
          return Column(
            children: [
              ...rows.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildQueueCard(item),
                ),
              ),
              const SizedBox(height: 4),
              AppPaginationFooter(
                currentPage: controller.currentPage.value,
                totalPages: controller.totalPages,
                rangeLabel: controller.rangeLabel,
                showMobileRange: true,
                onPageSelected: (page) => controller.currentPage.value = page,
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildQueueCard(DispensingPrescriptionModel item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  item.rxNumber,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _DispensingStatusPill(status: item.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.patientName,
            style: AppTextStyles.h3.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            item.folderNumber,
            style: AppTextStyles.caption.copyWith(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item.medicine} · ${item.prescribedDate}',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _buildActionMenu(item),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionMenu(DispensingPrescriptionModel item) {
    return PopupMenuButton<String>(
      tooltip: 'Actions',
      offset: const Offset(0, 44),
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
        switch (value) {
          case 'open_prescription':
            openPrescriptionDetailsPage(context, prescription: item);
          case 'begin_dispensing':
            AppNotice.unavailable('Begin dispensing');
          case 'check_stock':
            openStockCheckPage(context, prescription: item);
          case 'request_clarification':
            AppNotice.unavailable('Request clarification');
        }
      },
      itemBuilder: (context) => const [
        AppActionMenuItem<String>(
          value: 'open_prescription',
          label: 'Open prescription',
        ),
        AppActionMenuItem<String>(
          value: 'begin_dispensing',
          label: 'Begin dispensing',
        ),
        AppActionMenuItem<String>(
          value: 'check_stock',
          label: 'Check stock',
        ),
        AppActionMenuItem<String>(
          value: 'request_clarification',
          label: 'Request clarification',
        ),
      ],
      child: const AppActionsBoxButton(),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No prescriptions match your search',
              style: AppTextStyles.h3.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try clearing the search query or status filter.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            AppButton.secondary(
              label: 'Clear filters',
              onPressed: controller.clearFilters,
            ),
          ],
        ),
      ),
    );
  }
}

class _DispensingStatusPill extends StatelessWidget {
  const _DispensingStatusPill({required this.status});

  final DispensingStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = status.badgeColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.badgePaddingX,
        vertical: Dimensions.badgePaddingY,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Dimensions.radiusPill),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.caption.copyWith(
          color: fg,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
