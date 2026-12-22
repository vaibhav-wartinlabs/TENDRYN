import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/features/pharmacy/views/stock_result_view.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens Stocktake count sheet inside [AppShell] with bottom nav hidden on
/// Tablet & Mobile.
void openStocktakePage(
  BuildContext context, {
  StockMedicineModel? targetMedicine,
  bool isVarianceReview = false,
  bool simulateFailure = false,
}) {
  if (!isVarianceReview) {
    StockController.to.initStocktake(targetMedicine: targetMedicine);
  }
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: RouteSettings(
        name: isVarianceReview ? AppRoutes.varianceReview : AppRoutes.stocktake,
      ),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.pharmacyStock,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: StocktakeView(
          isVarianceReview: isVarianceReview,
          simulateFailure: simulateFailure,
          onBack: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class StocktakeView extends StatelessWidget {
  const StocktakeView({
    super.key,
    this.isVarianceReview = false,
    this.simulateFailure = false,
    this.onBack,
  });

  final bool isVarianceReview;
  final bool simulateFailure;
  final VoidCallback? onBack;

  void _openEnterCount(BuildContext context, StocktakeRowModel row) {
    showStockResponsivePanel<void>(
      context,
      routeName: '/pharmacy/stock/enter-count',
      builder: (ctx, close) => _EnterCountPanel(row: row, onClose: close),
    );
  }

  void _submitStocktake(BuildContext context) {
    final controller = StockController.to;
    final totals = controller.stocktakeTotals;
    final nav = Navigator.of(context);
    final location = controller.stocktakeRows.isNotEmpty
        ? controller.stocktakeRows.first.location
        : 'Main pharmacy store';
    final medicineName = controller.medicines.first.fullTitle;
    final varianceStr = totals.varianceTotal > 0
        ? '+${totals.varianceTotal}'
        : totals.varianceTotal < 0
            ? '−${totals.varianceTotal.abs()}'
            : '0';

    if (simulateFailure) {
      openStockResultPage(
        context,
        navigator: nav,
        config: StockResultConfig(
          title: 'Stocktake failed',
          subtitle:
              'The stocktake could not be saved. No inventory change was applied.',
          bannerVariant: StockBannerVariant.error,
          bannerTitle: 'Submit failed',
          bannerMessage:
              'The count could not be submitted. Expected and counted quantities are unchanged.',
          primaryLabel: 'Back to Stock',
          placePrimaryInHeader: true,
          onPrimary: () => nav.popUntil((r) => r.isFirst),
          rows: [
            (label: 'Location', value: location, valueColor: null),
            (
              label: 'Expected',
              value: '${totals.expectedTotal}',
              valueColor: null,
            ),
            (
              label: 'Counted',
              value: '${totals.countedTotal}',
              valueColor: null,
            ),
          ],
        ),
      );
      return;
    }

    if (totals.varianceTotal != 0) {
      openStockResultPage(
        context,
        navigator: nav,
        config: StockResultConfig(
          title: 'Stocktake submitted',
          subtitle:
              'The count sheet has been submitted. Stock is unchanged until completion or approval.',
          bannerVariant: StockBannerVariant.warning,
          bannerTitle: 'Pending approval',
          bannerMessage:
              'Variance of $varianceStr on $medicineName is waiting for approval before quantities are updated.',
          primaryLabel: 'View Stock',
          placePrimaryInHeader: true,
          onPrimary: () => nav.popUntil((r) => r.isFirst),
          rows: [
            (
              label: 'Submitted by',
              value: controller.currentStaffName,
              valueColor: null,
            ),
            (
              label: 'Expected',
              value: '${totals.expectedTotal}',
              valueColor: null,
            ),
            (
              label: 'Counted',
              value: '${totals.countedTotal}',
              valueColor: null,
            ),
            (label: 'Status', value: 'Approval pending', valueColor: null),
          ],
        ),
      );
      return;
    }

    openStockResultPage(
      context,
      navigator: nav,
      config: StockResultConfig(
        title: 'Stocktake submitted',
        subtitle:
            'The count sheet has been submitted. Stock is unchanged until completion or approval.',
        bannerVariant: StockBannerVariant.success,
        bannerTitle: 'Submitted',
        bannerMessage:
            '$medicineName · expected ${totals.expectedTotal} · counted ${totals.countedTotal} · variance $varianceStr. Awaiting completion.',
        primaryLabel: 'View Stock',
        placePrimaryInHeader: true,
        onPrimary: () => nav.popUntil((r) => r.isFirst),
        rows: [
          (label: 'Location', value: location, valueColor: null),
          (
            label: 'Submitted by',
            value: controller.currentStaffName,
            valueColor: null,
          ),
          (label: 'Variance', value: varianceStr, valueColor: null),
          (label: 'Status', value: 'Submitted', valueColor: null),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = StockController.to;
    if (controller.stocktakeRows.isEmpty) {
      controller.initStocktake();
    }
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);
    final handleBack = onBack ?? () => Navigator.of(context).maybePop();
    final title = isVarianceReview ? 'Variance review' : 'Stocktake';
    final subtitle = isVarianceReview
        ? 'Review discrepancies before submitting. Stock is not changed until the stocktake is completed or approved.'
        : 'Count on-hand quantities against expected stock. Submit when the count is complete.';

    void onReviewVariance() {
      if (isVarianceReview) {
        handleBack();
      } else {
        openStocktakePage(
          context,
          isVarianceReview: true,
          simulateFailure: simulateFailure,
        );
      }
    }

    final sheetBody = Obx(() {
      final rows = controller.stocktakeRows;
      final totals = controller.stocktakeTotals;
      final varianceText = totals.varianceTotal > 0
          ? '+${totals.varianceTotal}'
          : totals.varianceTotal < 0
              ? '−${totals.varianceTotal.abs()}'
              : '0';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isVarianceReview) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.warning,
              title: 'Stocktake discrepancy',
              message:
                  'Counted total is ${totals.countedTotal} against expected ${totals.expectedTotal} (variance $varianceText). Review before submitting.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          if (!isDesktop && !isTablet) ...[
            Text(
              'Count sheet',
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _MobileStocktakeCard(
                row: rows[i],
                onEnterCount: () => _openEnterCount(context, rows[i]),
              ),
            ],
          ] else
            StockCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Count sheet',
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CountSheetHeader(),
                  const SizedBox(height: 8),
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _CountSheetRow(
                      row: rows[i],
                      onEnterCount: () => _openEnterCount(context, rows[i]),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: Dimensions.spaceMd),
          const StockNoticeBanner(
            variant: StockBannerVariant.info,
            message:
                'Expired batch BATCH-2024-Z09 is excluded. Variance is counted minus expected.',
          ),
        ],
      );
    });

    final secondaryLabel = isVarianceReview ? 'Back to Count' : 'Review variance';

    if (isDesktop) {
      final content = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.pageMarginDesktop,
          vertical: Dimensions.pageSectionGap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StockBackPill(onTap: handleBack),
            const SizedBox(height: Dimensions.spaceMd),
            AppPageHeader(
              title: title,
              subtitle: subtitle,
              trailing: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AppButton.secondary(
                    label: secondaryLabel,
                    height: Dimensions.buttonMinHeight,
                    onPressed: onReviewVariance,
                  ),
                  AppButton.primary(
                    label: 'Submit stocktake',
                    height: Dimensions.buttonMinHeight,
                    onPressed: () => _submitStocktake(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.spaceLg),
            sheetBody,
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
            title: title,
            subtitle: isTablet ? subtitle : null,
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
                      subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: Dimensions.spaceMd),
                  ],
                  sheetBody,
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
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      label: secondaryLabel,
                      expand: true,
                      height: Dimensions.buttonMinHeight,
                      onPressed: onReviewVariance,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton.primary(
                      label: 'Submit stocktake',
                      expand: true,
                      height: Dimensions.buttonMinHeight,
                      onPressed: () => _submitStocktake(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountSheetHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.caption.copyWith(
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
          Expanded(flex: 3, child: Text('Medicine', style: style)),
          Expanded(flex: 3, child: Text('Batch', style: style)),
          Expanded(flex: 2, child: Text('Expected', style: style)),
          Expanded(flex: 2, child: Text('Counted', style: style)),
          Expanded(flex: 2, child: Text('Variance', style: style)),
          Expanded(flex: 3, child: Text('Action', style: style)),
        ],
      ),
    );
  }
}

class _CountSheetRow extends StatelessWidget {
  const _CountSheetRow({
    required this.row,
    required this.onEnterCount,
  });

  final StocktakeRowModel row;
  final VoidCallback onEnterCount;

  @override
  Widget build(BuildContext context) {
    final variance = row.variance;
    final varianceText = variance == null
        ? '—'
        : variance > 0
            ? '+$variance'
            : variance < 0
                ? '−${variance.abs()}'
                : '0';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              row.medicineLabel,
              style: AppTextStyles.label.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              row.batchCode,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${row.expectedQty}',
              style: AppTextStyles.tabular(
                AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              row.countedQty == null ? '—' : '${row.countedQty}',
              style: AppTextStyles.tabular(
                AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              varianceText,
              style: AppTextStyles.tabular(
                AppTextStyles.bodySmall.copyWith(
                  color: variance != null && variance < 0
                      ? AppColors.safetyCriticalText
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: onEnterCount,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: const Text('Enter Count'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileStocktakeCard extends StatelessWidget {
  const _MobileStocktakeCard({
    required this.row,
    required this.onEnterCount,
  });

  final StocktakeRowModel row;
  final VoidCallback onEnterCount;

  @override
  Widget build(BuildContext context) {
    final variance = row.variance;
    final varianceText = variance == null
        ? '—'
        : variance > 0
            ? '+$variance'
            : variance < 0
                ? '−${variance.abs()}'
                : '0';

    return StockCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            row.medicineLabel,
            style: AppTextStyles.label.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            row.batchCode,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StockFieldMetric(
                  label: 'Expected',
                  value: '${row.expectedQty}',
                ),
              ),
              Expanded(
                child: StockFieldMetric(
                  label: 'Counted',
                  value: row.countedQty == null ? '—' : '${row.countedQty}',
                ),
              ),
              Expanded(
                child: StockFieldMetric(
                  label: 'Variance',
                  value: varianceText,
                  valueColor: variance != null && variance < 0
                      ? AppColors.safetyCriticalText
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton.secondary(
            label: 'Enter Count',
            expand: true,
            height: 40,
            onPressed: onEnterCount,
          ),
        ],
      ),
    );
  }
}

class _EnterCountPanel extends StatefulWidget {
  const _EnterCountPanel({
    required this.row,
    required this.onClose,
  });

  final StocktakeRowModel row;
  final VoidCallback onClose;

  @override
  State<_EnterCountPanel> createState() => _EnterCountPanelState();
}

class _EnterCountPanelState extends State<_EnterCountPanel> {
  late final TextEditingController _countedController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.row.countedQty ?? (widget.row.expectedQty - 2).clamp(0, widget.row.expectedQty);
    _countedController = TextEditingController(text: '$initial')
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _countedController.dispose();
    super.dispose();
  }

  int? get _counted => int.tryParse(_countedController.text.trim());

  void _save() {
    final val = _counted;
    if (val == null || val < 0) {
      setState(() => _error = 'Enter a valid non-negative count.');
      return;
    }
    StockController.to.updateStocktakeCount(widget.row.batchCode, val);
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final counted = _counted;
    final variance = counted == null ? null : counted - widget.row.expectedQty;
    final varianceText = variance == null
        ? '—'
        : variance > 0
            ? '+$variance'
            : variance < 0
                ? '−${variance.abs()}'
                : '0';

    return StockPanelScaffold(
      title: 'Enter count',
      subtitle:
          'Enter the physical count for this batch. Variance is calculated automatically.',
      onClose: widget.onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StockKeyValueCard(
            rows: [
              (
                label: 'Medicine',
                value: widget.row.medicineLabel,
                valueColor: null,
              ),
              (label: 'Batch', value: widget.row.batchCode, valueColor: null),
              (label: 'Location', value: widget.row.location, valueColor: null),
              (
                label: 'Expected',
                value: '${widget.row.expectedQty}',
                valueColor: null,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Counted',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _countedController,
            keyboardType: TextInputType.number,
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
            decoration: stockInputDecoration(hasError: _error != null),
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              _error!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.safetyCriticalText,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.backgroundApp,
              borderRadius: BorderRadius.circular(Dimensions.radiusControl),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(
              children: [
                Text(
                  'Variance',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Expanded(
                  child: Text(
                    varianceText,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.tabular(
                      AppTextStyles.label.copyWith(
                        fontWeight: FontWeight.w600,
                        color: variance != null && variance < 0
                            ? AppColors.safetyCriticalText
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const StockNoticeBanner(
            variant: StockBannerVariant.info,
            message:
                'A negative variance means fewer units were counted than expected. Expired batch BATCH-2024-Z09 is not included in this stocktake.',
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: AppButton.secondary(
              label: 'Cancel',
              height: Dimensions.buttonMinHeight,
              expand: true,
              onPressed: widget.onClose,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton.primary(
              label: 'Save count',
              height: Dimensions.buttonMinHeight,
              expand: true,
              onPressed: _save,
            ),
          ),
        ],
      ),
    );
  }
}
