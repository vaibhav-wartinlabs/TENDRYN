import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/billing/controllers/billing_controller.dart';
import 'package:tendryn/features/billing/widgets/billing_invoice_card.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_search_toolbar.dart';

class BillingMobile extends GetView<BillingController> {
  const BillingMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(Dimensions.pageMarginMobile),
      children: [
        // 1. Header
        const AppPageHeader(
          title: 'Billing',
          subtitle: '29 Sep 2026 · 12 patients currently in queue',
        ),
        const SizedBox(height: 16),

        // 2. Summary Metric Cards (2 in a row + 1 full width)
        Row(
          children: const [
            Expanded(
              child: _MetricCardMobile(
                label: 'To collect',
                value: 'R 2,150',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _MetricCardMobile(
                label: 'Paid today',
                value: 'R 8,450',
              ),
            ),
          ],
        ),
        const SizedBox(height: Dimensions.sectionContentGap),
        const _MetricCardMobile(
          label: 'Cash up',
          value: 'Not started',
          fullWidth: true,
        ),
        const SizedBox(height: 16),

        // 3. Search Bar
        AppSearchToolbar(
          hint: 'Search patients or invoice',
          onChanged: controller.search,
        ),
        const SizedBox(height: Dimensions.pageSectionGap),

        // 4. Recent Invoices
        const Text(
          'Recent Invoices',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: Dimensions.sectionContentGap),
        Obx(() {
          final list = controller.filteredInvoices;
          if (list.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Text(
                'No invoices found',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          return Column(
            children: [
              for (final inv in list)
                BillingInvoiceCard(invoice: inv),
            ],
          );
        }),
        const SizedBox(height: 16),

        // 5. Bottom Action Buttons
        AppButton.primary(
          label: 'Cash Up',
          onPressed: controller.onCashUp,
          expand: true,
        ),
        const SizedBox(height: 10),
        AppButton.secondary(
          label: 'Outstanding balances',
          onPressed: controller.onOutstandingBalances,
          expand: true,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _MetricCardMobile extends StatelessWidget {
  const _MetricCardMobile({
    required this.label,
    required this.value,
    this.fullWidth = false,
  });

  final String label;
  final String value;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.tabular(
              AppTextStyles.h2.copyWith(
                color: AppColors.textPrimary,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
