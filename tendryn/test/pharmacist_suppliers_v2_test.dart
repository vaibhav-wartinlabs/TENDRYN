import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/role/role_controller.dart';
import 'package:tendryn/core/theme/app_theme.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/controllers/suppliers_controller.dart';
import 'package:tendryn/features/pharmacy/models/supplier_model.dart';
import 'package:tendryn/features/pharmacy/views/po_details_view.dart';
import 'package:tendryn/features/pharmacy/views/suppliers_view.dart';
import 'package:tendryn/features/pharmacy/widgets/suppliers_dialogs.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/services/connectivity_service.dart';
import 'package:tendryn/widgets/common/app_shell.dart';
import 'package:tendryn/widgets/mobile/bottom_navigation.dart';

class _FakeConnectivityService extends GetxService
    implements ConnectivityService {
  @override
  final isOnline = true.obs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    Get.put<ConnectivityService>(_FakeConnectivityService(), permanent: true);
    Get.put(RoleController());
    RoleController.to.currentRole.value = ClinicRole.pharmacist;
    Get.put(StockController());
    Get.put(SuppliersController());
  });

  tearDown(() {
    ResponsiveHelper.debugIsDesktopPlatformOverride = null;
    Get.reset();
  });

  Future<void> pumpHub(
    WidgetTester tester, {
    required Size size,
    required bool isDesktopPlatform,
  }) async {
    ResponsiveHelper.debugIsDesktopPlatformOverride = isDesktopPlatform;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.pharmacySuppliers,
          child: SuppliersView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Suppliers hub supports search empty state, offline, view-only, and loading states', (
    tester,
  ) async {
    await pumpHub(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
    );
    expect(find.text('MedSupply Distribution'), findsOneWidget);
    expect(find.text('CareMed Wholesale'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Zeta');
    await tester.pumpAndSettle();
    expect(find.text('No suppliers match “Zeta”'), findsOneWidget);
    await tester.tap(find.text('Clear Search'));
    await tester.pumpAndSettle();
    expect(find.text('MedSupply Distribution'), findsOneWidget);

    Get.find<ConnectivityService>().isOnline.value = false;
    await tester.pumpAndSettle();
    expect(find.text("You're offline."), findsOneWidget);
    Get.find<ConnectivityService>().isOnline.value = true;

    SuppliersController.to.isViewOnly.value = true;
    await tester.pumpAndSettle();
    expect(find.text('View only'), findsOneWidget);
    await tester.tap(find.text('Add Supplier'));
    await tester.pumpAndSettle();
    expect(find.text('Purchasing permission required'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    SuppliersController.to.isViewOnly.value = false;
    SuppliersController.to.isLoading.value = true;
    await tester.pumpAndSettle();
    expect(find.text('Loading suppliers...'), findsOneWidget);
  });

  testWidgets('Add Supplier validates fields, flags duplicate, adds new supplier, and Edit Supplier updates contact', (
    tester,
  ) async {
    await pumpHub(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
    );

    await tester.tap(find.text('Add Supplier'));
    await tester.pumpAndSettle();

    // Empty name + invalid phone + invalid email
    await tester.enterText(find.byType(TextField).at(3), '+27 00');
    await tester.enterText(find.byType(TextField).at(4), 'bad-email');
    await tester.tap(find.text('Save Supplier'));
    await tester.pumpAndSettle();
    expect(find.text('Fix 3 fields to save this supplier.'), findsOneWidget);

    // Duplicate name check
    await tester.enterText(
      find.byType(TextField).at(1),
      'MedSupply Distribution',
    );
    await tester.enterText(find.byType(TextField).at(3), '+27 00 000 0003');
    await tester.enterText(
      find.byType(TextField).at(4),
      'orders@supplierc.example',
    );
    await tester.tap(find.text('Save Supplier'));
    await tester.pumpAndSettle();
    expect(find.text('A supplier with this name already exists.'), findsOneWidget);
    expect(find.text('View Existing Supplier'), findsOneWidget);

    // Save unique supplier
    await tester.enterText(find.byType(TextField).at(1), 'Supplier C (demo)');
    await tester.enterText(
      find.byType(TextField).at(2),
      'Contact Person C (demo)',
    );
    await tester.tap(find.text('View Existing Supplier'));
    await tester.pumpAndSettle();

    // In Supplier Details -> Edit Supplier
    expect(find.text('Supplier Details'), findsOneWidget);
    await tester.tap(find.text('Edit Supplier'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Supplier'), findsWidgets);
    await tester.enterText(
      find.byType(TextField).at(1),
      'Contact Person A2 (demo)',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Supplier details updated successfully.'), findsOneWidget);
    expect(find.text('Contact Person A2 (demo)'), findsOneWidget);
  });

  testWidgets('Draft PO cancels via confirmation dialog and partial + full receiving updates stock and PO status', (
    tester,
  ) async {
    await pumpHub(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
    );

    await tester.tap(find.text('Purchase Orders'));
    await tester.pumpAndSettle();

    // Cancel Draft PO-0023
    await tester.tap(find.text('View PO').at(1));
    await tester.pumpAndSettle();
    expect(find.text('Cancel Order'), findsOneWidget);
    await tester.tap(find.text('Cancel Order'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel purchase order?'), findsOneWidget);
    await tester.tap(find.text('Cancel Order').last);
    await tester.pumpAndSettle();
    expect(find.text('Purchase order cancelled.'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    await tester.tap(find.text('Back to Purchase Orders'));
    await tester.pumpAndSettle();

    // Partial receipt (30 of 50) against PO-0024 -> Partially Received
    await tester.tap(find.text('View PO').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Receive Stock'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, '50'), '30');
    await tester.pumpAndSettle();
    expect(find.text('Proposal — pending PO confirmation'), findsOneWidget);
    await tester.ensureVisible(find.text('Review Stock Receipt'));
    await tester.tap(find.text('Review Stock Receipt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm Stock Receipt'));
    await tester.pumpAndSettle();
    expect(find.text('Stock Received Successfully'), findsOneWidget);
    expect(
      StockController.to.medicines.firstWhere((m) => m.id == 'med-4').availableQty,
      38,
    );

    await tester.tap(find.text('View Updated Purchase Order'));
    await tester.pumpAndSettle();
    expect(find.text('Partially Received'), findsOneWidget);
    expect(find.text('View Outstanding'), findsOneWidget);

    await tester.tap(find.text('View Outstanding'));
    await tester.pumpAndSettle();
    expect(find.text('Outstanding Quantity'), findsOneWidget);
    await tester.tap(find.text('Receive Remaining Stock').last);
    await tester.pumpAndSettle();

    // Receive remaining 20 units -> Received
    await tester.ensureVisible(find.text('Review Stock Receipt'));
    await tester.tap(find.text('Review Stock Receipt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm Stock Receipt'));
    await tester.pumpAndSettle();
    expect(
      StockController.to.medicines.firstWhere((m) => m.id == 'med-4').availableQty,
      58,
    );
    expect(
      SuppliersController.to.purchaseOrders
          .firstWhere((p) => p.poNumber == 'PO-0024')
          .status,
      PurchaseOrderStatus.received,
    );
  });

  testWidgets('PO Details Mobile & Tablet render cleanly without bottom nav and Sync conflict/Session expired dialogs work', (
    tester,
  ) async {
    ResponsiveHelper.debugIsDesktopPlatformOverride = false;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final order = SuppliersController.to.purchaseOrders.first;
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: AppShell(
          route: AppRoutes.purchaseOrderDetails,
          child: PurchaseOrderDetailsView(order: order),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.text('PO-0024'), findsOneWidget);

    final ctx = tester.element(find.byType(PurchaseOrderDetailsView));
    showSupplierSyncConflictDialog(
      ctx,
      supplierName: 'MedSupply Distribution',
      fieldLabel: 'Contact person',
      deviceValue: 'Contact Person A2 (demo)',
      syncedValue: 'Contact Person A3 (demo)',
      onKeepSynced: () {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Sync conflict'), findsOneWidget);
    await tester.tap(find.text('Keep Synced Record'));
    await tester.pumpAndSettle();

    showSessionExpiredDialog(ctx);
    await tester.pumpAndSettle();
    expect(find.text('Session expired'), findsOneWidget);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
  });
}
