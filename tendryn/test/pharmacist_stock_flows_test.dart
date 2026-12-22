import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/role/role_controller.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_theme.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/views/stock_view.dart';
import 'package:tendryn/features/pharmacy/views/stocktake_view.dart';
import 'package:tendryn/features/pharmacy/views/suppliers_view.dart';
import 'package:tendryn/features/pharmacy/widgets/receive_stock_panel.dart';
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
  });

  tearDown(() {
    ResponsiveHelper.debugIsDesktopPlatformOverride = null;
    Get.reset();
  });

  Future<void> pumpRoute(
    WidgetTester tester, {
    required Size size,
    required bool isDesktopPlatform,
    required String route,
    required Widget child,
  }) async {
    ResponsiveHelper.debugIsDesktopPlatformOverride = isDesktopPlatform;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: AppShell(route: route, child: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Receive stock failure screen displays Save failed and keeps stock unchanged', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
      route: AppRoutes.pharmacyStock,
      child: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => showReceiveStockPanel(
            context,
            simulateFailure: true,
          ),
          child: const Text('Trigger Fail'),
        ),
      ),
    );
    final stock = StockController.to;
    final initialQty = stock.medicines.first.availableQty;

    await tester.tap(find.text('Trigger Fail'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review Receipt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('Receive stock failed'), findsOneWidget);
    expect(find.text('Save failed'), findsOneWidget);
    expect(stock.medicines.first.availableQty, initialQty);
  });

  testWidgets('Adjust stock validates below-zero error, applies valid decrease, and supports Approval required', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
      route: AppRoutes.pharmacyStock,
      child: const StockView(),
    );

    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    expect(find.text('Adjust stock'), findsOneWidget);

    // Below-zero validation error state
    await tester.enterText(find.widgetWithText(TextField, '10'), '90');
    await tester.pumpAndSettle();
    expect(find.text('Invalid quantity'), findsOneWidget);
    expect(find.textContaining('resulting quantity would be'), findsOneWidget);

    // Valid decrease updates batch live
    await tester.enterText(find.widgetWithText(TextField, '90'), '10');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review Adjustment'));
    await tester.pumpAndSettle();
    expect(find.text('Adjustment completed'), findsOneWidget);
    expect(StockController.to.medicines.first.batches.first.availableQty, 70);

    await tester.tap(find.text('View Stock'));
    await tester.pumpAndSettle();

    // Count Correction routes to Approval required without mutating qty
    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Count Correction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review Adjustment'));
    await tester.pumpAndSettle();
    expect(find.text('Adjustment · Approval required'), findsOneWidget);
    expect(find.text('Pending approval'), findsOneWidget);
    expect(StockController.to.medicines.first.batches.first.availableQty, 70);
  });

  testWidgets('Stocktake excludes expired batch, updates count, shows Variance review, and submits without bottom nav on Mobile', (
    tester,
  ) async {
    // Desktop happy + variance flow
    await pumpRoute(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
      route: AppRoutes.pharmacyStock,
      child: const StockView(),
    );

    await tester.tap(find.text('Start Stocktake'));
    await tester.pumpAndSettle();
    expect(find.text('Count sheet'), findsOneWidget);
    expect(find.text('BATCH-2025-A12'), findsOneWidget);
    expect(find.text('BATCH-2025-B04'), findsOneWidget);

    await tester.tap(find.text('Enter Count').first);
    await tester.pumpAndSettle();
    expect(find.text('Enter count'), findsOneWidget);
    await tester.tap(find.text('Save count'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Review variance'));
    await tester.pumpAndSettle();
    expect(find.text('Variance review'), findsOneWidget);
    expect(find.text('Stocktake discrepancy'), findsOneWidget);

    await tester.tap(find.text('Submit stocktake'));
    await tester.pumpAndSettle();
    expect(find.text('Stocktake submitted'), findsOneWidget);
    expect(find.text('Pending approval'), findsOneWidget);
    await tester.tap(find.text('View Stock'));
    await tester.pumpAndSettle();

    // Mobile hides bottom nav on Stocktake sub-page
    await pumpRoute(
      tester,
      size: const Size(390, 844),
      isDesktopPlatform: false,
      route: AppRoutes.stocktake,
      child: const StocktakeView(),
    );
    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.text('BATCH-2025-A12'), findsOneWidget);
    expect(find.text('BATCH-2025-B04'), findsOneWidget);
  });

  testWidgets('Transfer stock validates same location, shows Review transfer, and preserves combined total', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
      route: AppRoutes.pharmacyStock,
      child: const StockView(),
    );

    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Transfer stock'), findsOneWidget);

    // Trigger same-location error
    await tester.tap(find.text('Emergency cupboard (demo)').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Main pharmacy store').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Transfer failed'), findsOneWidget);

    // Switch back to Emergency cupboard (demo) and confirm transfer
    await tester.tap(find.text('Main pharmacy store').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emergency cupboard (demo)').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Review transfer'), findsOneWidget);
    expect(find.textContaining('180 (unchanged)'), findsOneWidget);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Transfer confirmation'), findsOneWidget);
    expect(find.text('Stock moved'), findsOneWidget);

    final mainMed = StockController.to.medicines.first;
    final emergencyMed = StockController.to.medicines[2];
    expect(mainMed.availableQty + emergencyMed.availableQty, 180);
  });

  testWidgets('Suppliers keeps bottom nav on Tablet/Mobile, Purchase orders hides it and opens pre-filled Receive stock', (
    tester,
  ) async {
    // Desktop
    await pumpRoute(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
      route: AppRoutes.pharmacySuppliers,
      child: const SuppliersView(),
    );
    expect(find.text('MedSupply Distribution'), findsOneWidget);
    expect(find.text('CareMed Wholesale'), findsOneWidget);

    await tester.tap(find.text('Purchase Orders'));
    await tester.pumpAndSettle();
    expect(find.text('PO-0024'), findsOneWidget);

    await tester.tap(find.text('View PO').first);
    await tester.pumpAndSettle();
    expect(find.text('Purchase Order Details'), findsOneWidget);

    await tester.tap(find.text('Receive Stock'));
    await tester.pumpAndSettle();
    expect(find.text('Receipt details'), findsOneWidget);
    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Back to Purchase Orders'));
    await tester.tap(find.text('Back to Purchase Orders'));
    await tester.pumpAndSettle();

    // Tablet: Suppliers has bottom nav; PO Details hides it
    await pumpRoute(
      tester,
      size: const Size(800, 1024),
      isDesktopPlatform: false,
      route: AppRoutes.pharmacySuppliers,
      child: const SuppliersView(),
    );
    expect(find.byType(AppBottomNavigation), findsOneWidget);
    await tester.tap(find.text('View PO').first);
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.text('Purchase Order Details'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsOneWidget);

    // Mobile: Suppliers has bottom nav
    await pumpRoute(
      tester,
      size: const Size(390, 844),
      isDesktopPlatform: false,
      route: AppRoutes.pharmacySuppliers,
      child: const SuppliersView(),
    );
    expect(find.byType(AppBottomNavigation), findsOneWidget);
  });
}
