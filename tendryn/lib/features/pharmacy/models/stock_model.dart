import 'package:flutter/material.dart';
import 'package:tendryn/core/theme/app_colors.dart';

enum MedicineStockStatus {
  expiringSoon,
  lowStock,
  outOfStock,
  inStock;

  String get label => switch (this) {
        MedicineStockStatus.expiringSoon => 'Expiring Soon',
        MedicineStockStatus.lowStock => 'Low Stock',
        MedicineStockStatus.outOfStock => 'Out of Stock',
        MedicineStockStatus.inStock => 'In Stock',
      };

  (Color bg, Color fg) get badgeColors => switch (this) {
        MedicineStockStatus.expiringSoon => (
            AppColors.feedbackWarningTint,
            AppColors.feedbackWarning,
          ),
        MedicineStockStatus.lowStock => (
            AppColors.feedbackWarningTint,
            AppColors.feedbackWarning,
          ),
        MedicineStockStatus.outOfStock => (
            AppColors.statusCancelledTint,
            AppColors.safetyCriticalText,
          ),
        MedicineStockStatus.inStock => (
            AppColors.feedbackSuccessTint,
            AppColors.feedbackSuccess,
          ),
      };
}

enum BatchStatus {
  expiringSoon,
  inStock,
  expired;

  String get label => switch (this) {
        BatchStatus.expiringSoon => 'Expiring Soon',
        BatchStatus.inStock => 'In Stock',
        BatchStatus.expired => 'Expired',
      };

  String get detailStatusLabel => switch (this) {
        BatchStatus.expiringSoon => 'Expiring Soon',
        BatchStatus.inStock => 'In Stock',
        BatchStatus.expired => 'Expired — not usable',
      };

  (Color bg, Color fg) get pillColors => switch (this) {
        BatchStatus.expiringSoon => (
            AppColors.feedbackWarningTint,
            AppColors.feedbackWarning,
          ),
        BatchStatus.inStock => (
            AppColors.feedbackSuccessTint,
            AppColors.feedbackSuccess,
          ),
        BatchStatus.expired => (
            AppColors.statusCancelledTint,
            AppColors.safetyCriticalText,
          ),
      };
}

class StockBatchModel {
  const StockBatchModel({
    required this.batchCode,
    required this.availableQty,
    required this.expiryDate,
    required this.location,
    required this.status,
  });

  final String batchCode;
  final int availableQty;
  final String expiryDate;
  final String location;
  final BatchStatus status;

  bool get isExpired => status == BatchStatus.expired;

  StockBatchModel copyWith({
    int? availableQty,
    String? location,
    BatchStatus? status,
  }) {
    return StockBatchModel(
      batchCode: batchCode,
      availableQty: availableQty ?? this.availableQty,
      expiryDate: expiryDate,
      location: location ?? this.location,
      status: status ?? this.status,
    );
  }
}

class StockMedicineModel {
  const StockMedicineModel({
    required this.id,
    required this.name,
    required this.strength,
    required this.form,
    required this.location,
    required this.availableQty,
    required this.reorderLevel,
    required this.nearestExpiry,
    required this.status,
    required this.batches,
  });

  final String id;
  final String name;
  final String strength;
  final String form;
  final String location;
  final int availableQty;
  final int reorderLevel;
  final String nearestExpiry;
  final MedicineStockStatus status;
  final List<StockBatchModel> batches;

  String get fullTitle =>
      strength.contains('(demo)') ? '$name $strength' : '$name $strength ${form.toLowerCase()}';

  int get activeBatchesCount => batches.where((b) => !b.isExpired).length;

  StockMedicineModel copyWith({
    int? availableQty,
    String? nearestExpiry,
    MedicineStockStatus? status,
    List<StockBatchModel>? batches,
  }) {
    return StockMedicineModel(
      id: id,
      name: name,
      strength: strength,
      form: form,
      location: location,
      availableQty: availableQty ?? this.availableQty,
      reorderLevel: reorderLevel,
      nearestExpiry: nearestExpiry ?? this.nearestExpiry,
      status: status ?? this.status,
      batches: batches ?? this.batches,
    );
  }
}

class StockMovementModel {
  const StockMovementModel({
    required this.id,
    required this.medicineId,
    required this.medicineLabel,
    required this.fullMedicineLabel,
    required this.batchCode,
    required this.type,
    required this.qtyChange,
    required this.location,
    required this.staff,
    required this.timestamp,
  });

  final String id;
  final String medicineId;
  final String medicineLabel;
  final String fullMedicineLabel;
  final String batchCode;
  final String type;
  final String qtyChange;
  final String location;
  final String staff;
  final String timestamp;
}

enum AdjustmentDirection {
  decrease,
  increase;

  String get label => switch (this) {
        AdjustmentDirection.decrease => 'Decrease',
        AdjustmentDirection.increase => 'Increase',
      };
}

enum AdjustmentReason {
  damaged,
  expired,
  countCorrection;

  String get label => switch (this) {
        AdjustmentReason.damaged => 'Damaged',
        AdjustmentReason.expired => 'Expired',
        AdjustmentReason.countCorrection => 'Count Correction',
      };
}

class StocktakeRowModel {
  const StocktakeRowModel({
    required this.medicineId,
    required this.medicineLabel,
    required this.batchCode,
    required this.location,
    required this.expectedQty,
    this.countedQty,
  });

  final String medicineId;
  final String medicineLabel;
  final String batchCode;
  final String location;
  final int expectedQty;
  final int? countedQty;

  int? get variance => countedQty == null ? null : countedQty! - expectedQty;

  StocktakeRowModel copyWith({int? countedQty}) {
    return StocktakeRowModel(
      medicineId: medicineId,
      medicineLabel: medicineLabel,
      batchCode: batchCode,
      location: location,
      expectedQty: expectedQty,
      countedQty: countedQty,
    );
  }
}

class SupplierModel {
  const SupplierModel({
    required this.id,
    required this.name,
    required this.email,
    required this.statusLabel,
  });

  final String id;
  final String name;
  final String email;
  final String statusLabel;
}

class PurchaseOrderModel {
  const PurchaseOrderModel({
    required this.id,
    required this.code,
    required this.medicineId,
    required this.summary,
    required this.supplierName,
    required this.status,
  });

  final String id;
  final String code;
  final String medicineId;
  final String summary;
  final String supplierName;
  final String status;

  String get rightLabel => '$summary · $status';
}
