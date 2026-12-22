import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/role/role_controller.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/services/connectivity_service.dart';

/// State controller for Pharmacist Suppliers, Purchase Orders, and PO Receiving.
class SuppliersController extends GetxController {
  static SuppliersController get to => Get.isRegistered<SuppliersController>()
      ? Get.find<SuppliersController>()
      : Get.put(SuppliersController());

  final selectedTab = 0.obs; // 0 = Suppliers, 1 = Purchase Orders
  final supplierSearchController = TextEditingController();
  final supplierSearchQuery = ''.obs;
  final poSearchController = TextEditingController();
  final poSearchQuery = ''.obs;
  final poStatusFilter = Rxn<PurchaseOrderStatus>();
  final poDateFilter = 'Any'.obs; // 'Any', 'Last 7 days', 'Last 30 days'

  final isLoading = false.obs;
  final isViewOnly = false.obs;
  final hubBannerTitle = RxnString();
  final hubBannerMessage = RxnString();

  final suppliers = <PharmacySupplierModel>[
    const PharmacySupplierModel(
      id: 'sup-1',
      name: 'MedSupply Distribution',
      contactPerson: 'Contact Person A (demo)',
      phone: '+27 00 000 0001 (demo)',
      email: 'orders@medsupply.example',
      address: 'Business address (demo)',
      status: SupplierStatus.active,
    ),
    const PharmacySupplierModel(
      id: 'sup-2',
      name: 'CareMed Wholesale',
      contactPerson: 'Contact Person B (demo)',
      phone: '+27 00 000 0002 (demo)',
      email: 'orders@caremed.example',
      address: 'Business address (demo)',
      status: SupplierStatus.active,
    ),
  ].obs;

  final purchaseOrders = <PharmacyPurchaseOrderModel>[
    const PharmacyPurchaseOrderModel(
      id: 'po-24',
      poNumber: 'PO-0024',
      supplierId: 'sup-1',
      supplierName: 'MedSupply Distribution',
      orderDate: '08 Dec 2026',
      daysAgo: 4,
      createdBy: 'Sipho Mokoena',
      status: PurchaseOrderStatus.submitted,
      items: [
        PurchaseOrderItemModel(
          medicineId: 'med-4',
          medicineName: 'Medicine B',
          strength: '250 mg',
          orderedQty: 50,
          receivedQty: 0,
        ),
      ],
    ),
    const PharmacyPurchaseOrderModel(
      id: 'po-23',
      poNumber: 'PO-0023',
      supplierId: 'sup-1',
      supplierName: 'MedSupply Distribution',
      orderDate: '04 Dec 2026',
      daysAgo: 8,
      createdBy: 'Sipho Mokoena',
      status: PurchaseOrderStatus.draft,
      items: [
        PurchaseOrderItemModel(
          medicineId: 'med-1',
          medicineName: 'Medicine A',
          strength: '500 mg',
          orderedQty: 20,
          receivedQty: 0,
        ),
      ],
    ),
    const PharmacyPurchaseOrderModel(
      id: 'po-21',
      poNumber: 'PO-0021',
      supplierId: 'sup-1',
      supplierName: 'MedSupply Distribution',
      orderDate: '24 Nov 2026',
      daysAgo: 18,
      createdBy: 'Sipho Mokoena',
      status: PurchaseOrderStatus.received,
      items: [
        PurchaseOrderItemModel(
          medicineId: 'med-1',
          medicineName: 'Medicine A',
          strength: '500 mg',
          orderedQty: 30,
          receivedQty: 30,
        ),
        PurchaseOrderItemModel(
          medicineId: 'med-4',
          medicineName: 'Medicine B',
          strength: '250 mg',
          orderedQty: 20,
          receivedQty: 20,
        ),
      ],
    ),
    const PharmacyPurchaseOrderModel(
      id: 'po-20',
      poNumber: 'PO-0020',
      supplierId: 'sup-1',
      supplierName: 'MedSupply Distribution',
      orderDate: '18 Nov 2026',
      daysAgo: 24,
      createdBy: 'Sipho Mokoena',
      status: PurchaseOrderStatus.cancelled,
      items: [
        PurchaseOrderItemModel(
          medicineId: 'med-1',
          medicineName: 'Medicine A',
          strength: '500 mg',
          orderedQty: 40,
          receivedQty: 0,
        ),
      ],
    ),
  ].obs;

  int _nextPoSequence = 25;

  @override
  void onInit() {
    super.onInit();
    supplierSearchController.addListener(() {
      supplierSearchQuery.value = supplierSearchController.text;
    });
    poSearchController.addListener(() {
      poSearchQuery.value = poSearchController.text;
    });
  }

  @override
  void onClose() {
    supplierSearchController.dispose();
    poSearchController.dispose();
    super.onClose();
  }

  bool get isOffline =>
      Get.isRegistered<ConnectivityService>() &&
      !Get.find<ConnectivityService>().isOnline.value;

  String get currentStaffName => Get.isRegistered<RoleController>()
      ? RoleController.to.currentRole.value.demoUserName
      : 'Sipho Mokoena';

  void setHubSuccessBanner(String title, String message) {
    hubBannerTitle.value = title;
    hubBannerMessage.value = message;
  }

  void clearHubBanner() {
    hubBannerTitle.value = null;
    hubBannerMessage.value = null;
  }

  void clearSupplierSearch() {
    supplierSearchController.clear();
  }

  List<PharmacySupplierModel> get filteredSuppliers {
    final query = supplierSearchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return suppliers.toList();
    return suppliers.where((s) {
      return s.name.toLowerCase().contains(query) ||
          s.contactPerson.toLowerCase().contains(query) ||
          s.email.toLowerCase().contains(query) ||
          s.phone.toLowerCase().contains(query);
    }).toList();
  }

  List<PharmacyPurchaseOrderModel> get filteredPurchaseOrders {
    final query = poSearchQuery.value.trim().toLowerCase();
    final status = poStatusFilter.value;
    final dateFilter = poDateFilter.value;
    return purchaseOrders.where((po) {
      if (status != null && po.status != status) return false;
      if (dateFilter == 'Last 7 days' && po.daysAgo > 7) return false;
      if (dateFilter == 'Last 30 days' && po.daysAgo > 30) return false;
      if (query.isEmpty) return true;
      return po.poNumber.toLowerCase().contains(query) ||
          po.supplierName.toLowerCase().contains(query);
    }).toList();
  }

  PharmacySupplierModel resolveSupplier(PharmacySupplierModel fallback) {
    return suppliers.firstWhereOrNull((s) => s.id == fallback.id) ?? fallback;
  }

  PharmacySupplierModel? findSupplierById(String id) {
    return suppliers.firstWhereOrNull((s) => s.id == id);
  }

  PharmacySupplierModel? findSupplierByName(String name) {
    final target = name.trim().toLowerCase();
    if (target.isEmpty) return null;
    return suppliers.firstWhereOrNull((s) => s.name.trim().toLowerCase() == target);
  }

  List<PharmacyPurchaseOrderModel> ordersForSupplier(String supplierId) {
    return purchaseOrders.where((po) => po.supplierId == supplierId).toList();
  }

  PharmacyPurchaseOrderModel resolveOrder(PharmacyPurchaseOrderModel fallback) {
    return purchaseOrders.firstWhereOrNull((po) => po.id == fallback.id) ??
        fallback;
  }

  PharmacySupplierModel addSupplier({
    required String name,
    required String contactPerson,
    required String phone,
    required String email,
    required String address,
  }) {
    final created = PharmacySupplierModel(
      id: 'sup-${suppliers.length + 1}',
      name: name.trim(),
      contactPerson: contactPerson.trim(),
      phone: phone.trim(),
      email: email.trim(),
      address: address.trim(),
      status: SupplierStatus.active,
    );
    suppliers.add(created);
    setHubSuccessBanner(
      'Supplier added successfully.',
      '${created.name} is now available for purchase orders.',
    );
    return created;
  }

  PharmacySupplierModel updateSupplier({
    required PharmacySupplierModel existing,
    required String contactPerson,
    required String phone,
    required String email,
    required String address,
  }) {
    final updated = existing.copyWith(
      contactPerson: contactPerson.trim(),
      phone: phone.trim(),
      email: email.trim(),
      address: address.trim(),
    );
    final idx = suppliers.indexWhere((s) => s.id == existing.id);
    if (idx != -1) suppliers[idx] = updated;
    return updated;
  }

  PharmacyPurchaseOrderModel createPurchaseOrder({
    required PharmacySupplierModel supplier,
    required List<PurchaseOrderItemModel> items,
  }) {
    final number = 'PO-${_nextPoSequence.toString().padLeft(4, '0')}';
    _nextPoSequence++;
    final created = PharmacyPurchaseOrderModel(
      id: 'po-${number.toLowerCase()}',
      poNumber: number,
      supplierId: supplier.id,
      supplierName: supplier.name,
      orderDate: '08 Dec 2026',
      daysAgo: 0,
      createdBy: currentStaffName,
      status: PurchaseOrderStatus.submitted,
      items: items,
      isSyncPending: isOffline,
    );
    purchaseOrders.insert(0, created);
    return created;
  }

  PharmacyPurchaseOrderModel cancelPurchaseOrder(
    PharmacyPurchaseOrderModel order,
  ) {
    final updated = order.copyWith(status: PurchaseOrderStatus.cancelled);
    final idx = purchaseOrders.indexWhere((po) => po.id == order.id);
    if (idx != -1) purchaseOrders[idx] = updated;
    return updated;
  }

  /// Generates the next receipt reference (`RCV-0024-01`, `RCV-0024-02`, ...).
  String nextReceiptRefFor(PharmacyPurchaseOrderModel order) {
    final numeric = order.poNumber.replaceFirst('PO-', '');
    final seq = (order.receipts.length + 1).toString().padLeft(2, '0');
    return 'RCV-$numeric-$seq';
  }

  /// Records a receipt against [order], updates PO item received quantities,
  /// status (`Partially Received` vs `Received`), and adds the incoming batch
  /// live to [StockController]. Returns `null` if [receiptRef] already exists.
  ({
    PharmacyPurchaseOrderModel order,
    PurchaseOrderReceiptModel receipt,
    int updatedStockQty,
  })? receiveAgainstPurchaseOrder({
    required PharmacyPurchaseOrderModel order,
    required String receiptRef,
    required int quantity,
    required String batchCode,
    required String expiryDate,
    required String location,
    String dateLabel = '08 Dec 2026 · 12:05',
  }) {
    final currentOrder = resolveOrder(order);
    if (currentOrder.receipts.any((r) => r.receiptRef == receiptRef)) {
      return null;
    }

    final firstItem = currentOrder.items.first;
    final receipt = PurchaseOrderReceiptModel(
      receiptRef: receiptRef,
      date: dateLabel.split(' · ').first,
      batchCode: batchCode.trim(),
      expiryDate: expiryDate.trim(),
      quantity: quantity,
      location: location.trim(),
      receivedBy: currentStaffName,
    );

    final updatedItems = [
      for (var i = 0; i < currentOrder.items.length; i++)
        i == 0
            ? currentOrder.items[i].copyWith(
                receivedQty: currentOrder.items[i].receivedQty + quantity,
              )
            : currentOrder.items[i],
    ];
    final allReceived = updatedItems.every((item) => item.outstandingQty == 0);
    final updatedOrder = currentOrder.copyWith(
      items: updatedItems,
      receipts: [...currentOrder.receipts, receipt],
      status: allReceived
          ? PurchaseOrderStatus.received
          : PurchaseOrderStatus.partiallyReceived,
    );
    final idx = purchaseOrders.indexWhere((po) => po.id == currentOrder.id);
    if (idx != -1) purchaseOrders[idx] = updatedOrder;

    final stock = StockController.to;
    final stockMed = stock.medicines.firstWhereOrNull(
          (m) => m.id == firstItem.medicineId,
        ) ??
        stock.medicines.first;
    final updatedStockQty = stock.receiveStock(
      targetMedicine: stockMed,
      quantity: quantity,
      batchNumber: batchCode.trim(),
      expiryDate: expiryDate.trim(),
      location: location.trim(),
    );

    return (
      order: updatedOrder,
      receipt: receipt,
      updatedStockQty: updatedStockQty,
    );
  }
}
