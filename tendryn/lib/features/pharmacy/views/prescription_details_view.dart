import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/core/utils/app_notice.dart';
import 'package:tendryn/features/pharmacy/models/dispensing_model.dart';
import 'package:tendryn/features/pharmacy/views/stock_check_view.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens the Prescription Details page inside [AppShell] with bottom
/// navigation and mobile brand header hidden on Mobile & Tablet.
void openPrescriptionDetailsPage(
  BuildContext context, {
  required DispensingPrescriptionModel prescription,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.prescriptionDetails),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.dispensing,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: PrescriptionDetailsView(
          prescription: prescription,
          onClose: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class PrescriptionDetailsView extends StatelessWidget {
  const PrescriptionDetailsView({
    super.key,
    required this.prescription,
    this.onClose,
  });

  final DispensingPrescriptionModel prescription;
  final VoidCallback? onClose;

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
          // _buildCriticalAlertBanner(),
          // const SizedBox(height: Dimensions.spaceMd),
          _DesktopBackPill(onTap: handleClose),
          const SizedBox(height: Dimensions.spaceMd),
          const AppPageHeader(
            title: 'Prescription details',
            subtitle:
                'Review the prescribed medication and safety information before dispensing.',
          ),
          const SizedBox(height: Dimensions.spaceLg),
          _buildPatientCard(),
          const SizedBox(height: 16),
          _buildMedicationCard(),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: 'Request clarification',
                  height: Dimensions.buttonMinHeight,
                  expand: true,
                  onPressed: () => AppNotice.unavailable('Request clarification'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton.secondary(
                  label: 'Check stock',
                  height: Dimensions.buttonMinHeight,
                  expand: true,
                  onPressed: () => openStockCheckPage(
                    context,
                    prescription: prescription,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton.primary(
                  label: 'Begin dispensing',
                  height: Dimensions.buttonMinHeight,
                  expand: true,
                  onPressed: () => AppNotice.unavailable('Begin dispensing'),
                ),
              ),
            ],
          ),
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
                        'Prescription details',
                        style: AppTextStyles.h2.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Review the prescribed medication and safety information before dispensing.',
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
                  _buildPatientCard(),
                  const SizedBox(height: 16),
                  _buildMedicationCard(),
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
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      label: 'Request clarification',
                      height: Dimensions.buttonMinHeight,
                      expand: true,
                      onPressed: () =>
                          AppNotice.unavailable('Request clarification'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton.secondary(
                      label: 'Check stock',
                      height: Dimensions.buttonMinHeight,
                      expand: true,
                      onPressed: () => openStockCheckPage(
                        context,
                        prescription: prescription,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton.primary(
                      label: 'Begin dispensing',
                      height: Dimensions.buttonMinHeight,
                      expand: true,
                      onPressed: () =>
                          AppNotice.unavailable('Begin dispensing'),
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
                    'Prescription details',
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
                    // _buildCriticalAlertBanner(),
                    // const SizedBox(height: 12),
                    Text(
                      'Review the prescribed medication and safety information before dispensing.',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildPatientCard(),
                    const SizedBox(height: 14),
                    _buildMedicationCard(),
                    const SizedBox(height: 16),
                    AppButton.primary(
                      label: 'Begin dispensing',
                      height: Dimensions.buttonMinHeight,
                      expand: true,
                      onPressed: () =>
                          AppNotice.unavailable('Begin dispensing'),
                    ),
                    const SizedBox(height: 10),
                    AppButton.secondary(
                      label: 'Request clarification',
                      height: Dimensions.buttonMinHeight,
                      expand: true,
                      onPressed: () =>
                          AppNotice.unavailable('Request clarification'),
                    ),
                    const SizedBox(height: 10),
                    AppButton.secondary(
                      label: 'Check stock',
                      height: Dimensions.buttonMinHeight,
                      expand: true,
                      onPressed: () => openStockCheckPage(
                        context,
                        prescription: prescription,
                      ),
                    ),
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
  //       'CRITICAL ALERT · Allergy: Penicillin (anaphylaxis)',
  //       style: AppTextStyles.label.copyWith(
  //         fontSize: 13,
  //         fontWeight: FontWeight.w600,
  //         color: AppColors.safetyCriticalText,
  //       ),
  //     ),
  //   );
  // }

  Widget _buildPatientCard() {
    return _SectionCard(
      title: 'Patient & prescription',
      child: Column(
        children: [
          _TwoColRow(
            leftLabel: 'Patient',
            leftValue: prescription.patientName,
            rightLabel: 'Patient ID',
            rightValue: prescription.folderNumber,
          ),
          const SizedBox(height: 14),
          _TwoColRow(
            leftLabel: 'Prescribing doctor',
            leftValue: prescription.prescribedBy,
            rightLabel: 'Prescription reference',
            rightValue: prescription.rxNumber,
          ),
          const SizedBox(height: 14),
          _TwoColRow(
            leftLabel: 'Prescription date',
            leftValue: prescription.prescribedDate,
            rightLabel: 'Status',
            rightValue: prescription.status.label,
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard() {
    return _SectionCard(
      title: 'Medication (from approved prescription)',
      child: Column(
        children: [
          _TwoColRow(
            leftLabel: 'Medicine',
            leftValue: prescription.medicine,
            rightLabel: 'Dose',
            rightValue: '1 tablet',
          ),
          const SizedBox(height: 14),
          const _TwoColRow(
            leftLabel: 'Frequency',
            leftValue: 'Twice daily with meals',
            rightLabel: 'Duration',
            rightValue: '30 days',
          ),
          const SizedBox(height: 14),
          const _TwoColRow(
            leftLabel: 'Quantity',
            leftValue: '60 tablets',
            rightLabel: 'Instructions',
            rightValue: 'As directed on prescription',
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
                    "Pharmacists cannot silently edit the doctor's prescription. Request clarification if needed.",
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
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: AppTextStyles.h3.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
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
