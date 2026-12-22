import 'package:flutter/material.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/features/pharmacy/controllers/suppliers_controller.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/features/pharmacy/widgets/stock_shared_widgets.dart';
import 'package:tendryn/widgets/common/app_button.dart';

/// Opens Add Supplier (`s3,s7,s8,s9`) or Edit Supplier (`s4,s10`):
/// Desktop right drawer, Tablet full-page without bottom nav, Mobile bottom sheet.
Future<void> showSupplierFormPanel(
  BuildContext context, {
  PharmacySupplierModel? existingSupplier,
  bool simulateSaveError = false,
  ValueChanged<PharmacySupplierModel>? onSaved,
  ValueChanged<PharmacySupplierModel>? onViewExisting,
}) {
  return showStockResponsivePanel<void>(
    context,
    routeName: existingSupplier == null
        ? '/pharmacy/suppliers/add'
        : '/pharmacy/suppliers/edit',
    builder: (ctx, close) => _SupplierFormPanel(
      existingSupplier: existingSupplier,
      simulateSaveError: simulateSaveError,
      onSaved: onSaved,
      onViewExisting: onViewExisting,
      onClose: close,
    ),
  );
}

class _SupplierFormPanel extends StatefulWidget {
  const _SupplierFormPanel({
    this.existingSupplier,
    this.simulateSaveError = false,
    this.onSaved,
    this.onViewExisting,
    required this.onClose,
  });

  final PharmacySupplierModel? existingSupplier;
  final bool simulateSaveError;
  final ValueChanged<PharmacySupplierModel>? onSaved;
  final ValueChanged<PharmacySupplierModel>? onViewExisting;
  final VoidCallback onClose;

  @override
  State<_SupplierFormPanel> createState() => _SupplierFormPanelState();
}

class _SupplierFormPanelState extends State<_SupplierFormPanel> {
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;

  String? _nameError;
  String? _phoneError;
  String? _emailError;
  PharmacySupplierModel? _duplicateMatch;
  bool _showSaveError = false;

  bool get _isEdit => widget.existingSupplier != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSupplier;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _contactController =
        TextEditingController(text: existing?.contactPerson ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _addressController = TextEditingController(text: existing?.address ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  int get _errorCount =>
      [_nameError, _phoneError, _emailError].where((e) => e != null).length;

  void _validateAndSave() {
    final controller = SuppliersController.to;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();

    String? nameErr;
    String? phoneErr;
    String? emailErr;
    PharmacySupplierModel? dup;

    if (!_isEdit) {
      if (name.isEmpty) {
        nameErr = 'Enter the supplier name.';
      } else {
        dup = controller.findSupplierByName(name);
        if (dup != null) {
          nameErr = 'A supplier with this name already exists.';
        }
      }
    }

    if (phone.isNotEmpty) {
      final digits = phone.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 9) {
        phoneErr = 'Enter a valid phone number, for example +27 00 000 0000.';
      }
    }

    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      emailErr = 'Enter a valid email address.';
    }

    if (nameErr != null || phoneErr != null || emailErr != null) {
      setState(() {
        _nameError = nameErr;
        _phoneError = phoneErr;
        _emailError = emailErr;
        _duplicateMatch = dup;
        _showSaveError = false;
      });
      return;
    }

    if (widget.simulateSaveError) {
      setState(() {
        _nameError = null;
        _phoneError = null;
        _emailError = null;
        _duplicateMatch = null;
        _showSaveError = true;
      });
      return;
    }

    final saved = _isEdit
        ? controller.updateSupplier(
            existing: widget.existingSupplier!,
            contactPerson: _contactController.text,
            phone: _phoneController.text,
            email: _emailController.text,
            address: _addressController.text,
          )
        : controller.addSupplier(
            name: name,
            contactPerson: _contactController.text,
            phone: _phoneController.text,
            email: _emailController.text,
            address: _addressController.text,
          );
    widget.onClose();
    widget.onSaved?.call(saved);
  }

  @override
  Widget build(BuildContext context) {
    final errCount = _errorCount;
    final hasDuplicate = _duplicateMatch != null;

    return StockPanelScaffold(
      title: _isEdit ? 'Edit Supplier' : 'Add Supplier',
      subtitle: _isEdit
          ? 'Update contact details for ${widget.existingSupplier!.name}.'
          : 'Enter supplier information for pharmacy purchasing.',
      onClose: widget.onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_showSaveError) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.error,
              title: _isEdit ? 'Changes not saved' : 'Supplier not saved',
              message: _isEdit
                  ? 'The supplier could not be updated. Your changes are kept — try again.'
                  : 'Something went wrong while saving. Your entries are kept — try again.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ] else if (errCount > 0 && !hasDuplicate) ...[
            StockNoticeBanner(
              variant: StockBannerVariant.error,
              message:
                  'Fix $errCount ${errCount == 1 ? 'field' : 'fields'} to save this supplier.',
            ),
            const SizedBox(height: Dimensions.spaceMd),
          ],
          _LabeledInput(
            label: 'Supplier Name *',
            controller: _nameController,
            hint: 'Enter supplier name',
            readOnly: _isEdit,
            errorText: _nameError,
            helperText: _isEdit
                ? 'Supplier identity is kept. Contact your Unit Admin to rename a supplier.'
                : null,
          ),
          if (hasDuplicate) ...[
            const SizedBox(height: 10),
            StockNoticeBanner(
              variant: StockBannerVariant.warning,
              message:
                  '${_duplicateMatch!.name} is already in the supplier list. Open the existing record instead of adding a duplicate.',
            ),
          ],
          const SizedBox(height: 14),
          _LabeledInput(
            label: 'Contact Person',
            controller: _contactController,
            hint: 'Enter contact person',
          ),
          const SizedBox(height: 14),
          _LabeledInput(
            label: 'Phone Number',
            controller: _phoneController,
            hint: '+27 00 000 0000',
            errorText: _phoneError,
          ),
          const SizedBox(height: 14),
          _LabeledInput(
            label: 'Email Address',
            controller: _emailController,
            hint: 'orders@supplier.example',
            errorText: _emailError,
          ),
          const SizedBox(height: 14),
          _LabeledInput(
            label: 'Business Address',
            controller: _addressController,
            hint: 'Enter business address',
          ),
          const SizedBox(height: 14),
          if (_isEdit)
            const StockNoticeBanner(
              variant: StockBannerVariant.info,
              message:
                  'Changes apply to new purchase orders. Existing purchase orders are not changed.',
            )
          else
            Text(
              '* Required',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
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
            child: hasDuplicate
                ? AppButton.primary(
                    label: 'View Existing Supplier',
                    height: Dimensions.buttonMinHeight,
                    expand: true,
                    onPressed: () {
                      final dup = _duplicateMatch!;
                      widget.onClose();
                      widget.onViewExisting?.call(dup);
                    },
                  )
                : AppButton.primary(
                    label: _showSaveError
                        ? 'Try Again'
                        : _isEdit
                            ? 'Save Changes'
                            : 'Save Supplier',
                    height: Dimensions.buttonMinHeight,
                    expand: true,
                    onPressed: _validateAndSave,
                  ),
          ),
        ],
      ),
    );
  }
}

class _LabeledInput extends StatelessWidget {
  const _LabeledInput({
    required this.label,
    required this.controller,
    required this.hint,
    this.readOnly = false,
    this.errorText,
    this.helperText,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool readOnly;
  final String? errorText;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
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
          readOnly: readOnly,
          enabled: !readOnly,
          style: AppTextStyles.label.copyWith(
            color: readOnly ? AppColors.textSecondary : AppColors.textPrimary,
          ),
          decoration: stockInputDecoration(hasError: errorText != null).copyWith(
            hintText: hint,
            fillColor: readOnly ? AppColors.surfaceMuted : Colors.white,
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.safetyCriticalText,
            ),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: 5),
          Text(
            helperText!,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
