import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/models/dispensing_model.dart';
import 'package:tendryn/features/pharmacy/views/dispensing_review_view.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens the Stock check & batch selection page inside [AppShell] with
/// bottom navigation and mobile brand header hidden on Mobile & Tablet.
void openStockCheckPage(
  BuildContext context, {
  required DispensingPrescriptionModel prescription,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.stockCheck),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.dispensing,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: StockCheckView(
          prescription: prescription,
          onClose: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class _StockBatch {
  const _StockBatch({
    required this.batchCode,
    required this.expiry,
    required this.availableText,
    required this.availableTablets,
    required this.isExpired,
  });

  final String batchCode;
  final String expiry;
  final String availableText;
  final int availableTablets;
  final bool isExpired;
}

class StockCheckView extends StatefulWidget {
  const StockCheckView({
    super.key,
    required this.prescription,
    this.onClose,
  });

  final DispensingPrescriptionModel prescription;
  final VoidCallback? onClose;

  @override
  State<StockCheckView> createState() => _StockCheckViewState();
}

class _StockCheckViewState extends State<StockCheckView> {
  static const List<_StockBatch> _batches = [
    _StockBatch(
      batchCode: 'BATCH-2025-A12',
      expiry: '15 Jan 2027',
      availableText: '80 tablets',
      availableTablets: 80,
      isExpired: false,
    ),
    _StockBatch(
      batchCode: 'BATCH-2025-B04',
      expiry: '02 Jun 2027',
      availableText: '100 tablets',
      availableTablets: 100,
      isExpired: false,
    ),
    _StockBatch(
      batchCode: 'BATCH-2024-Z09',
      expiry: '10 Sep 2025',
      availableText: '40 tablets',
      availableTablets: 40,
      isExpired: true,
    ),
  ];

  String _selectedBatchCode = 'BATCH-2025-A12';

  VoidCallback _resolveClose(BuildContext context) {
    return widget.onClose ?? () => Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final handleClose = _resolveClose(context);
    if (ResponsiveHelper.isDesktop(context)) {
      return _buildDesktopLayout(context, handleClose);
    }
    if (ResponsiveHelper.isTablet(context)) {
      return _buildTabletLayout(context, handleClose);
    }
    return _buildMobileLayout(context, handleClose);
  }

  Widget _buildDesktopLayout(BuildContext context, VoidCallback handleClose) {
    final content = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.pageMarginDesktop,
        vertical: Dimensions.pageSectionGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DesktopBackPill(onTap: handleClose),
          const SizedBox(height: Dimensions.spaceMd),
          const AppPageHeader(
            title: 'Stock check & batch selection',
            subtitle:
                'Select an in-date batch with sufficient quantity. Earliest expiry is listed first. Inventory is not reduced until dispensing is confirmed.',
          ),
          const SizedBox(height: Dimensions.spaceLg),
          _buildMedicineCard(showTitle: false),
          const SizedBox(height: 16),
          _buildBatchesCard(isDesktop: true),
          const SizedBox(height: 16),
          _buildValidationCard(),
          const SizedBox(height: 20),
          _buildActionButtons(handleClose),
        ],
      ),
    );

    if (Scaffold.maybeOf(context) != null) return content;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(child: content),
    );
  }

  Widget _buildTabletLayout(BuildContext context, VoidCallback handleClose) {
    return Scaffold(
      backgroundColor: AppColors.backgroundApp,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.pageMarginTablet,
              vertical: 16,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _BoxedBackButton(onTap: handleClose),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Stock check & batch selection',
                        style: AppTextStyles.h2.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Select an in-date batch with sufficient quantity. Earliest expiry is listed first. Inventory is not reduced until dispensing is confirmed.',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.pageMarginTablet,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMedicineCard(showTitle: true),
                  const SizedBox(height: 16),
                  _buildBatchesCard(isDesktop: false),
                  const SizedBox(height: 16),
                  _buildValidationCard(),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.pageMarginTablet,
              vertical: 14,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.borderDefault)),
            ),
            child: SafeArea(
              top: false,
              child: _buildActionButtons(handleClose),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, VoidCallback handleClose) {
    return Scaffold(
      backgroundColor: AppColors.backgroundApp,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.borderDefault)),
            ),
            child: Row(
              children: [
                _BoxedBackButton(onTap: handleClose, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Stock check & batch selection',
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select an in-date batch with sufficient quantity. Earliest expiry is listed first. Inventory is not reduced until dispensing is confirmed.',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildMedicineCard(showTitle: true),
                    const SizedBox(height: 14),
                    _buildBatchesCard(isDesktop: false),
                    const SizedBox(height: 14),
                    _buildValidationCard(),
                    const SizedBox(height: 16),
                    _buildActionButtons(handleClose),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineCard({required bool showTitle}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle) ...[
            Text(
              'Prescribed medicine',
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
          ],
          _TwoColRow(
            leftLabel: 'Medicine',
            leftValue: widget.prescription.medicine,
            rightLabel: 'Required quantity',
            rightValue: '60 tablets',
          ),
          const SizedBox(height: 14),
          const _TwoColRow(
            leftLabel: 'Available stock (all batches)',
            leftValue: '180 tablets',
            rightLabel: 'Stock location',
            rightValue: 'Main pharmacy store',
          ),
        ],
      ),
    );
  }

  Widget _buildBatchesCard({required bool isDesktop}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isDesktop) ...[
            Text(
              'Batches (earliest expiry first)',
              style: AppTextStyles.h3.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
          ],
          ..._batches.map((batch) {
            final isSelected =
                !batch.isExpired && _selectedBatchCode == batch.batchCode;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BatchCard(
                batch: batch,
                isSelected: isSelected,
                isDesktop: isDesktop,
                onTap: batch.isExpired
                    ? null
                    : () => setState(() => _selectedBatchCode = batch.batchCode),
              ),
            );
          }),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.feedbackInfoTint,
              borderRadius: BorderRadius.circular(Dimensions.radiusControl),
            ),
            child: Row(
              children: [
                const Icon(
                  AppIcons.info,
                  size: 16,
                  color: AppColors.feedbackInfo,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Expired batches cannot be selected. Demo batch data — not a live inventory record.',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.feedbackInfo,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: const _TwoColRow(
        leftLabel: 'Quantity to dispense',
        leftValue: '60',
        rightLabel: 'Validation',
        rightValue: 'Within available batch quantity',
      ),
    );
  }

  Widget _buildActionButtons(VoidCallback handleClose) {
    return Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Cancel',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: handleClose,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'Continue to review',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: () {
              final batch = _batches.firstWhere(
                (b) => b.batchCode == _selectedBatchCode,
                orElse: () => _batches.first,
              );
              openDispensingReviewPage(
                context,
                prescription: widget.prescription,
                batchCode: batch.batchCode,
                expiry: batch.expiry,
                availableTablets: batch.availableTablets,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BatchCard extends StatelessWidget {
  const _BatchCard({
    required this.batch,
    required this.isSelected,
    required this.isDesktop,
    this.onTap,
  });

  final _StockBatch batch;
  final bool isSelected;
  final bool isDesktop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = batch.isExpired
        ? AppColors.statusCancelledTint
        : isSelected
            ? AppColors.brandTint
            : Colors.white;
    final borderColor = batch.isExpired
        ? AppColors.errorAlertBorder
        : isSelected
            ? AppColors.brandPrimary
            : AppColors.borderDefault;
    final statusColor = batch.isExpired
        ? AppColors.safetyCriticalText
        : isSelected
            ? AppColors.brandPrimary
            : AppColors.textSecondary;
    final statusLabel = batch.isExpired
        ? 'Expired — not selectable'
        : isSelected
            ? 'Selected'
            : 'Selectable';

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        side: BorderSide(color: borderColor, width: isSelected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: isDesktop
              ? Row(
                  children: [
                    _BatchIndicator(
                      isExpired: batch.isExpired,
                      isSelected: isSelected,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 3,
                      child: _FieldCell(
                        label: 'Batch',
                        value: batch.batchCode,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: _FieldCell(label: 'Expiry', value: batch.expiry),
                    ),
                    Expanded(
                      flex: 2,
                      child: _FieldCell(
                        label: 'Available',
                        value: batch.availableText,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          statusLabel,
                          textAlign: TextAlign.end,
                          style: AppTextStyles.label.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _BatchIndicator(
                        isExpired: batch.isExpired,
                        isSelected: isSelected,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldCell(label: 'Batch', value: batch.batchCode),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _FieldCell(
                                  label: 'Expiry',
                                  value: batch.expiry,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _FieldCell(
                                  label: 'Available',
                                  value: batch.availableText,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _FieldCell(
                                  label: 'Status',
                                  value: statusLabel,
                                  valueColor: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _BatchIndicator extends StatelessWidget {
  const _BatchIndicator({
    required this.isExpired,
    required this.isSelected,
  });

  final bool isExpired;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    if (isExpired) {
      return const Icon(
        AppIcons.close,
        size: 18,
        color: AppColors.safetyCriticalText,
      );
    }
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.brandPrimary : AppColors.textSecondary,
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandPrimary,
                ),
              ),
            )
          : null,
    );
  }
}

class _TwoColRow extends StatelessWidget {
  const _TwoColRow({
    required this.leftLabel,
    required this.leftValue,
    required this.rightLabel,
    required this.rightValue,
  });

  final String leftLabel;
  final String leftValue;
  final String rightLabel;
  final String rightValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _FieldCell(label: leftLabel, value: leftValue)),
        const SizedBox(width: 16),
        Expanded(child: _FieldCell(label: rightLabel, value: rightValue)),
      ],
    );
  }
}

class _FieldCell extends StatelessWidget {
  const _FieldCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppTextStyles.body.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _DesktopBackPill extends StatelessWidget {
  const _DesktopBackPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.brandTint,
      borderRadius: BorderRadius.circular(Dimensions.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                AppIcons.chevronLeft,
                size: 16,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(width: 4),
              Text(
                'Back to Dispensing',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoxedBackButton extends StatelessWidget {
  const _BoxedBackButton({required this.onTap, this.size = 44});

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        side: const BorderSide(color: AppColors.borderDefault),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: const Center(
            child: Icon(
              AppIcons.chevronLeft,
              size: 20,
              color: AppColors.brandPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
