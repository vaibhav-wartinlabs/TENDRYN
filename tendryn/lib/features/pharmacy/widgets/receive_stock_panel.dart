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
import 'package:tendryn/widgets/common/app_button.dart';

/// Opens Receive stock form -> Review receipt -> Stock received / failed:
/// Desktop right drawer, Tablet full-page without bottom nav, Mobile sheet.
Future<void> showReceiveStockPanel(
  BuildContext context, {
  StockMedicineModel? initialMedicine,
  String? initialSupplier,
  String? initialPurchaseOrder,
  bool simulateFailure = false,
}) {
  final parentNav = Navigator.of(context);
  return showStockResponsivePanel<void>(
    context,
    routeName: '/pharmacy/stock/receive',
    builder: (ctx, close) => _ReceiveStockPanel(
      parentContext: context,
      parentNavigator: parentNav,
      initialMedicine: initialMedicine,
      initialSupplier: initialSupplier,
      initialPurchaseOrder: initialPurchaseOrder,
      simulateFailure: simulateFailure,
      onClose: close,
    ),
  );
}

class _ReceiveStockPanel extends StatefulWidget {
  const _ReceiveStockPanel({
    required this.parentContext,
    required this.parentNavigator,
    this.initialMedicine,
    this.initialSupplier,
    this.initialPurchaseOrder,
    this.simulateFailure = false,
    required this.onClose,
  });

  final BuildContext parentContext;
  final NavigatorState parentNavigator;
  final StockMedicineModel? initialMedicine;
  final String? initialSupplier;
  final String? initialPurchaseOrder;
  final bool simulateFailure;
  final VoidCallback onClose;

  @override
  State<_ReceiveStockPanel> createState() => _ReceiveStockPanelState();
}

class _ReceiveStockPanelState extends State<_ReceiveStockPanel> {
  late final StockController _controller;
  late StockMedicineModel _selectedMedicine;
  late final TextEditingController _qtyController;
  late final TextEditingController _batchController;
  late final TextEditingController _expiryController;
  late final TextEditingController _locationController;
  late final TextEditingController _supplierController;
  late final TextEditingController _poController;

  bool _isReviewStep = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = StockController.to;
    _selectedMedicine = widget.initialMedicine ?? _controller.medicines.first;
    _qtyController = TextEditingController(text: '100');
    _batchController = TextEditingController(text: 'BATCH-2026-C01');
    _expiryController = TextEditingController(text: '12 Aug 2027');
    _locationController = TextEditingController(text: _selectedMedicine.location);
    _supplierController = TextEditingController(
      text: widget.initialSupplier ?? 'Demo Med Supplies (demo)',
    );
    _poController = TextEditingController(
      text: widget.initialPurchaseOrder ?? 'PO-0018 (demo)',
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _batchController.dispose();
    _expiryController.dispose();
    _locationController.dispose();
    _supplierController.dispose();
    _poController.dispose();
    super.dispose();
  }

  void _goToReview() {
    final qty = int.tryParse(_qtyController.text.trim());
    final batch = _batchController.text.trim();
    final expiry = _expiryController.text.trim();

    if (qty == null || qty <= 0) {
      setState(() => _validationError = 'Enter a valid quantity greater than 0.');
      return;
    }
    if (batch.isEmpty) {
      setState(() => _validationError = 'Batch number is required.');
      return;
    }
    if (expiry.isEmpty) {
      setState(() => _validationError = 'Expiry date is required.');
      return;
    }

    setState(() {
      _validationError = null;
      _isReviewStep = true;
    });
  }

  void _confirmReceipt() {
    final qty = int.parse(_qtyController.text.trim());
    final batch = _batchController.text.trim();
    final expiry = _expiryController.text.trim();
    final location = _locationController.text.trim().isEmpty
        ? _selectedMedicine.location
        : _locationController.text.trim();
    final medicine = _controller.resolveMedicine(_selectedMedicine);
    final supplier = _supplierController.text.trim();
    final po = _poController.text.trim();
    final parentCtx = widget.parentContext;
    final parentNav = widget.parentNavigator;
    final staffName = _controller.currentStaffName;

    widget.onClose();

    final summaryRows = [
      (label: 'Medicine', value: medicine.fullTitle, valueColor: null),
      (label: 'Quantity', value: '$qty', valueColor: null),
      (label: 'Batch', value: batch, valueColor: null),
      (label: 'Expiry', value: expiry, valueColor: null),
      (label: 'Received by', value: staffName, valueColor: null),
      (label: 'Date', value: '31 Oct 2026 · 12:05', valueColor: null),
    ];

    if (widget.simulateFailure) {
      openStockResultPage(
        parentCtx,
        navigator: parentNav,
        config: StockResultConfig(
          title: 'Receive stock failed',
          subtitle: 'The receipt could not be saved. No inventory change was applied.',
          bannerVariant: StockBannerVariant.error,
          bannerTitle: 'Save failed',
          bannerMessage:
              'A validation or sync error occurred while saving the receipt. Try again. Stock has not changed.',
          rows: summaryRows,
          secondaryLabel: 'Cancel',
          onSecondary: () => parentNav.pop(),
          primaryLabel: 'Try Again',
          onPrimary: () {
            parentNav.pop();
            if (parentCtx.mounted) {
              showReceiveStockPanel(
                parentCtx,
                initialMedicine: medicine,
                initialSupplier: supplier,
                initialPurchaseOrder: po,
              );
            }
          },
        ),
      );
      return;
    }

    final updatedQty = _controller.receiveStock(
      targetMedicine: medicine,
      quantity: qty,
      batchNumber: batch,
      expiryDate: expiry,
      location: location,
    );

    openStockResultPage(
      parentCtx,
      navigator: parentNav,
      config: StockResultConfig(
        title: 'Stock received',
        subtitle: 'Receipt confirmed. Batch saved and movement recorded.',
        bannerVariant: StockBannerVariant.success,
        bannerTitle: 'Stock updated',
        bannerMessage:
            '+$qty ${medicine.fullTitle} · $batch · $location. Available quantity is now $updatedQty.',
        rows: summaryRows,
        secondaryLabel: 'View Stock',
        onSecondary: () => parentNav.popUntil((r) => r.isFirst),
        primaryLabel: 'Receive More',
        onPrimary: () {
          parentNav.pop();
          if (parentCtx.mounted) {
            showReceiveStockPanel(
              parentCtx,
              initialMedicine: medicine,
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isReviewStep) {
      return _buildReviewScaffold();
    }

    final isTablet = ResponsiveHelper.isTablet(context);
    final fields = [
      _buildMedicineSelector(),
      _ReceiveField(
        label: 'Quantity received',
        controller: _qtyController,
        keyboardType: TextInputType.number,
      ),
      _ReceiveField(
        label: 'Batch number',
        controller: _batchController,
      ),
      _ReceiveField(
        label: 'Expiry date',
        controller: _expiryController,
      ),
      _ReceiveField(
        label: 'Stock location',
        controller: _locationController,
      ),
      _ReceiveField(
        label: 'Supplier',
        controller: _supplierController,
      ),
    ];
    final poField = _ReceiveField(
      label: 'Purchase order (optional)',
      controller: _poController,
    );

    return StockPanelScaffold(
      title: 'Receive stock',
      subtitle:
          'Record incoming stock with batch and expiry. Inventory updates only after confirm.',
      onClose: widget.onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_validationError != null) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.error,
              message: _validationError!,
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          if (isTablet)
            StockCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < fields.length; i += 2) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: fields[i]),
                        const SizedBox(width: 16),
                        Expanded(
                          child: i + 1 < fields.length
                              ? fields[i + 1]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  poField,
                ],
              ),
            )
          else ...[
            for (final field in fields) ...[
              field,
              const SizedBox(height: 14),
            ],
            poField,
            const SizedBox(height: 16),
            const StockNoticeBanner(
              variant: StockBannerVariant.info,
              message: 'Required: quantity, batch number, and a future expiry date.',
            ),
          ],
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
              label: 'Review Receipt',
              height: Dimensions.buttonMinHeight,
              expand: true,
              onPressed: _goToReview,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewScaffold() {
    final medicine = _controller.resolveMedicine(_selectedMedicine);
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final batch = _batchController.text.trim();
    final expiry = _expiryController.text.trim();
    final location = _locationController.text.trim().isEmpty
        ? medicine.location
        : _locationController.text.trim();
    final supplier = _supplierController.text.trim();
    final po = _poController.text.trim();
    final nextTotal = medicine.availableQty + qty;
    final unit = medicine.form.toLowerCase().endsWith('s')
        ? medicine.form.toLowerCase()
        : '${medicine.form.toLowerCase()}s';

    return StockPanelScaffold(
      title: 'Review receipt',
      subtitle: 'Confirm this receipt to add stock. Nothing is applied until you confirm.',
      onClose: widget.onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StockKeyValueCard(
            rows: [
              (label: 'Medicine', value: medicine.fullTitle, valueColor: null),
              (label: 'Quantity received', value: '$qty $unit', valueColor: null),
              (label: 'Batch', value: batch, valueColor: null),
              (label: 'Expiry', value: expiry, valueColor: null),
              (label: 'Location', value: location, valueColor: null),
              (
                label: 'Supplier',
                value: supplier.isEmpty ? '—' : supplier,
                valueColor: null,
              ),
              (
                label: 'Purchase order',
                value: po.isEmpty ? '—' : po,
                valueColor: null,
              ),
            ],
          ),
          const SizedBox(height: Dimensions.spaceMd),
          StockNoticeBanner(
            variant: StockBannerVariant.info,
            message:
                'After confirm, available quantity becomes $nextTotal and this receipt is recorded in movement history.',
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: AppButton.secondary(
              label: 'Back to Edit',
              height: Dimensions.buttonMinHeight,
              expand: true,
              onPressed: () => setState(() => _isReviewStep = false),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton.primary(
              label: 'Confirm',
              height: Dimensions.buttonMinHeight,
              expand: true,
              onPressed: _confirmReceipt,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineSelector() {
    return Obx(() {
      final items = _controller.medicines;
      final current =
          items.firstWhereOrNull((m) => m.id == _selectedMedicine.id) ??
              items.first;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Medicine',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: current.id,
            isExpanded: true,
            decoration: stockInputDecoration(),
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
            items: items
                .map(
                  (m) => DropdownMenuItem<String>(
                    value: m.id,
                    child: Text(
                      m.fullTitle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (id) {
              final next = items.firstWhereOrNull((m) => m.id == id);
              if (next != null) {
                setState(() {
                  _selectedMedicine = next;
                  _locationController.text = next.location;
                });
              }
            },
          ),
        ],
      );
    });
  }
}

class _ReceiveField extends StatelessWidget {
  const _ReceiveField({
    required this.label,
    required this.controller,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
          decoration: stockInputDecoration(),
        ),
      ],
    );
  }
}
