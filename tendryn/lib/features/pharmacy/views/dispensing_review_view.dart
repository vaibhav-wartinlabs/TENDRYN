import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/role/role_controller.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/dispensing_controller.dart';
import 'package:tendryn/features/pharmacy/models/dispensing_model.dart';
import 'package:tendryn/features/pharmacy/views/dispensing_completed_view.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens the Dispensing review page inside [AppShell] with bottom
/// navigation and mobile brand header hidden on Mobile & Tablet.
void openDispensingReviewPage(
  BuildContext context, {
  required DispensingPrescriptionModel prescription,
  required String batchCode,
  required String expiry,
  required int availableTablets,
  int requiredTablets = 60,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.dispensingReview),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.dispensing,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: DispensingReviewView(
          prescription: prescription,
          batchCode: batchCode,
          expiry: expiry,
          availableTablets: availableTablets,
          requiredTablets: requiredTablets,
          onClose: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class DispensingReviewView extends StatelessWidget {
  const DispensingReviewView({
    super.key,
    required this.prescription,
    required this.batchCode,
    required this.expiry,
    required this.availableTablets,
    this.requiredTablets = 60,
    this.onClose,
  });

  final DispensingPrescriptionModel prescription;
  final String batchCode;
  final String expiry;
  final int availableTablets;
  final int requiredTablets;
  final VoidCallback? onClose;

  int get _remainingAfterConfirm =>
      (availableTablets - requiredTablets).clamp(0, availableTablets);

  VoidCallback _resolveClose(BuildContext context) {
    return onClose ?? () => Navigator.of(context).maybePop();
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
            title: 'Dispensing review',
            subtitle:
                'Final check before the dispensing transaction is committed. Inventory will reduce only after you confirm.',
          ),
          // const SizedBox(height: Dimensions.spaceMd),
          // _buildCriticalAlertBanner(),
          const SizedBox(height: Dimensions.spaceLg),
          _buildSummaryCard(),
          const SizedBox(height: 20),
          _buildActionButtons(context, handleClose),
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
                        'Dispensing review',
                        style: AppTextStyles.h2.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Final check before the dispensing transaction is committed. Inventory will reduce only after you confirm.',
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
                  // _buildCriticalAlertBanner(),
                  // const SizedBox(height: 16),
                  _buildSummaryCard(),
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
              child: _buildActionButtons(context, handleClose),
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
                    'Dispensing review',
                    style: AppTextStyles.h3.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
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
                      'Final check before the dispensing transaction is committed. Inventory will reduce only after you confirm.',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    // const SizedBox(height: 12),
                    // _buildCriticalAlertBanner(),
                    const SizedBox(height: 16),
                    _buildSummaryCard(),
                    const SizedBox(height: 16),
                    _buildActionButtons(context, handleClose),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildCriticalAlertBanner() {
  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
  //     decoration: BoxDecoration(
  //       color: AppColors.statusCancelledTint,
  //       borderRadius: BorderRadius.circular(Dimensions.radiusControl),
  //       border: Border.all(color: AppColors.errorAlertBorder),
  //     ),
  //     child: Text(
  //       'CRITICAL ALERT · Allergy: Penicillin (anaphylaxis) — medicine is Paracetamol (not penicillin).',
  //       style: AppTextStyles.label.copyWith(
  //         fontSize: 13,
  //         fontWeight: FontWeight.w600,
  //         color: AppColors.safetyCriticalText,
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSummaryCard() {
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
          _TwoColRow(
            leftLabel: 'Patient',
            leftValue:
                '${prescription.patientName} · ${prescription.folderNumber}',
            rightLabel: 'Prescription',
            rightValue: prescription.rxNumber,
          ),
          const SizedBox(height: 14),
          _TwoColRow(
            leftLabel: 'Medicine',
            leftValue: prescription.medicine,
            rightLabel: 'Dose / frequency',
            rightValue: '1 tablet · Twice daily with meals',
          ),
          const SizedBox(height: 14),
          _TwoColRow(
            leftLabel: 'Selected batch',
            leftValue: batchCode,
            rightLabel: 'Expiry',
            rightValue: expiry,
          ),
          const SizedBox(height: 14),
          _TwoColRow(
            leftLabel: 'Quantity to dispense',
            leftValue: '$requiredTablets tablets',
            rightLabel: 'Remaining in batch after confirm',
            rightValue: '$_remainingAfterConfirm tablets',
          ),
          const SizedBox(height: 16),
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
                    'Invoice payment is a separate process and is not marked paid by dispensing.',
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

  void _confirmDispensing(BuildContext context) {
    final updated = Get.isRegistered<DispensingController>()
        ? (DispensingController.to.markDispensed(prescription.id) ??
            prescription.copyWith(status: DispensingStatus.dispensed))
        : prescription.copyWith(status: DispensingStatus.dispensed);
    final dispensedBy = Get.isRegistered<RoleController>()
        ? RoleController.to.currentRole.value.demoUserName
        : 'Sipho Mokoena';
    openDispensingCompletedPage(
      context,
      prescription: updated,
      batchCode: batchCode,
      dispensedTablets: requiredTablets,
      dispensedBy: dispensedBy,
    );
  }

  Widget _buildActionButtons(BuildContext context, VoidCallback handleClose) {
    return Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Back / edit selection',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: handleClose,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'Confirm dispensing',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: () => _confirmDispensing(context),
          ),
        ),
      ],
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
  const _FieldCell({required this.label, required this.value});

  final String label;
  final String value;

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
            color: AppColors.textPrimary,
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
