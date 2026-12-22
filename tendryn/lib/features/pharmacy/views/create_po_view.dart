import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/controllers/suppliers_controller.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/features/pharmacy/views/po_details_view.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/features/pharmacy/widgets/suppliers_dialogs.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_shell.dart';

/// Opens Create Purchase Order -> Review Purchase Order -> PO Submitted
/// (`s15–s18, s21, s46`) with bottom nav and mobile header hidden on Tablet/Mobile.
void openCreatePurchaseOrderPage(
  BuildContext context, {
  PharmacySupplierModel? initialSupplier,
  StockMedicineModel? initialMedicine,
  bool startedFromStock = false,
  bool simulateSubmitError = false,
}) {
  Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      settings: const RouteSettings(name: AppRoutes.createPurchaseOrder),
      pageBuilder: (ctx, animation, secondaryAnimation) => AppShell(
        route: AppRoutes.createPurchaseOrder,
        hideBottomNavigation: true,
        hideMobileHeader: true,
        child: CreatePurchaseOrderView(
          initialSupplier: initialSupplier,
          initialMedicine: initialMedicine,
          startedFromStock: startedFromStock,
          simulateSubmitError: simulateSubmitError,
          onBack: () => Navigator.of(ctx).pop(),
        ),
      ),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

class _DraftLine {
  _DraftLine({this.medicineId, String qty = ''})
      : qtyController = TextEditingController(text: qty);

  String? medicineId;
  final TextEditingController qtyController;
  String? qtyError;

  void dispose() => qtyController.dispose();
}

enum _PoStep { form, review, submitted }

class CreatePurchaseOrderView extends StatefulWidget {
  const CreatePurchaseOrderView({
    super.key,
    this.initialSupplier,
    this.initialMedicine,
    this.startedFromStock = false,
    this.simulateSubmitError = false,
    this.onBack,
  });

  final PharmacySupplierModel? initialSupplier;
  final StockMedicineModel? initialMedicine;
  final bool startedFromStock;
  final bool simulateSubmitError;
  final VoidCallback? onBack;

  @override
  State<CreatePurchaseOrderView> createState() =>
      _CreatePurchaseOrderViewState();
}

class _CreatePurchaseOrderViewState extends State<CreatePurchaseOrderView> {
  late final SuppliersController _suppliersController;
  late final StockController _stockController;

  String? _selectedSupplierId;
  final List<_DraftLine> _lines = [];
  String? _supplierError;
  bool _showValidationBanner = false;
  _PoStep _step = _PoStep.form;
  PharmacyPurchaseOrderModel? _submittedOrder;

  @override
  void initState() {
    super.initState();
    _suppliersController = SuppliersController.to;
    _stockController = StockController.to;
    _selectedSupplierId = widget.initialSupplier?.id ??
        (widget.startedFromStock && _suppliersController.suppliers.isNotEmpty
            ? _suppliersController.suppliers.first.id
            : null);
    _lines.add(
      _DraftLine(
        medicineId: widget.initialMedicine?.id,
        qty: widget.initialMedicine != null ? '50' : '',
      ),
    );
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  PharmacySupplierModel? get _selectedSupplier => _selectedSupplierId == null
      ? null
      : _suppliersController.findSupplierById(_selectedSupplierId!);

  int get _validationIssueCount {
    var count = _supplierError != null ? 1 : 0;
    for (final line in _lines) {
      if (line.qtyError != null) count++;
    }
    return count;
  }

  bool _validate() {
    String? supErr;
    if (_selectedSupplierId == null) {
      supErr = 'Select a supplier.';
    }
    var hasLineError = false;
    for (final line in _lines) {
      final qty = int.tryParse(line.qtyController.text.trim());
      if (line.medicineId == null) {
        line.qtyError = 'Select a medicine.';
        hasLineError = true;
      } else if (qty == null || qty < 1) {
        line.qtyError = 'Enter a quantity of 1 or more.';
        hasLineError = true;
      } else {
        line.qtyError = null;
      }
    }
    setState(() {
      _supplierError = supErr;
      _showValidationBanner = supErr != null || hasLineError;
    });
    return !_showValidationBanner;
  }

  void _goToReview() {
    if (!_validate()) return;
    setState(() => _step = _PoStep.review);
  }

  List<PurchaseOrderItemModel> _buildOrderItems() {
    return _lines.map((line) {
      final med = _stockController.medicines
              .firstWhereOrNull((m) => m.id == line.medicineId) ??
          _stockController.medicines.first;
      final qty = int.tryParse(line.qtyController.text.trim()) ?? 1;
      return PurchaseOrderItemModel(
        medicineId: med.id,
        medicineName: med.name,
        strength: med.strength,
        orderedQty: qty,
      );
    }).toList();
  }

  void _submitOrder() {
    final supplier = _selectedSupplier;
    if (supplier == null) return;
    if (widget.simulateSubmitError) {
      showPoNotSubmittedDialog(context, onTryAgain: _submitOrder);
      return;
    }
    final created = _suppliersController.createPurchaseOrder(
      supplier: supplier,
      items: _buildOrderItems(),
    );
    setState(() {
      _submittedOrder = created;
      _step = _PoStep.submitted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final handleBack = widget.onBack ?? () => Navigator.of(context).maybePop();
    return switch (_step) {
      _PoStep.form => _buildFormScaffold(context, handleBack),
      _PoStep.review => _buildReviewScaffold(context),
      _PoStep.submitted => _buildSubmittedScaffold(context, handleBack),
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

  Widget _buildFormScaffold(BuildContext context, VoidCallback handleBack) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final selectedSupplier = _selectedSupplier;
    final firstMed = _lines.isNotEmpty && _lines.first.medicineId != null
        ? _stockController.medicines
            .firstWhereOrNull((m) => m.id == _lines.first.medicineId)
        : null;
    final issueCount = _validationIssueCount;

    final Widget? topBanner = _showValidationBanner && issueCount > 0
        ? StockNoticeBanner(
            variant: StockBannerVariant.error,
            message:
                'Fix $issueCount ${issueCount == 1 ? 'issue' : 'issues'} to review this order.',
          )
        : widget.startedFromStock && widget.initialMedicine != null
            ? StockNoticeBanner(
                variant: StockBannerVariant.info,
                message:
                    'Started from Stock for ${widget.initialMedicine!.name}. Nothing is ordered until you review and submit.',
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
                'Supplier',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Supplier *',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedSupplierId,
                isExpanded: true,
                hint: const Text('Select a supplier'),
                decoration: stockInputDecoration(hasError: _supplierError != null),
                items: _suppliersController.suppliers
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: s.id,
                        child: Text(s.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  setState(() {
                    _selectedSupplierId = id;
                    _supplierError = null;
                  });
                },
              ),
              if (_supplierError != null) ...[
                const SizedBox(height: 5),
                Text(
                  _supplierError!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.safetyCriticalText,
                  ),
                ),
              ],
              if (selectedSupplier != null) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    StockFieldMetric(
                      label: 'Contact person',
                      value: selectedSupplier.contactPerson,
                    ),
                    StockFieldMetric(
                      label: 'Phone',
                      value: selectedSupplier.phone,
                    ),
                    StockFieldMetric(
                      label: 'Email',
                      value: selectedSupplier.email,
                    ),
                  ],
                ),
              ],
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
                'Medicines',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add medicines from the approved formulary. Quantities must be 1 or more.',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < _lines.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _buildMedicineLineEditor(i, isDesktop: isDesktop),
              ],
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  AppButton.secondary(
                    label: 'Add Another Medicine',
                    height: 40,
                    onPressed: () {
                      setState(() => _lines.add(_DraftLine()));
                    },
                  ),
                  Text(
                    'Order total  Not available — pricing not configured',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (firstMed != null) ...[
                const SizedBox(height: 12),
                StockNoticeBanner(
                  variant: StockBannerVariant.info,
                  message:
                      '${firstMed.name} has ${firstMed.availableQty} units available against a reorder level of ${firstMed.reorderLevel}. Choose a quantity that suits your clinic\'s needs.',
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
                label: 'Review Purchase Order',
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
                  label: 'Review Purchase Order',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: _goToReview,
                ),
              ),
            ],
          );

    return _buildScaffold(
      context: context,
      title: 'Create Purchase Order',
      subtitle: 'Select a supplier and add medicines for replenishment.',
      backLabel:
          widget.startedFromStock ? 'Back to Stock Details' : 'Back to Purchase Orders',
      onBack: handleBack,
      topBanner: topBanner,
      body: body,
      footer: footer,
    );
  }

  Widget _buildMedicineLineEditor(int index, {required bool isDesktop}) {
    final line = _lines[index];
    final med = line.medicineId == null
        ? null
        : _stockController.medicines
            .firstWhereOrNull((m) => m.id == line.medicineId);

    final dropdown = DropdownButtonFormField<String>(
      initialValue: line.medicineId,
      isExpanded: true,
      hint: const Text('Select medicine'),
      decoration: stockInputDecoration(),
      items: _stockController.medicines
          .map(
            (m) => DropdownMenuItem<String>(
              value: m.id,
              child: Text(m.name, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (id) {
        setState(() {
          line.medicineId = id;
          line.qtyError = null;
        });
      },
    );

    final qtyField = TextField(
      controller: line.qtyController,
      keyboardType: TextInputType.number,
      style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
      decoration: stockInputDecoration(hasError: line.qtyError != null)
          .copyWith(hintText: 'Enter quantity'),
      onChanged: (_) {
        if (line.qtyError != null) setState(() => line.qtyError = null);
      },
    );

    final deleteButton = IconButton(
      onPressed: _lines.length <= 1
          ? null
          : () {
              final removed = _lines.removeAt(index);
              removed.dispose();
              setState(() {});
            },
      tooltip: 'Remove medicine',
      icon: const Icon(
        Icons.delete_outline,
        size: 18,
        color: AppColors.safetyCriticalText,
      ),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundApp,
        borderRadius: BorderRadius.circular(Dimensions.radiusControl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            Row(
              children: [
                Expanded(flex: 3, child: dropdown),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Text(
                    med?.strength ?? '—',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: qtyField),
                const SizedBox(width: 12),
                const Expanded(child: Text('—')),
                const SizedBox(width: 8),
                deleteButton,
              ],
            )
          else ...[
            dropdown,
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StockFieldMetric(
                    label: 'Strength',
                    value: med?.strength ?? '—',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: qtyField),
                deleteButton,
              ],
            ),
          ],
          if (line.qtyError != null) ...[
            const SizedBox(height: 6),
            Text(
              line.qtyError!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.safetyCriticalText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewScaffold(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final supplier = _selectedSupplier!;
    final items = _buildOrderItems();

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StockCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order summary',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  StockFieldMetric(label: 'Supplier', value: supplier.name),
                  const StockFieldMetric(
                    label: 'PO reference',
                    value: 'Assigned on submit',
                  ),
                  const StockFieldMetric(
                    label: 'Order date',
                    value: '08 Dec 2026',
                  ),
                  StockFieldMetric(
                    label: 'Created by',
                    value: _suppliersController.currentStaffName,
                  ),
                  const StockFieldMetric(
                    label: 'Total',
                    value: 'Not available — pricing not configured',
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Medicines',
                      style: AppTextStyles.h3.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${items.length} ${items.length == 1 ? 'item' : 'items'}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StockKeyValueCard(
                rows: [
                  for (final item in items)
                    (
                      label: item.displayLabel,
                      value: '${item.orderedQty} units',
                      valueColor: null,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: Dimensions.spaceMd),
        const StockNoticeBanner(
          variant: StockBannerVariant.info,
          message:
              'Submitting records the order. Available stock does not change until the delivery is received and recorded.',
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
                onPressed: () => setState(() => _step = _PoStep.form),
              ),
              const SizedBox(width: 12),
              AppButton.primary(
                label: 'Submit Purchase Order',
                height: Dimensions.buttonMinHeight,
                onPressed: _submitOrder,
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
                  onPressed: () => setState(() => _step = _PoStep.form),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton.primary(
                  label: 'Submit Purchase Order',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: _submitOrder,
                ),
              ),
            ],
          );

    return _buildScaffold(
      context: context,
      title: 'Review Purchase Order',
      subtitle: 'Check the order before you submit it.',
      backLabel: 'Back to Edit',
      onBack: () => setState(() => _step = _PoStep.form),
      body: body,
      footer: footer,
    );
  }

  Widget _buildSubmittedScaffold(
    BuildContext context,
    VoidCallback handleBack,
  ) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final order = _submittedOrder!;
    final firstItem = order.items.first;
    final stockMed = _stockController.medicines
        .firstWhereOrNull((m) => m.id == firstItem.medicineId);
    final (bg, fg) = order.status.badgeColors;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StockNoticeBanner(
          variant: StockBannerVariant.success,
          title: '${order.poNumber} · ${order.supplierName} · Submitted',
          message: stockMed != null
              ? 'Available stock for ${stockMed.name} stays at ${stockMed.availableQty} until this delivery is received.'
              : 'Available stock remains unchanged until this delivery is received.',
        ),
        const SizedBox(height: Dimensions.spaceMd),
        StockCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order record',
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  StockFieldMetric(label: 'PO reference', value: order.poNumber),
                  StockFieldMetric(label: 'Supplier', value: order.supplierName),
                  StockFieldMetric(label: 'Order date', value: order.orderDate),
                  StockFieldMetric(label: 'Items', value: '${order.totalItems}'),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      StockStatusBadge(
                        label: order.status.label,
                        backgroundColor: bg,
                        textColor: fg,
                      ),
                    ],
                  ),
                  const StockFieldMetric(label: 'Total', value: 'Not available'),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    void onReturn() {
      _suppliersController.selectedTab.value = 1;
      Navigator.of(context).popUntil((r) => r.isFirst);
    }

    void onViewPo() {
      openPurchaseOrderDetailsPage(context, order: order, replaceCurrent: true);
    }

    final footer = isDesktop
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton.secondary(
                label: 'Return to Purchase Orders',
                height: Dimensions.buttonMinHeight,
                onPressed: onReturn,
              ),
              const SizedBox(width: 12),
              AppButton.primary(
                label: 'View Purchase Order',
                height: Dimensions.buttonMinHeight,
                onPressed: onViewPo,
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: 'Return to Purchase Orders',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: onReturn,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton.primary(
                  label: 'View Purchase Order',
                  expand: true,
                  height: Dimensions.buttonMinHeight,
                  onPressed: onViewPo,
                ),
              ),
            ],
          );

    return _buildScaffold(
      context: context,
      title: 'Purchase Order Submitted',
      subtitle: 'The purchase order has been recorded successfully.',
      backLabel: 'Back to Purchase Orders',
      onBack: handleBack,
      body: body,
      footer: footer,
    );
  }
}
