import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tendryn/features/pharmacy/models/dispensing_model.dart';

/// Controller for the Pharmacist Dispensing queue screen.
class DispensingController extends GetxController {
  static DispensingController get to => Get.find<DispensingController>();

  final searchController = TextEditingController();
  final searchFocusNode = FocusNode();

  final prescriptions = <DispensingPrescriptionModel>[
    const DispensingPrescriptionModel(
      id: 'rx-1',
      rxNumber: 'RX-0042',
      patientName: 'John Smith',
      folderNumber: 'TND-000124',
      medicine: 'Paracetamol 500 mg tablet',
      prescribedDate: '31 Oct 2026',
      prescribedBy: 'Dr Thandi Nkosi',
      status: DispensingStatus.awaitingDispensing,
    ),
    const DispensingPrescriptionModel(
      id: 'rx-2',
      rxNumber: 'RX-0038',
      patientName: 'Naledi Molefe',
      folderNumber: 'TND-000118',
      medicine: 'Paracetamol 500 mg tablet',
      prescribedDate: '29 Oct 2026',
      prescribedBy: 'Dr Thandi Nkosi',
      status: DispensingStatus.awaitingDispensing,
    ),
    const DispensingPrescriptionModel(
      id: 'rx-3',
      rxNumber: 'RX-0035',
      patientName: 'Amahle Khumalo',
      folderNumber: 'TND-000102',
      medicine: 'Paracetamol 1 g tablet',
      prescribedDate: '28 Oct 2026',
      prescribedBy: 'Dr Thandi Nkosi',
      status: DispensingStatus.dispensed,
    ),
    const DispensingPrescriptionModel(
      id: 'rx-4',
      rxNumber: 'RX-0031',
      patientName: 'Sipho Dlamini',
      folderNumber: 'TND-000097',
      medicine: 'Paracetamol 500 mg tablet',
      prescribedDate: '27 Oct 2026',
      prescribedBy: 'Dr Thandi Nkosi',
      status: DispensingStatus.dispensed,
    ),
  ].obs;

  final searchQuery = ''.obs;
  final selectedStatusFilter = Rxn<DispensingStatus>();
  final currentPage = 1.obs;
  static const int pageSize = 10;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      currentPage.value = 1;
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  void setStatusFilter(DispensingStatus? status) {
    selectedStatusFilter.value = status;
    currentPage.value = 1;
  }

  void clearFilters() {
    searchController.clear();
    selectedStatusFilter.value = null;
    currentPage.value = 1;
  }

  void focusSearch() {
    searchFocusNode.requestFocus();
  }

  /// Marks a prescription as [DispensingStatus.dispensed] after confirmation.
  DispensingPrescriptionModel? markDispensed(String prescriptionId) {
    final index = prescriptions.indexWhere((item) => item.id == prescriptionId);
    if (index == -1) return null;
    final updated = prescriptions[index].copyWith(
      status: DispensingStatus.dispensed,
    );
    prescriptions[index] = updated;
    return updated;
  }

  List<DispensingPrescriptionModel> get filteredPrescriptions {
    final query = searchQuery.value.trim().toLowerCase();
    final filter = selectedStatusFilter.value;

    return prescriptions.where((item) {
      if (filter != null && item.status != filter) return false;
      if (query.isEmpty) return true;
      return item.patientName.toLowerCase().contains(query) ||
          item.folderNumber.toLowerCase().contains(query) ||
          item.rxNumber.toLowerCase().contains(query) ||
          item.medicine.toLowerCase().contains(query) ||
          item.prescribedBy.toLowerCase().contains(query);
    }).toList();
  }

  int get totalPages {
    final count = filteredPrescriptions.length;
    if (count == 0) return 1;
    if (searchQuery.value.trim().isEmpty && selectedStatusFilter.value == null) {
      return 10;
    }
    return (count / pageSize).ceil();
  }

  List<DispensingPrescriptionModel> get pagedPrescriptions {
    final list = filteredPrescriptions;
    if (list.isEmpty) return const [];
    if (list.length <= pageSize) return list;
    final safePage = currentPage.value.clamp(1, totalPages);
    final start = (safePage - 1) * pageSize;
    final end = (start + pageSize).clamp(0, list.length);
    return list.sublist(start, end);
  }

  int get awaitingCount => prescriptions
      .where((p) => p.status == DispensingStatus.awaitingDispensing)
      .length;

  int get dispensedCount =>
      prescriptions.where((p) => p.status == DispensingStatus.dispensed).length;

  String get rangeLabel {
    final total = filteredPrescriptions.length;
    if (total == 0) return 'Showing 0 prescriptions';
    if (total <= pageSize) {
      return 'Showing 1-$total of $total prescriptions';
    }
    final safePage = currentPage.value.clamp(1, totalPages);
    final start = ((safePage - 1) * pageSize + 1).clamp(1, total);
    final end = (start + pagedPrescriptions.length - 1).clamp(start, total);
    return 'Showing $start-$end of $total prescriptions';
  }
}
