import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/role/role_controller.dart';
import 'package:tendryn/features/pharmacy/models/stock_model.dart';
import 'package:tendryn/services/connectivity_service.dart';

/// State controller for Pharmacist Stock overview, batch details,
/// stock movements, and receiving stock.
class StockController extends GetxController {
  static StockController get to => Get.isRegistered<StockController>()
      ? Get.find<StockController>()
      : Get.put(StockController());

  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final selectedStatusFilter = Rxn<MedicineStockStatus>();
  final hasSyncConflict = false.obs;

  final medicines = <StockMedicineModel>[
    const StockMedicineModel(
      id: 'med-1',
      name: 'Paracetamol',
      strength: '500 mg',
      form: 'Tablet',
      location: 'Main pharmacy store',
      availableQty: 180,
      reorderLevel: 100,
      nearestExpiry: '15 Jan 2027',
      status: MedicineStockStatus.expiringSoon,
      batches: [
        StockBatchModel(
          batchCode: 'BATCH-2025-A12',
          availableQty: 80,
          expiryDate: '15 Jan 2027',
          location: 'Main pharmacy store',
          status: BatchStatus.expiringSoon,
        ),
        StockBatchModel(
          batchCode: 'BATCH-2025-B04',
          availableQty: 100,
          expiryDate: '02 Jun 2027',
          location: 'Main pharmacy store',
          status: BatchStatus.inStock,
        ),
        StockBatchModel(
          batchCode: 'BATCH-2024-Z09',
          availableQty: 40,
          expiryDate: '10 Sep 2025',
          location: 'Main pharmacy store',
          status: BatchStatus.expired,
        ),
      ],
    ),
    const StockMedicineModel(
      id: 'med-2',
      name: 'Paracetamol',
      strength: '1 g (demo)',
      form: 'Tablet',
      location: 'Main pharmacy store',
      availableQty: 42,
      reorderLevel: 50,
      nearestExpiry: '08 Mar 2027',
      status: MedicineStockStatus.lowStock,
      batches: [
        StockBatchModel(
          batchCode: 'BATCH-2025-C18',
          availableQty: 42,
          expiryDate: '08 Mar 2027',
          location: 'Main pharmacy store',
          status: BatchStatus.inStock,
        ),
      ],
    ),
    const StockMedicineModel(
      id: 'med-3',
      name: 'Paracetamol',
      strength: '500 mg',
      form: 'Tablet',
      location: 'Emergency cupboard (demo)',
      availableQty: 0,
      reorderLevel: 20,
      nearestExpiry: '—',
      status: MedicineStockStatus.outOfStock,
      batches: [],
    ),
    const StockMedicineModel(
      id: 'med-4',
      name: 'Medicine B',
      strength: '250 mg',
      form: 'Tablet',
      location: 'Main pharmacy store',
      availableQty: 8,
      reorderLevel: 15,
      nearestExpiry: '30 Jun 2027',
      status: MedicineStockStatus.lowStock,
      batches: [
        StockBatchModel(
          batchCode: 'BATCH-B-2604 (demo)',
          availableQty: 8,
          expiryDate: '30 Jun 2027',
          location: 'Main pharmacy store',
          status: BatchStatus.inStock,
        ),
      ],
    ),
  ].obs;

  final movements = <StockMovementModel>[
    const StockMovementModel(
      id: 'mov-1',
      medicineId: 'med-1',
      medicineLabel: 'Paracetamol 500 mg',
      fullMedicineLabel: 'Paracetamol 500 mg tablet',
      batchCode: 'BATCH-2026-C01',
      type: 'Received',
      qtyChange: '+100',
      location: 'Main pharmacy store',
      staff: 'Sipho Mokoena',
      timestamp: '31 Oct 2026 · 12:05',
    ),
    const StockMovementModel(
      id: 'mov-2',
      medicineId: 'med-1',
      medicineLabel: 'Paracetamol 500 mg',
      fullMedicineLabel: 'Paracetamol 500 mg tablet',
      batchCode: 'BATCH-2025-A12',
      type: 'Dispensed',
      qtyChange: '−60',
      location: 'Main pharmacy store',
      staff: 'Sipho Mokoena',
      timestamp: '31 Oct 2026 · 09:40',
    ),
    const StockMovementModel(
      id: 'mov-3',
      medicineId: 'med-1',
      medicineLabel: 'Paracetamol 500 mg',
      fullMedicineLabel: 'Paracetamol 500 mg tablet',
      batchCode: 'BATCH-2025-B04',
      type: 'Received',
      qtyChange: '+100',
      location: 'Main pharmacy store',
      staff: 'Sipho Mokoena',
      timestamp: '28 Oct 2026 · 16:12',
    ),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  bool get isOffline =>
      Get.isRegistered<ConnectivityService>() &&
      !Get.find<ConnectivityService>().isOnline.value;

  bool get hasActiveFilter =>
      searchQuery.value.trim().isNotEmpty || selectedStatusFilter.value != null;

  void setStatusFilter(MedicineStockStatus? status) {
    selectedStatusFilter.value = status;
  }

  void clearFilters() {
    searchController.clear();
    selectedStatusFilter.value = null;
  }

  List<StockMedicineModel> get filteredMedicines {
    final query = searchQuery.value.trim().toLowerCase();
    final filter = selectedStatusFilter.value;
    return medicines.where((m) {
      if (filter != null && m.status != filter) return false;
      if (query.isEmpty) return true;
      return m.name.toLowerCase().contains(query) ||
          m.strength.toLowerCase().contains(query) ||
          m.location.toLowerCase().contains(query) ||
          m.status.label.toLowerCase().contains(query);
    }).toList();
  }

  final suppliers = const <SupplierModel>[
    SupplierModel(
      id: 'sup-1',
      name: 'Demo Med Supplies (demo)',
      email: 'orders@demo-med.example',
      statusLabel: 'Active',
    ),
    SupplierModel(
      id: 'sup-2',
      name: 'City Pharma Wholesale (demo)',
      email: 'desk@citypharma.example',
      statusLabel: 'Active',
    ),
  ];

  final purchaseOrders = const <PurchaseOrderModel>[
    PurchaseOrderModel(
      id: 'po-1',
      code: 'PO-0018 (demo)',
      medicineId: 'med-1',
      summary: 'Paracetamol 500 mg',
      supplierName: 'Demo Med Supplies (demo)',
      status: 'Draft/Submitted',
    ),
    PurchaseOrderModel(
      id: 'po-2',
      code: 'PO-0012 (demo)',
      medicineId: 'med-2',
      summary: 'Paracetamol 1 g',
      supplierName: 'Demo Med Supplies (demo)',
      status: 'Received',
    ),
  ];

  static const List<String> availableLocations = [
    'Main pharmacy store',
    'Emergency cupboard (demo)',
    'Dispensary counter (demo)',
  ];

  final stocktakeRows = <StocktakeRowModel>[].obs;

  String get currentStaffName => Get.isRegistered<RoleController>()
      ? RoleController.to.currentRole.value.demoUserName
      : 'Sipho Mokoena';

  String? get lowStockAlertMessage {
    final low = medicines.firstWhereOrNull(
      (m) => m.status == MedicineStockStatus.lowStock,
    );
    if (low == null) return null;
    return '${low.fullTitle} is at or below its reorder level of ${low.reorderLevel}. Review suppliers or a related purchase order if you need to replenish.';
  }

  StockMedicineModel resolveMedicine(StockMedicineModel fallback) {
    return medicines.firstWhereOrNull((m) => m.id == fallback.id) ?? fallback;
  }

  List<StockMovementModel> movementsForMedicine(String? medicineId) {
    if (medicineId == null) return movements.toList();
    final filtered =
        movements.where((m) => m.medicineId == medicineId).toList();
    return filtered.isEmpty ? movements.toList() : filtered;
  }

  MedicineStockStatus _computeStatus({
    required StockMedicineModel current,
    required int updatedQty,
  }) {
    if (updatedQty <= 0) return MedicineStockStatus.outOfStock;
    if (current.status == MedicineStockStatus.expiringSoon &&
        updatedQty > current.reorderLevel) {
      return MedicineStockStatus.expiringSoon;
    }
    if (updatedQty <= current.reorderLevel) return MedicineStockStatus.lowStock;
    return MedicineStockStatus.inStock;
  }

  void _recordMovement({
    required StockMedicineModel medicine,
    required String batchCode,
    required String type,
    required String qtyChange,
    required String location,
    String timestamp = '31 Oct 2026 · 12:15',
  }) {
    movements.insert(
      0,
      StockMovementModel(
        id: 'mov-${movements.length + 1}',
        medicineId: medicine.id,
        medicineLabel: '${medicine.name} ${medicine.strength}',
        fullMedicineLabel: medicine.fullTitle,
        batchCode: batchCode.trim(),
        type: type,
        qtyChange: qtyChange,
        location: location.trim(),
        staff: currentStaffName,
        timestamp: timestamp,
      ),
    );
  }

  /// Adds an incoming batch and records a read-only Received movement.
  /// Returns the updated available quantity for the medicine.
  int receiveStock({
    required StockMedicineModel targetMedicine,
    required int quantity,
    required String batchNumber,
    required String expiryDate,
    required String location,
  }) {
    var updatedQty = targetMedicine.availableQty + quantity;
    final idx = medicines.indexWhere((m) => m.id == targetMedicine.id);
    if (idx != -1) {
      final current = medicines[idx];
      final newBatch = StockBatchModel(
        batchCode: batchNumber.trim(),
        availableQty: quantity,
        expiryDate: expiryDate.trim(),
        location: location.trim(),
        status: BatchStatus.inStock,
      );
      updatedQty = current.availableQty + quantity;
      final nextStatus = _computeStatus(
        current: current,
        updatedQty: updatedQty,
      );
      final nextExpiry = current.nearestExpiry == '—'
          ? expiryDate.trim()
          : current.nearestExpiry;
      medicines[idx] = current.copyWith(
        availableQty: updatedQty,
        nearestExpiry: nextExpiry,
        status: nextStatus,
        batches: [newBatch, ...current.batches],
      );
    }

    _recordMovement(
      medicine: targetMedicine,
      batchCode: batchNumber,
      type: 'Received',
      qtyChange: '+$quantity',
      location: location,
    );
    return updatedQty;
  }

  /// Applies a stock adjustment immediately when [requiresApproval] is false.
  /// Returns the resulting batch quantity.
  int adjustStock({
    required StockMedicineModel targetMedicine,
    required StockBatchModel targetBatch,
    required AdjustmentDirection direction,
    required int quantity,
    required AdjustmentReason reason,
    bool requiresApproval = false,
  }) {
    final delta =
        direction == AdjustmentDirection.decrease ? -quantity : quantity;
    final resultingBatchQty = targetBatch.availableQty + delta;
    if (requiresApproval) return resultingBatchQty;

    final idx = medicines.indexWhere((m) => m.id == targetMedicine.id);
    if (idx != -1) {
      final current = medicines[idx];
      final updatedBatches = current.batches
          .map(
            (b) => b.batchCode == targetBatch.batchCode
                ? b.copyWith(availableQty: resultingBatchQty)
                : b,
          )
          .toList();
      final updatedQty = current.availableQty + delta;
      medicines[idx] = current.copyWith(
        availableQty: updatedQty < 0 ? 0 : updatedQty,
        status: _computeStatus(
          current: current,
          updatedQty: updatedQty < 0 ? 0 : updatedQty,
        ),
        batches: updatedBatches,
      );
    }

    final sign = delta >= 0 ? '+$delta' : '−${delta.abs()}';
    _recordMovement(
      medicine: targetMedicine,
      batchCode: targetBatch.batchCode,
      type: 'Adjusted (${reason.label})',
      qtyChange: sign,
      location: targetBatch.location,
      timestamp: '31 Oct 2026 · 12:10',
    );
    return resultingBatchQty;
  }

  /// Transfers stock between locations while keeping combined total unchanged.
  ({int sourceAfter, int destinationAfter, int combinedTotal}) transferStock({
    required StockMedicineModel sourceMedicine,
    required StockBatchModel sourceBatch,
    required int quantity,
    required String destinationLocation,
  }) {
    final sourceIdx = medicines.indexWhere((m) => m.id == sourceMedicine.id);
    final sourceAfter = sourceBatch.availableQty - quantity;
    if (sourceIdx != -1) {
      final current = medicines[sourceIdx];
      final updatedBatches = current.batches
          .map(
            (b) => b.batchCode == sourceBatch.batchCode
                ? b.copyWith(availableQty: sourceAfter)
                : b,
          )
          .toList();
      final updatedTotal = current.availableQty - quantity;
      medicines[sourceIdx] = current.copyWith(
        availableQty: updatedTotal,
        status: _computeStatus(current: current, updatedQty: updatedTotal),
        batches: updatedBatches,
      );
    }

    var destinationBefore = 0;
    final destIdx = medicines.indexWhere(
      (m) =>
          m.name == sourceMedicine.name &&
          m.strength == sourceMedicine.strength &&
          m.location == destinationLocation,
    );
    if (destIdx != -1) {
      final dest = medicines[destIdx];
      destinationBefore = dest.availableQty;
      final existingBatchIdx = dest.batches
          .indexWhere((b) => b.batchCode == sourceBatch.batchCode);
      final updatedDestBatches = existingBatchIdx == -1
          ? [
              sourceBatch.copyWith(
                availableQty: quantity,
                location: destinationLocation,
              ),
              ...dest.batches,
            ]
          : dest.batches
              .map(
                (b) => b.batchCode == sourceBatch.batchCode
                    ? b.copyWith(availableQty: b.availableQty + quantity)
                    : b,
              )
              .toList();
      final nextDestQty = dest.availableQty + quantity;
      medicines[destIdx] = dest.copyWith(
        availableQty: nextDestQty,
        nearestExpiry: dest.nearestExpiry == '—'
            ? sourceBatch.expiryDate
            : dest.nearestExpiry,
        status: _computeStatus(current: dest, updatedQty: nextDestQty),
        batches: updatedDestBatches,
      );
    }

    _recordMovement(
      medicine: sourceMedicine,
      batchCode: sourceBatch.batchCode,
      type: 'Transferred',
      qtyChange: '−$quantity',
      location: '${sourceMedicine.location} → $destinationLocation',
      timestamp: '31 Oct 2026 · 12:20',
    );

    return (
      sourceAfter: sourceAfter,
      destinationAfter: destinationBefore + quantity,
      combinedTotal: sourceMedicine.availableQty + destinationBefore,
    );
  }

  /// Initializes active (non-expired) batches for a Stocktake count sheet.
  void initStocktake({StockMedicineModel? targetMedicine}) {
    final medicine = targetMedicine ?? medicines.first;
    stocktakeRows.assignAll(
      medicine.batches
          .where((b) => !b.isExpired)
          .map(
            (b) => StocktakeRowModel(
              medicineId: medicine.id,
              medicineLabel: '${medicine.name} ${medicine.strength}',
              batchCode: b.batchCode,
              location: b.location,
              expectedQty: b.availableQty,
            ),
          )
          .toList(),
    );
  }

  void updateStocktakeCount(String batchCode, int countedQty) {
    final idx = stocktakeRows.indexWhere((r) => r.batchCode == batchCode);
    if (idx == -1) return;
    stocktakeRows[idx] = stocktakeRows[idx].copyWith(countedQty: countedQty);
  }

  ({int expectedTotal, int countedTotal, int varianceTotal, bool hasAnyCount})
      get stocktakeTotals {
    var expected = 0;
    var counted = 0;
    var hasAny = false;
    for (final row in stocktakeRows) {
      expected += row.expectedQty;
      if (row.countedQty != null) {
        hasAny = true;
        counted += row.countedQty!;
      } else {
        counted += row.expectedQty;
      }
    }
    return (
      expectedTotal: expected,
      countedTotal: counted,
      varianceTotal: counted - expected,
      hasAnyCount: hasAny,
    );
  }

  StockMedicineModel? get defaultTransferMedicine =>
      medicines.firstWhereOrNull((m) => m.batches.any((b) => !b.isExpired));
}
