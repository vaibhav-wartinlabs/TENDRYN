import 'package:tendryn/routes/app_routes.dart';

/// Human-readable titles for routes (headers, navigation labels, tooltips).
abstract class RouteNames {
  static const dashboard = 'Dashboard';
  static const patientQuickView = 'Patient Quick View';
  static const patientSearchPreview = 'Patient Quick View';
  static const queue = 'Queue';
  static const patients = 'Patients';
  static const appointments = 'Appointments';
  static const bookAppointment = 'Book Appointment';
  static const billing = 'Billing';
  static const consultations = 'Consultations';
  static const labResults = 'Lab Results';
  static const vitalsTriage = 'Vitals / Triage';
  static const recordVitalsTriage = 'Vitals & Triage';
  static const labReferral = 'Lab Referral';
  static const labReferralDetails = 'Lab Referral Details';
  static const patientLabInfo = 'Patient Lab Information';
  static const dispensing = 'Dispensing';
  static const prescriptionDetails = 'Prescription Details';
  static const stockCheck = 'Stock check & batch selection';
  static const dispensingReview = 'Dispensing review';
  static const dispensingCompleted = 'Dispensing completed';
  static const pharmacyStock = 'Stock';
  static const medicineStockDetails = 'Medicine stock details';
  static const stockMovements = 'Stock movements';
  static const stockResult = 'Stock update';
  static const stocktake = 'Stocktake';
  static const varianceReview = 'Variance review';
  static const pharmacySuppliers = 'Suppliers';
  static const supplierDetails = 'Supplier Details';
  static const purchaseOrders = 'Purchase orders';
  static const createPurchaseOrder = 'Create Purchase Order';
  static const purchaseOrderDetails = 'Purchase Order Details';
  static const receiveAgainstPo = 'Receive Stock';

  static String titleOf(String route) => switch (route) {
        AppRoutes.dashboard => dashboard,
        AppRoutes.patientQuickView => patientQuickView,
        AppRoutes.patientSearchPreview => patientSearchPreview,
        AppRoutes.queue => queue,
        AppRoutes.patients => patients,
        AppRoutes.appointments => appointments,
        AppRoutes.bookAppointment => bookAppointment,
        AppRoutes.billing => billing,
        AppRoutes.consultations => consultations,
        AppRoutes.labResults => labResults,
        AppRoutes.vitalsTriage => vitalsTriage,
        AppRoutes.recordVitalsTriage => recordVitalsTriage,
        AppRoutes.labReferral => labReferral,
        AppRoutes.labReferralDetails => labReferralDetails,
        AppRoutes.patientLabInfo => patientLabInfo,
        AppRoutes.dispensing => dispensing,
        AppRoutes.prescriptionDetails => prescriptionDetails,
        AppRoutes.stockCheck => stockCheck,
        AppRoutes.dispensingReview => dispensingReview,
        AppRoutes.dispensingCompleted => dispensingCompleted,
        AppRoutes.pharmacyStock => pharmacyStock,
        AppRoutes.medicineStockDetails => medicineStockDetails,
        AppRoutes.stockMovements => stockMovements,
        AppRoutes.stockResult => stockResult,
        AppRoutes.stocktake => stocktake,
        AppRoutes.varianceReview => varianceReview,
        AppRoutes.pharmacySuppliers => pharmacySuppliers,
        AppRoutes.supplierDetails => supplierDetails,
        AppRoutes.purchaseOrders => purchaseOrders,
        AppRoutes.createPurchaseOrder => createPurchaseOrder,
        AppRoutes.purchaseOrderDetails => purchaseOrderDetails,
        AppRoutes.receiveAgainstPo => receiveAgainstPo,
        _ => '',
      };
}
