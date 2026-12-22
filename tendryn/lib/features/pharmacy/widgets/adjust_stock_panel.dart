import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/features/pharmacy/views/stock_result_view.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/widgets/common/app_button.dart';

/// Opens Adjust stock panel:
/// Desktop right drawer, Tablet full-page without bottom nav, Mobile sheet.
Future<void> showAdjustStockPanel(
  BuildContext context, {
  StockMedicineModel? initialMedicine,
  StockBatchModel? initialBatch,
  bool requireApproval = false,
}) {
  final parentNav = Navigator.of(context);
  return showStockResponsivePanel<void>(
    context,
    routeName: '/pharmacy/stock/adjust',
    builder: (ctx, close) => _AdjustStockPanel(
      parentContext: context,
      parentNavigator: parentNav,
      initialMedicine: initialMedicine,
      initialBatch: initialBatch,
      requireApproval: requireApproval,
      onClose: close,
    ),
  );
}

class _AdjustStockPanel extends StatefulWidget {
  const _AdjustStockPanel({
    required this.parentContext,
    required this.parentNavigator,
    this.initialMedicine,
    this.initialBatch,
    this.requireApproval = false,
    required this.onClose,
  });

  final BuildContext parentContext;
  final NavigatorState parentNavigator;
  final StockMedicineModel? initialMedicine;
  final StockBatchModel? initialBatch;
  final bool requireApproval;
  final VoidCallback onClose;

  @override
  State<_AdjustStockPanel> createState() => _AdjustStockPanelState();
}

class _AdjustStockPanelState extends State<_AdjustStockPanel> {
  late final StockController _controller;
  late StockMedicineModel _medicine;
  late StockBatchModel _batch;
  AdjustmentDirection _direction = AdjustmentDirection.decrease;
  AdjustmentReason _reason = AdjustmentReason.damaged;
  late final TextEditingController _qtyController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _controller = StockController.to;
    final candidate = widget.initialMedicine ??
        _controller.defaultTransferMedicine ??
        _controller.medicines.first;
    _medicine = _controller.resolveMedicine(candidate);
    _batch = widget.initialBatch ??
        _medicine.batches.firstWhereOrNull((b) => !b.isExpired) ??
        const StockBatchModel(
          batchCode: 'BATCH-2025-A12',
          availableQty: 80,
          expiryDate: '15 Jan 2027',
          location: 'Main pharmacy store',
          status: BatchStatus.expiringSoon,
        );
    _qtyController = TextEditingController(text: '10')
      ..addListener(() => setState(() {}));
    _notesController =
        TextEditingController(text: 'Broken blister packs (demo)');
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int? get _parsedQty => int.tryParse(_qtyController.text.trim());

  int? get _resultingQty {
    final qty = _parsedQty;
    if (qty == null || qty <= 0) return null;
    final delta = _direction == AdjustmentDirection.decrease ? -qty : qty;
    return _batch.availableQty + delta;
  }

  bool get _hasInvalidQty {
    final qty = _parsedQty;
    if (qty == null || qty <= 0) return true;
    final resulting = _resultingQty;
    return resulting != null && resulting < 0;
  }

  void _submit() {
    if (_hasInvalidQty) return;
    final qty = _parsedQty!;
    final delta = _direction == AdjustmentDirection.decrease ? -qty : qty;
    final changeLabel = delta >= 0 ? '+$delta' : '−${delta.abs()}';
    final needsApproval =
        widget.requireApproval || _reason == AdjustmentReason.countCorrection;
    final medicine = _controller.resolveMedicine(_medicine);
    final batch = _batch;
    final reason = _reason;
    final staffName = _controller.currentStaffName;
    final parentCtx = widget.parentContext;
    final parentNav = widget.parentNavigator;

    final resultingQty = _controller.adjustStock(
      targetMedicine: medicine,
      targetBatch: batch,
      direction: _direction,
      quantity: qty,
      reason: reason,
      requiresApproval: needsApproval,
    );

    widget.onClose();

    if (needsApproval) {
      openStockResultPage(
        parentCtx,
        navigator: parentNav,
        config: StockResultConfig(
          title: 'Adjustment · Approval required',
          subtitle: 'Submitted for approval. Stock has not changed yet.',
          bannerVariant: StockBannerVariant.warning,
          bannerTitle: 'Pending approval',
          bannerMessage:
              '$changeLabel ${medicine.fullTitle} · ${reason.label} · ${batch.batchCode} is waiting for approval. Inventory stays at ${batch.availableQty} until approved.',
          placePrimaryInHeader: true,
          primaryLabel: 'View Stock',
          onPrimary: () => parentNav.popUntil((r) => r.isFirst),
          rows: [
            (label: 'Requested by', value: staffName, valueColor: null),
            (label: 'Submitted', value: '31 Oct 2026 · 12:10', valueColor: null),
            (label: 'Reason', value: reason.label, valueColor: null),
            (label: 'Status', value: 'Approval pending', valueColor: null),
          ],
        ),
      );
      return;
    }

    openStockResultPage(
      parentCtx,
      navigator: parentNav,
      config: StockResultConfig(
        title: 'Adjustment completed',
        subtitle: 'The adjustment has been applied and recorded in movement history.',
        bannerVariant: StockBannerVariant.success,
        bannerTitle: 'Stock updated',
        bannerMessage:
            '$changeLabel ${medicine.fullTitle} · ${reason.label} · ${batch.batchCode}. Resulting quantity is $resultingQty.',
        placePrimaryInHeader: true,
        primaryLabel: 'View Stock',
        onPrimary: () => parentNav.popUntil((r) => r.isFirst),
        rows: [
          (label: 'Medicine', value: medicine.fullTitle, valueColor: null),
          (label: 'Batch', value: batch.batchCode, valueColor: null),
          (
            label: 'Current before',
            value: '${batch.availableQty}',
            valueColor: null,
          ),
          (label: 'Change', value: changeLabel, valueColor: null),
          (
            label: 'Resulting quantity',
            value: '$resultingQty',
            valueColor: null,
          ),
          (label: 'Reason', value: reason.label, valueColor: null),
          (label: 'Adjusted by', value: staffName, valueColor: null),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final qty = _parsedQty;
    final resulting = _resultingQty;
    final invalid = _hasInvalidQty;

    return StockPanelScaffold(
      title: 'Adjust stock',
      subtitle: invalid
          ? 'This quantity is not valid. Stock has not changed.'
          : 'Auditable adjustment. Stock changes only after confirm or approval.',
      onClose: widget.onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (invalid) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.error,
              title: 'Invalid quantity',
              message: qty == null || qty <= 0
                  ? 'Enter a valid quantity greater than 0.'
                  : 'Adjustment cannot take batch stock below zero. ${_batch.batchCode} has ${_batch.availableQty} tablets available.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          StockKeyValueCard(
            rows: [
              (label: 'Medicine', value: _medicine.fullTitle, valueColor: null),
              (label: 'Location', value: _batch.location, valueColor: null),
              if (!invalid)
                (label: 'Batch', value: _batch.batchCode, valueColor: null),
              (
                label: 'Current quantity',
                value: '${_batch.availableQty} tablets',
                valueColor: null,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Direction',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<AdjustmentDirection>(
            initialValue: _direction,
            isExpanded: true,
            decoration: stockInputDecoration(),
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
            items: AdjustmentDirection.values
                .map(
                  (d) => DropdownMenuItem<AdjustmentDirection>(
                    value: d,
                    child: Text(d.label),
                  ),
                )
                .toList(),
            onChanged: (next) {
              if (next != null) setState(() => _direction = next);
            },
          ),
          const SizedBox(height: 14),
          Text(
            'Quantity',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _qtyController,
            keyboardType: TextInputType.number,
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
            decoration: stockInputDecoration(hasError: invalid),
          ),
          if (invalid) ...[
            const SizedBox(height: 6),
            Text(
              qty == null || qty <= 0
                  ? 'Enter a quantity greater than 0.'
                  : 'Quantity exceeds available batch stock. The resulting quantity would be ${resulting ?? 0}.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.safetyCriticalText,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Reason',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AdjustmentReason.values.map((reason) {
              final selected = _reason == reason;
              return ChoiceChip(
                label: Text(reason.label),
                selected: selected,
                showCheckmark: false,
                selectedColor: AppColors.brandTint,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: selected
                      ? AppColors.brandPrimary
                      : AppColors.borderDefault,
                ),
                labelStyle: AppTextStyles.label.copyWith(
                  fontSize: 13,
                  color: selected
                      ? AppColors.brandPrimary
                      : AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
                onSelected: (_) => setState(() => _reason = reason),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'Notes',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _notesController,
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
            decoration: stockInputDecoration(),
          ),
          if (!invalid && resulting != null) ...[
            const SizedBox(height: 16),
            StockNoticeBanner(
              variant: StockBannerVariant.info,
              message:
                  'Resulting quantity will be $resulting. Adjustments cannot take a batch below zero.',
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
              label: 'Review Adjustment',
              height: Dimensions.buttonMinHeight,
              expand: true,
              onPressed: invalid ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}
