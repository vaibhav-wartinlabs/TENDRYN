import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/controllers/suppliers_controller.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/features/pharmacy/views/po_details_view.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/features/pharmacy/widgets/suppliers_dialogs.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens Receive Stock against a Purchase Order (`s29–s34, s36–s37, s40–s42`)
/// with bottom nav and mobile header hidden on Tablet & Mobile.
void openReceiveAgainstPoPage(
  BuildContext context, {
  required PharmacyPurchaseOrderModel order,
  bool simulateFailure = false,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.receiveAgainstPo),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.receiveAgainstPo,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: ReceiveAgainstPoView(
          order: order,
          simulateFailure: simulateFailure,
          onBack: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

enum _ReceivePoStep { form, review, success }

class ReceiveAgainstPoView extends StatefulWidget {
  const ReceiveAgainstPoView({
    super.key,
    required this.order,
    this.simulateFailure = false,
    this.onBack,
  });

  final PharmacyPurchaseOrderModel order;
  final bool simulateFailure;
  final VoidCallback? onBack;

  @override
  State<ReceiveAgainstPoView> createState() => _ReceiveAgainstPoViewState();
}

class _ReceiveAgainstPoViewState extends State<ReceiveAgainstPoView> {
  late final SuppliersController _suppliersController;
  late final TextEditingController _qtyController;
  late final TextEditingController _batchController;
  late final TextEditingController _expiryController;
  late String _location;
  late String _receiptRef;

  String? _qtyError;
  String? _batchError;
  String? _expiryError;
  String? _locationError;
  _ReceivePoStep _step = _ReceivePoStep.form;
  PurchaseOrderReceiptModel? _savedReceipt;
  int _updatedStockQty = 0;

  @override
  void initState() {
    super.initState();
    _suppliersController = SuppliersController.to;
    final current = _suppliersController.resolveOrder(widget.order);
    _receiptRef = _suppliersController.nextReceiptRefFor(current);
    final remaining = current.totalOutstanding;
    _qtyController = TextEditingController(text: '$remaining');
    _batchController = TextEditingController(
      text: current.receipts.isEmpty
          ? 'BATCH-B-2612 (demo)'
          : 'BATCH-B-2701 (demo)',
    );
    _expiryController = TextEditingController(
      text: current.receipts.isEmpty ? '30 Nov 2027' : '31 Jan 2028',
    );
    _location = StockController.availableLocations.first;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _batchController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  int get _errorCount =>
      [_qtyError, _batchError, _expiryError, _locationError]
          .where((e) => e != null)
          .length;

  bool _isPastDate(String text) {
    final lower = text.trim().toLowerCase();
    return lower.contains('2024') ||
        lower.contains('2025') ||
        lower == '01 nov 2026';
  }

  void _goToReview() {
    final current = _suppliersController.resolveOrder(widget.order);
    final remaining = current.totalOutstanding;
    final qty = int.tryParse(_qtyController.text.trim());
    final batch = _batchController.text.trim();
    final expiry = _expiryController.text.trim();

    final qtyErr = (qty == null || qty < 1 || qty > remaining)
        ? 'Enter a quantity between 1 and $remaining.'
        : null;
    final batchErr = batch.isEmpty ? 'Enter the batch number.' : null;
    final expiryErr = (expiry.isEmpty || _isPastDate(expiry))
        ? 'Expiry date must be in the future.'
        : null;
    final locErr = _location.isEmpty ? 'Select a stock location.' : null;

    setState(() {
      _qtyError = qtyErr;
      _batchError = batchErr;
      _expiryError = expiryErr;
      _locationError = locErr;
    });

    if (qtyErr == null && batchErr == null && expiryErr == null && locErr == null) {
      setState(() => _step = _ReceivePoStep.review);
    }
  }

  void _confirmReceipt() {
    final current = _suppliersController.resolveOrder(widget.order);
    if (widget.simulateFailure) {
      showReceiptNotRecordedDialog(context, onTryAgain: _confirmReceipt);
      return;
    }

    final qty = int.parse(_qtyController.text.trim());
    final result = _suppliersController.receiveAgainstPurchaseOrder(
      order: current,
      receiptRef: _receiptRef,
      quantity: qty,
      batchCode: _batchController.text.trim(),
      expiryDate: _expiryController.text.trim(),
      location: _location,
    );

    if (result == null) {
      final existing = current.receipts.firstWhere(
        (r) => r.receiptRef == _receiptRef,
        orElse: () => current.receipts.first,
      );
      showReceiptAlreadyRecordedDialog(
        context,
        poNumber: current.poNumber,
        receipt: existing,
        onViewPo: () => openPurchaseOrderDetailsPage(
          context,
          order: current,
          replaceCurrent: true,
        ),
      );
      return;
    }

    setState(() {
      _savedReceipt = result.receipt;
      _updatedStockQty = result.updatedStockQty;
      _step = _ReceivePoStep.success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final handleBack = widget.onBack ?? () => Navigator.of(context).maybePop();
    return switch (_step) {
      _ReceivePoStep.form => _buildForm(context, handleBack),
      _ReceivePoStep.review => _buildReview(context),
      _ReceivePoStep.success => _buildSuccess(context, handleBack),
    };
  }

  Widget _buildScaffold({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String backLabel,
    required VoidCallback onBack,
    required Widget body,
    required Widget footer,
    Widget? topBanner,
  }) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isTablet = ResponsiveHelper.isTablet(context);

    if (isDesktop) {
      final content = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.pageMarginDesktop,
          vertical: Dimensions.pageSectionGap,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (topBanner != null) ...[
              topBanner,
              const SizedBox(height: Dimensions.spaceMd),
            ],
            StockBackPill(onTap: onBack, label: backLabel),
            const SizedBox(height: Dimensions.spaceMd),
            AppPageHeader(title: title, subtitle: subtitle),
            const SizedBox(height: Dimensions.spaceLg),
            body,
            const SizedBox(height: 20),
            Align(alignment: Alignment.centerRight, child: footer),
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
            onBack: onBack,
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
                  if (topBanner != null) ...[
                    topBanner,
                    const SizedBox(height: Dimensions.spaceMd),
                  ],
                  if (!isTablet) ...[
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: Dimensions.spaceMd),
                  ],
                  body,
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
            child: SafeArea(top: false, child: footer),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, VoidCallback handleBack) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final current = _suppliersController.resolveOrder(widget.order);
    final item = current.items.first;
    final remaining = current.totalOutstanding;
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final errCount = _errorCount;

    final Widget? topBanner = errCount > 0
        ? StockNoticeBanner(
            variant: StockBannerVariant.error,
            message: 'Fix $errCount ${errCount == 1 ? 'field' : 'fields'} to continue.',
          )
        : (qty > 0 && qty < remaining)
            ? const StockNoticeBanner(
                variant: StockBannerVariant.warning,
                title: 'Proposal — pending PO confirmation',
                message:
                    'Partial receiving is a proposed workflow until the product owner confirms it.',
              )
            : null;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StockCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Purchase order',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 28,
                runSpacing: 12,
                children: [
                  StockFieldMetric(label: 'PO number', value: current.poNumber),
                  StockFieldMetric(label: 'Supplier', value: current.supplierName),
                  StockFieldMetric(label: 'Medicine', value: item.displayLabel),
                  StockFieldMetric(
                    label: 'Ordered',
                    value: '${item.orderedQty} units',
                  ),
                  StockFieldMetric(
                    label: 'Previously received',
                    value: '${item.receivedQty} units',
                  ),
                  StockFieldMetric(
                    label: 'Remaining',
                    value: '$remaining units',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.spaceMd),
        StockCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Receipt details',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Inventory updates only after you confirm the receipt.',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              _buildReadOnlyField('Medicine', item.displayLabel),
              const SizedBox(height: 14),
              _buildTextField(
                label: 'Quantity Received *',
                controller: _qtyController,
                keyboardType: TextInputType.number,
                errorText: _qtyError,
                helperText: 'Up to $remaining units remaining on this order.',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              _buildTextField(
                label: 'Batch Number *',
                controller: _batchController,
                hint: 'Enter batch number',
                errorText: _batchError,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                label: 'Expiry Date *',
                controller: _expiryController,
                hint: '30 Nov 2027',
                errorText: _expiryError,
                suffixIcon: IconButton(
                  tooltip: 'Pick date',
                  icon: const Icon(
                    AppIcons.calendar,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2027, 11, 30),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      const months = [
                        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
                      ];
                      setState(() {
                        _expiryController.text =
                            '${picked.day.toString().padLeft(2, '0')} ${months[picked.month - 1]} ${picked.year}';
                        _expiryError = null;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Destination Stock Location *',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _location,
                isExpanded: true,
                decoration: stockInputDecoration(hasError: _locationError != null),
                items: StockController.availableLocations
                    .map(
                      (loc) => DropdownMenuItem<String>(
                        value: loc,
                        child: Text(loc, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (next) {
                  if (next != null) {
                    setState(() {
                      _location = next;
                      _locationError = null;
                    });
                  }
                },
              ),
              if (_locationError != null) ...[
                const SizedBox(height: 5),
                Text(
                  _locationError!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.safetyCriticalText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final footer = isDesktop
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton.secondary(
                label: 'Cancel',
                height: Dimensions.buttonMinHeight,
                onPressed: handleBack,
              ),
              const SizedBox(width: 12),
              AppButton.primary(
                label: 'Review Stock Receipt',
                height: Dimensions.buttonMinHeight,
                onPressed: _goToReview,
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: 'Cancel',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: handleBack,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton.primary(
                  label: 'Review Stock Receipt',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: _goToReview,
                ),
              ),
            ],
          );

    return _buildScaffold(
      context: context,
      title: 'Receive Stock',
      subtitle: 'Record medicines delivered against ${current.poNumber}.',
      backLabel: 'Back to Purchase Order',
      onBack: handleBack,
      topBanner: topBanner,
      body: body,
      footer: footer,
    );
  }

  Widget _buildReview(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final current = _suppliersController.resolveOrder(widget.order);
    final item = current.items.first;
    final qty = int.parse(_qtyController.text.trim());
    final outstandingAfter = current.totalOutstanding - qty;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StockCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Receipt',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 28,
                runSpacing: 12,
                children: [
                  StockFieldMetric(label: 'Supplier', value: current.supplierName),
                  StockFieldMetric(label: 'PO number', value: current.poNumber),
                  StockFieldMetric(label: 'Receipt reference', value: _receiptRef),
                  StockFieldMetric(label: 'Medicine', value: item.displayLabel),
                  StockFieldMetric(
                    label: 'Quantity being received',
                    value: '$qty units',
                  ),
                  StockFieldMetric(
                    label: 'Batch',
                    value: _batchController.text.trim(),
                  ),
                  StockFieldMetric(
                    label: 'Expiry',
                    value: _expiryController.text.trim(),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.spaceMd),
        StockNoticeBanner(
          variant: StockBannerVariant.success,
          title: 'Destination: $_location',
          message: outstandingAfter > 0
              ? 'Confirming adds $qty units of ${item.medicineName} to $_location. Inventory doesn\'t change before you confirm. $outstandingAfter units stay outstanding on ${current.poNumber}.'
              : 'Confirming adds $qty units of ${item.medicineName} to $_location. Inventory doesn\'t change before you confirm. This completes ${current.poNumber}.',
        ),
      ],
    );

    final footer = isDesktop
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton.secondary(
                label: 'Back to Edit',
                height: Dimensions.buttonMinHeight,
                onPressed: () => setState(() => _step = _ReceivePoStep.form),
              ),
              const SizedBox(width: 12),
              AppButton.primary(
                label: 'Confirm Stock Receipt',
                height: Dimensions.buttonMinHeight,
                onPressed: _confirmReceipt,
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: 'Back to Edit',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: () => setState(() => _step = _ReceivePoStep.form),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton.primary(
                  label: 'Confirm Stock Receipt',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: _confirmReceipt,
                ),
              ),
            ],
          );

    return _buildScaffold(
      context: context,
      title: 'Review Stock Receipt',
      subtitle: 'Check the delivery before it is added to inventory.',
      backLabel: 'Back to Edit',
      onBack: () => setState(() => _step = _ReceivePoStep.form),
      body: body,
      footer: footer,
    );
  }

  Widget _buildSuccess(BuildContext context, VoidCallback handleBack) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final current = _suppliersController.resolveOrder(widget.order);
    final item = current.items.first;
    final receipt = _savedReceipt!;
    final (bg, fg) = current.status.badgeColors;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StockNoticeBanner(
          variant: StockBannerVariant.success,
          title: 'Stock updated',
          message:
              '+${receipt.quantity} ${item.displayLabel} · ${receipt.batchCode} · ${receipt.location}. Available quantity is now $_updatedStockQty units.',
        ),
        const SizedBox(height: Dimensions.spaceMd),
        StockCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Receipt record',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 28,
                runSpacing: 12,
                children: [
                  StockFieldMetric(
                    label: 'Receipt reference',
                    value: receipt.receiptRef,
                  ),
                  StockFieldMetric(label: 'PO', value: current.poNumber),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PO status',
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
                  StockFieldMetric(label: 'Batch', value: receipt.batchCode),
                  StockFieldMetric(label: 'Expiry', value: receipt.expiryDate),
                  StockFieldMetric(label: 'Location', value: receipt.location),
                  StockFieldMetric(
                    label: 'Received by',
                    value: receipt.receivedBy,
                  ),
                  StockFieldMetric(label: 'Date', value: receipt.date),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.spaceMd),
        StockNoticeBanner(
          variant: StockBannerVariant.info,
          message:
              'Stock movement history is updated and linked to ${receipt.receiptRef}. This receipt can\'t be confirmed twice.',
        ),
      ],
    );

    void onReturnPos() {
      _suppliersController.selectedTab.value = 1;
      Navigator.of(context).popUntil((r) => r.isFirst);
    }

    void onViewUpdatedPo() {
      openPurchaseOrderDetailsPage(
        context,
        order: current,
        replaceCurrent: true,
        successBannerTitle:
            current.status == PurchaseOrderStatus.partiallyReceived
                ? 'Partial receipt recorded.'
                : null,
        successBannerMessage:
            current.status == PurchaseOrderStatus.partiallyReceived
                ? '${receipt.receiptRef} · ${receipt.quantity} units added to ${receipt.location}.'
                : null,
      );
    }

    final footer = isDesktop
        ? Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              AppButton.secondary(
                label: 'Return to Purchase Orders',
                height: Dimensions.buttonMinHeight,
                onPressed: onReturnPos,
              ),
              AppButton.secondary(
                label: 'View Stock',
                height: Dimensions.buttonMinHeight,
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
              AppButton.primary(
                label: 'View Updated Purchase Order',
                height: Dimensions.buttonMinHeight,
                onPressed: onViewUpdatedPo,
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton.primary(
                label: 'View Updated Purchase Order',
                expand: true,
                height: Dimensions.buttonMinHeight,
                onPressed: onViewUpdatedPo,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      label: 'Return to Purchase Orders',
                      expand: true,
                      height: 44,
                      onPressed: onReturnPos,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton.secondary(
                      label: 'View Stock',
                      expand: true,
                      height: 44,
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                    ),
                  ),
                ],
              ),
            ],
          );

    return _buildScaffold(
      context: context,
      title: 'Stock Received Successfully',
      subtitle: 'The received medicines have been recorded in inventory.',
      backLabel: 'Back to Purchase Order',
      onBack: handleBack,
      body: body,
      footer: footer,
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(Dimensions.radiusControl),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Text(
            value,
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    String? errorText,
    String? helperText,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
          decoration: stockInputDecoration(hasError: errorText != null).copyWith(
            hintText: hint,
            suffixIcon: suffixIcon,
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.safetyCriticalText,
            ),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: 5),
          Text(
            helperText,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
