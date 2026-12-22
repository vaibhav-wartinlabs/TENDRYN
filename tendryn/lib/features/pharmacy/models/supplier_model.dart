import 'package:flutter/material.dart';
import 'package:tendryn/core/theme/app_colors.dart';

enum SupplierStatus {
  active,
  inactive;

  String get label => switch (this) {
        SupplierStatus.active => 'Active',
        SupplierStatus.inactive => 'Inactive',
      };

  (Color bg, Color fg) get badgeColors => switch (this) {
        SupplierStatus.active => (AppColors.brandTint, AppColors.brandPrimary),
        SupplierStatus.inactive => (
            AppColors.statusNoShowTint,
            AppColors.textSecondary,
          ),
      };
}

class PharmacySupplierModel {
  const PharmacySupplierModel({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.phone,
    required this.email,
    required this.address,
    this.status = SupplierStatus.active,
  });

  final String id;
  final String name;
  final String contactPerson;
  final String phone;
  final String email;
  final String address;
  final SupplierStatus status;

  PharmacySupplierModel copyWith({
    String? name,
    String? contactPerson,
    String? phone,
    String? email,
    String? address,
    SupplierStatus? status,
  }) {
    return PharmacySupplierModel(
      id: id,
      name: name ?? this.name,
      contactPerson: contactPerson ?? this.contactPerson,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      status: status ?? this.status,
    );
  }
}

enum PurchaseOrderStatus {
  draft,
  submitted,
  partiallyReceived,
  received,
  cancelled;

  String get label => switch (this) {
        PurchaseOrderStatus.draft => 'Draft',
        PurchaseOrderStatus.submitted => 'Submitted',
        PurchaseOrderStatus.partiallyReceived => 'Partially Received',
        PurchaseOrderStatus.received => 'Received',
        PurchaseOrderStatus.cancelled => 'Cancelled',
      };

  (Color bg, Color fg) get badgeColors => switch (this) {
        PurchaseOrderStatus.draft => (
            AppColors.statusNoShowTint,
            AppColors.textSecondary,
          ),
        PurchaseOrderStatus.submitted => (
            AppColors.feedbackInfoTint,
            AppColors.feedbackInfo,
          ),
        PurchaseOrderStatus.partiallyReceived => (
            AppColors.feedbackWarningTint,
            AppColors.feedbackWarning,
          ),
        PurchaseOrderStatus.received => (
            AppColors.feedbackSuccessTint,
            AppColors.feedbackSuccess,
          ),
        PurchaseOrderStatus.cancelled => (
            AppColors.statusCancelledTint,
            AppColors.safetyCriticalText,
          ),
      };
}

class PurchaseOrderItemModel {
  const PurchaseOrderItemModel({
    required this.medicineId,
    required this.medicineName,
    required this.strength,
    required this.orderedQty,
    this.receivedQty = 0,
  });

  final String medicineId;
  final String medicineName;
  final String strength;
  final int orderedQty;
  final int receivedQty;

  int get outstandingQty =>
      (orderedQty - receivedQty) < 0 ? 0 : (orderedQty - receivedQty);

  String get displayLabel => '$medicineName $strength';

  PurchaseOrderItemModel copyWith({int? orderedQty, int? receivedQty}) {
    return PurchaseOrderItemModel(
      medicineId: medicineId,
      medicineName: medicineName,
      strength: strength,
      orderedQty: orderedQty ?? this.orderedQty,
      receivedQty: receivedQty ?? this.receivedQty,
    );
  }
}

class PurchaseOrderReceiptModel {
  const PurchaseOrderReceiptModel({
    required this.receiptRef,
    required this.date,
    required this.batchCode,
    required this.expiryDate,
    required this.quantity,
    required this.location,
    required this.receivedBy,
  });

  final String receiptRef;
  final String date;
  final String batchCode;
  final String expiryDate;
  final int quantity;
  final String location;
  final String receivedBy;
}

class PharmacyPurchaseOrderModel {
  const PharmacyPurchaseOrderModel({
    required this.id,
    required this.poNumber,
    required this.supplierId,
    required this.supplierName,
    required this.orderDate,
    required this.daysAgo,
    required this.createdBy,
    required this.status,
    required this.items,
    this.receipts = const [],
    this.isSyncPending = false,
  });

  final String id;
  final String poNumber;
  final String supplierId;
  final String supplierName;
  final String orderDate;
  final int daysAgo;
  final String createdBy;
  final PurchaseOrderStatus status;
  final List<PurchaseOrderItemModel> items;
  final List<PurchaseOrderReceiptModel> receipts;
  final bool isSyncPending;

  int get totalItems => items.length;

  int get totalOrdered => items.fold<int>(0, (sum, i) => sum + i.orderedQty);

  int get totalReceived => items.fold<int>(0, (sum, i) => sum + i.receivedQty);

  int get totalOutstanding =>
      items.fold<int>(0, (sum, i) => sum + i.outstandingQty);

  PharmacyPurchaseOrderModel copyWith({
    PurchaseOrderStatus? status,
    List<PurchaseOrderItemModel>? items,
    List<PurchaseOrderReceiptModel>? receipts,
    bool? isSyncPending,
  }) {
    return PharmacyPurchaseOrderModel(
      id: id,
      poNumber: poNumber,
      supplierId: supplierId,
      supplierName: supplierName,
      orderDate: orderDate,
      daysAgo: daysAgo,
      createdBy: createdBy,
      status: status ?? this.status,
      items: items ?? this.items,
      receipts: receipts ?? this.receipts,
      isSyncPending: isSyncPending ?? this.isSyncPending,
    );
  }
}
