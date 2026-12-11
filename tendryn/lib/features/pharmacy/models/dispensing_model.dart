import 'package:flutter/material.dart';
import 'package:tendryn/core/theme/app_colors.dart';

enum DispensingStatus {
  awaitingDispensing,
  dispensed;

  String get label => switch (this) {
        DispensingStatus.awaitingDispensing => 'Awaiting Dispensing',
        DispensingStatus.dispensed => 'Dispensed',
      };

  (Color bg, Color fg) get badgeColors => switch (this) {
        DispensingStatus.awaitingDispensing => (
            AppColors.statusAwaitingTint,
            AppColors.statusAwaitingText,
          ),
        DispensingStatus.dispensed => (
            AppColors.feedbackSuccessTint,
            AppColors.feedbackSuccess,
          ),
      };
}

/// Prescription row model for the Pharmacist Dispensing queue.
class DispensingPrescriptionModel {
  const DispensingPrescriptionModel({
    required this.id,
    required this.rxNumber,
    required this.patientName,
    required this.folderNumber,
    required this.medicine,
    required this.prescribedDate,
    required this.prescribedBy,
    required this.status,
  });

  final String id;
  final String rxNumber;
  final String patientName;
  final String folderNumber;
  final String medicine;
  final String prescribedDate;
  final String prescribedBy;
  final DispensingStatus status;

  DispensingPrescriptionModel copyWith({DispensingStatus? status}) {
    return DispensingPrescriptionModel(
      id: id,
      rxNumber: rxNumber,
      patientName: patientName,
      folderNumber: folderNumber,
      medicine: medicine,
      prescribedDate: prescribedDate,
      prescribedBy: prescribedBy,
      status: status ?? this.status,
    );
  }
}
