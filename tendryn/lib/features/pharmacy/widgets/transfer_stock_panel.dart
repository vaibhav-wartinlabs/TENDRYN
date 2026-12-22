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

/// Opens Transfer stock form -> Review transfer -> Transfer confirmation:
/// Desktop right drawer, Tablet full-page without bottom nav, Mobile sheet.
Future<void> showTransferStockPanel(
  BuildContext context, {
  StockMedicineModel? initialMedicine,
  StockBatchModel? initialBatch,
}) {
  final parentNav = Navigator.of(context);
  return showStockResponsivePanel<void>(
    context,
    routeName: '/pharmacy/stock/transfer',
    builder: (ctx, close) => _TransferStockPanel(
      parentContext: context,
      parentNavigator: parentNav,
      initialMedicine: initialMedicine,
      initialBatch: initialBatch,
      onClose: close,
    ),
  );
}

class _TransferStockPanel extends StatefulWidget {
  const _TransferStockPanel({
    required this.parentContext,
    required this.parentNavigator,
    this.initialMedicine,
    this.initialBatch,
    required this.onClose,
  });

  final BuildContext parentContext;
  final NavigatorState parentNavigator;
  final StockMedicineModel? initialMedicine;
  final StockBatchModel? initialBatch;
  final VoidCallback onClose;

  @override
  State<_TransferStockPanel> createState() => _TransferStockPanelState();
}

class _TransferStockPanelState extends State<_TransferStockPanel> {
  late final StockController _controller;
  late StockMedicineModel _medicine;
  late StockBatchModel _batch;
  late final TextEditingController _qtyController;
  late String _sourceLocation;
  late String _destinationLocation;

  bool _isReviewStep = false;
  bool _showValidationError = false;

  @override
  void initState() {
    super.initState();
    _controller = StockController.to;
    final candidate = widget.initialMedicine ??
        _controller.defaultTransferMedicine ??
        _controller.medicines.first;
    _medicine = _controller.resolveMedicine(candidate);
    _batch = widget.initialBatch ??
        _medicine.batches.firstWhereOrNull((b) => b.batchCode == 'BATCH-2025-B04') ??
        _medicine.batches.firstWhereOrNull((b) => !b.isExpired) ??
        const StockBatchModel(
          batchCode: 'BATCH-2025-B04',
          availableQty: 100,
          expiryDate: '02 Jun 2027',
          location: 'Main pharmacy store',
          status: BatchStatus.inStock,
        );
    _qtyController = TextEditingController(text: '20')
      ..addListener(() {
        if (_showValidationError) setState(() {});
      });
    _sourceLocation = _batch.location;
    _destinationLocation = StockController.availableLocations.firstWhere(
      (loc) => loc != _sourceLocation,
      orElse: () => 'Emergency cupboard (demo)',
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int? get _parsedQty => int.tryParse(_qtyController.text.trim());

  int get _destinationBefore {
    final dest = _controller.medicines.firstWhereOrNull(
      (m) =>
          m.name == _medicine.name &&
          m.strength == _medicine.strength &&
          m.location == _destinationLocation,
    );
    return dest?.availableQty ?? 0;
  }

  String? get _validationMessage {
    if (_sourceLocation == _destinationLocation) {
      return 'Destination must be different from the source location.';
    }
    final qty = _parsedQty;
    if (qty == null || qty <= 0) {
      return 'Enter a valid quantity greater than 0.';
    }
    if (qty > _batch.availableQty) {
      return 'Quantity cannot exceed available batch stock (${_batch.availableQty} tablets).';
    }
    return null;
  }

  void _goToReview() {
    if (_validationMessage != null) {
      setState(() => _showValidationError = true);
      return;
    }
    setState(() {
      _showValidationError = false;
      _isReviewStep = true;
    });
  }

  void _confirmTransfer() {
    final qty = _parsedQty!;
    final medicine = _controller.resolveMedicine(_medicine);
    final batch = _batch;
    final src = _sourceLocation;
    final dst = _destinationLocation;
    final staffName = _controller.currentStaffName;
    final parentCtx = widget.parentContext;
    final parentNav = widget.parentNavigator;

    final result = _controller.transferStock(
      sourceMedicine: medicine,
      sourceBatch: batch,
      quantity: qty,
      destinationLocation: dst,
    );
    final destBefore = result.destinationAfter - qty;

    widget.onClose();

    openStockResultPage(
      parentCtx,
      navigator: parentNav,
      config: StockResultConfig(
        title: 'Transfer confirmation',
        subtitle: 'The transfer has been applied. Combined quantity is unchanged.',
        bannerVariant: StockBannerVariant.success,
        bannerTitle: 'Stock moved',
        bannerMessage:
            '$qty tablets of ${medicine.name} ${medicine.strength} · ${batch.batchCode} moved from $src to $dst.',
        placePrimaryInHeader: true,
        primaryLabel: 'View Stock',
        onPrimary: () => parentNav.popUntil((r) => r.isFirst),
        rows: [
          (
            label: 'Source',
            value: '$src · ${batch.availableQty} → ${result.sourceAfter}',
            valueColor: null,
          ),
          (
            label: 'Destination',
            value: '$dst · $destBefore → ${result.destinationAfter}',
            valueColor: null,
          ),
          (
            label: 'Combined total',
            value: '${result.combinedTotal} (preserved)',
            valueColor: null,
          ),
          (label: 'Transferred by', value: staffName, valueColor: null),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isReviewStep) {
      return _buildReviewScaffold();
    }

    final errorMsg = _showValidationError ? _validationMessage : null;
    final hasLocationError =
        errorMsg != null && _sourceLocation == _destinationLocation;
    final qty = _parsedQty ?? 0;

    return StockPanelScaffold(
      title: 'Transfer stock',
      subtitle:
          'Move stock between locations. Source and destination must be different. Totals are preserved.',
      onClose: widget.onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (errorMsg != null) ...[
            const StockNoticeBanner(
              variant: StockBannerVariant.error,
              title: 'Transfer failed',
              message:
                  'Source and destination must be different, and quantity cannot exceed available batch stock.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          StockKeyValueCard(
            rows: [
              (label: 'Medicine', value: _medicine.fullTitle, valueColor: null),
              (label: 'Batch', value: _batch.batchCode, valueColor: null),
              if (errorMsg != null)
                (
                  label: 'Available at source',
                  value: '${_batch.availableQty} tablets',
                  valueColor: null,
                ),
            ],
          ),
          const SizedBox(height: 16),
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
            decoration: stockInputDecoration(
              hasError: errorMsg != null && !hasLocationError,
            ),
          ),
          if (errorMsg != null && !hasLocationError) ...[
            const SizedBox(height: 6),
            Text(
              errorMsg,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.safetyCriticalText,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Source location',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _sourceLocation,
            isExpanded: true,
            decoration: stockInputDecoration(),
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
            items: StockController.availableLocations
                .map(
                  (loc) => DropdownMenuItem<String>(
                    value: loc,
                    child: Text(loc, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (next) {
              if (next != null) setState(() => _sourceLocation = next);
            },
          ),
          const SizedBox(height: 14),
          Text(
            'Destination location',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _destinationLocation,
            isExpanded: true,
            decoration: stockInputDecoration(hasError: hasLocationError),
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
            items: StockController.availableLocations
                .map(
                  (loc) => DropdownMenuItem<String>(
                    value: loc,
                    child: Text(loc, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (next) {
              if (next != null) setState(() => _destinationLocation = next);
            },
          ),
          if (hasLocationError) ...[
            const SizedBox(height: 6),
            Text(
              errorMsg,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.safetyCriticalText,
              ),
            ),
          ],
          if (errorMsg == null && qty > 0) ...[
            const SizedBox(height: 16),
            StockNoticeBanner(
              variant: StockBannerVariant.info,
              message:
                  'After confirm, $_sourceLocation decreases by $qty and $_destinationLocation increases by $qty. Available total stays ${_medicine.availableQty + _destinationBefore}.',
            ),
          ],
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: AppButton.secondary(
              label: errorMsg != null ? 'Close' : 'Cancel',
              height: Dimensions.buttonMinHeight,
              expand: true,
              onPressed: widget.onClose,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton.primary(
              label: 'Review Transfer',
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
    final qty = _parsedQty ?? 0;
    final srcAfter = _batch.availableQty - qty;
    final dstBefore = _destinationBefore;
    final dstAfter = dstBefore + qty;
    final combinedTotal = _medicine.availableQty + dstBefore;

    return StockPanelScaffold(
      title: 'Review transfer',
      subtitle: 'Confirm to move stock. Quantities change only after confirm.',
      onClose: widget.onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StockKeyValueCard(
            rows: [
              (label: 'Medicine', value: _medicine.fullTitle, valueColor: null),
              (label: 'Batch', value: _batch.batchCode, valueColor: null),
              (label: 'Quantity', value: '$qty tablets', valueColor: null),
              (
                label: 'Source',
                value: '$_sourceLocation · ${_batch.availableQty} → $srcAfter',
                valueColor: null,
              ),
              (
                label: 'Destination',
                value: '$_destinationLocation · $dstBefore → $dstAfter',
                valueColor: null,
              ),
              (
                label: 'Combined total',
                value: '$combinedTotal (unchanged)',
                valueColor: null,
              ),
            ],
          ),
          const SizedBox(height: Dimensions.spaceMd),
          const StockNoticeBanner(
            variant: StockBannerVariant.info,
            message: 'The transfer is recorded in movement history after confirm.',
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
              onPressed: _confirmTransfer,
            ),
          ),
        ],
      ),
    );
  }
}
