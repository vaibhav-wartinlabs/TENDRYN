import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/core/utils/app_notice.dart';
import 'package:tendryn/features/pharmacy/models/dispensing_model.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens the Dispensing completed confirmation page inside [AppShell] with
/// bottom navigation and mobile brand header hidden on Mobile & Tablet.
void openDispensingCompletedPage(
  BuildContext context, {
  required DispensingPrescriptionModel prescription,
  required String batchCode,
  int dispensedTablets = 60,
  String dispensedBy = 'Sipho Mokoena',
  String dispensedAt = '31 Oct 2026 · 11:42',
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.dispensingCompleted),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.dispensing,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: DispensingCompletedView(
          prescription: prescription,
          batchCode: batchCode,
          dispensedTablets: dispensedTablets,
          dispensedBy: dispensedBy,
          dispensedAt: dispensedAt,
          onReturnToQueue: () => _popBackToDispensingQueue(ctx),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

void _popBackToDispensingQueue(BuildContext context) {
  final nav = Navigator.of(context);
  if (!nav.canPop()) return;
  nav.popUntil(
    (route) => route.isFirst || route.settings.name == AppRoutes.dispensing,
  );
}

class DispensingCompletedView extends StatelessWidget {
  const DispensingCompletedView({
    super.key,
    required this.prescription,
    required this.batchCode,
    this.dispensedTablets = 60,
    this.dispensedBy = 'Sipho Mokoena',
    this.dispensedAt = '31 Oct 2026 · 11:42',
    this.onReturnToQueue,
  });

  final DispensingPrescriptionModel prescription;
  final String batchCode;
  final int dispensedTablets;
  final String dispensedBy;
  final String dispensedAt;
  final VoidCallback? onReturnToQueue;

  static const String _pageTitle = 'Dispensing review';
  static const String _pageSubtitle =
      'Final check before the dispensing transaction is committed. Inventory will reduce only after you confirm.';

  VoidCallback _resolveReturn(BuildContext context) {
    return onReturnToQueue ?? () => _popBackToDispensingQueue(context);
  }

  @override
  Widget build(BuildContext context) {
    final handleReturn = _resolveReturn(context);
    if (ResponsiveHelper.isDesktop(context)) {
      return _buildDesktopLayout(context, handleReturn);
    }
    if (ResponsiveHelper.isTablet(context)) {
      return _buildTabletLayout(context, handleReturn);
    }
    return _buildMobileLayout(context, handleReturn);
  }

  Widget _buildDesktopLayout(BuildContext context, VoidCallback handleReturn) {
    final content = SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.pageMarginDesktop,
        vertical: Dimensions.pageSectionGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DesktopBackPill(onTap: handleReturn),
          const SizedBox(height: Dimensions.spaceMd),
          const AppPageHeader(
            title: _pageTitle,
            subtitle: _pageSubtitle,
          ),
          const SizedBox(height: Dimensions.spaceMd),
          _buildCompletedBanner(),
          const SizedBox(height: Dimensions.spaceLg),
          _buildSummaryCard(),
          const SizedBox(height: 20),
          _buildActionButtons(handleReturn, isMobile: false),
        ],
      ),
    );

    if (Scaffold.maybeOf(context) != null) return content;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(child: content),
    );
  }

  Widget _buildTabletLayout(BuildContext context, VoidCallback handleReturn) {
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
                _BoxedBackButton(onTap: handleReturn),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _pageTitle,
                        style: AppTextStyles.h2.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _pageSubtitle,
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
                  _buildCompletedBanner(),
                  const SizedBox(height: 16),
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
              child: _buildActionButtons(handleReturn, isMobile: false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, VoidCallback handleReturn) {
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
                _BoxedBackButton(onTap: handleReturn, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _pageTitle,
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
                      _pageSubtitle,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildCompletedBanner(),
                    const SizedBox(height: 16),
                    _buildSummaryCard(),
                    const SizedBox(height: 16),
                    _buildActionButtons(handleReturn, isMobile: true),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedBanner() {
    final summaryLine =
        '${prescription.patientName} · ${prescription.medicine} · $dispensedTablets tablets · $batchCode. Available to billing separately — invoice is not marked paid.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.feedbackInfoTint,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dispensing completed',
            style: AppTextStyles.label.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.feedbackInfo,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            summaryLine,
            style: AppTextStyles.caption.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.feedbackInfo,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final rows = <(String, String, String, String)>[
      (
        'Patient',
        '${prescription.patientName} · ${prescription.folderNumber}',
        'Prescription',
        prescription.rxNumber,
      ),
      (
        'Medicine',
        prescription.medicine,
        'Quantity dispensed',
        '$dispensedTablets tablets',
      ),
      (
        'Batch',
        batchCode,
        'Dispensed by',
        dispensedBy,
      ),
      (
        'Date / time',
        dispensedAt,
        'Register',
        'Recorded — no delete',
      ),
    ];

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
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _TwoColRow(
              leftLabel: rows[i].$1,
              leftValue: rows[i].$2,
              rightLabel: rows[i].$3,
              rightValue: rows[i].$4,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    VoidCallback handleReturn, {
    required bool isMobile,
  }) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton.primary(
            label: 'Print medicine label',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: () => AppNotice.unavailable('Print medicine label'),
          ),
          const SizedBox(height: 10),
          AppButton.secondary(
            label: 'Return to queue',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: handleReturn,
          ),
          const SizedBox(height: 10),
          AppButton.secondary(
            label: 'View dispensing record',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: () => AppNotice.unavailable('View dispensing record'),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: AppButton.secondary(
            label: 'Return to queue',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: handleReturn,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.secondary(
            label: 'View dispensing record',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: () => AppNotice.unavailable('View dispensing record'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton.primary(
            label: 'Print medicine label',
            height: Dimensions.buttonMinHeight,
            expand: true,
            onPressed: () => AppNotice.unavailable('Print medicine label'),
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
