import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/role/role_controller.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_theme.dart';
import 'package:tendryn/features/pharmacy/controllers/stock_controller.dart';
import 'package:tendryn/features/pharmacy/views/medicine_stock_details_view.dart';
import 'package:tendryn/features/pharmacy/views/stock_movements_view.dart';
import 'package:tendryn/features/pharmacy/views/stock_view.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/services/connectivity_service.dart';
import 'package:tendryn/widgets/common/app_shell.dart';
import 'package:tendryn/widgets/common/user_menu.dart';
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

  Future<void> pumpStockShell(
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
          route: AppRoutes.pharmacyStock,
          child: StockView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('StockView renders Desktop, Tablet, and Mobile layouts cleanly', (
    tester,
  ) async {
    // 1. Desktop
    await pumpStockShell(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
    );
    expect(find.text('Receive Stock'), findsOneWidget);
    expect(find.text('Start Stocktake'), findsOneWidget);
    expect(find.text('Medicines'), findsOneWidget);
    expect(find.text('4 medicines'), findsOneWidget);
    expect(find.text('Expiring Soon'), findsOneWidget);
    expect(find.text('Low Stock'), findsNWidgets(2));
    expect(find.text('Out of Stock'), findsOneWidget);
    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(tester.getTopRight(find.byType(UserMenu)).dx, closeTo(1256.0, 0.5));

    // 2. Tablet keeps bottom navigation on top-level Stock tab
    await pumpStockShell(
      tester,
      size: const Size(800, 1024),
      isDesktopPlatform: false,
    );
    expect(find.byType(AppBottomNavigation), findsOneWidget);
    expect(find.text('Emergency cupboard (demo)'), findsOneWidget);
    expect(find.text('View Details'), findsNWidgets(4));

    // 3. Mobile keeps bottom navigation on top-level Stock tab
    await pumpStockShell(
      tester,
      size: const Size(390, 844),
      isDesktopPlatform: false,
    );
    expect(find.byType(AppBottomNavigation), findsOneWidget);
    expect(find.text('Receive Stock'), findsOneWidget);
    expect(find.text('View Details'), findsNWidgets(4));
  });

  testWidgets('StockView search, filter menu, and empty state work cleanly', (
    tester,
  ) async {
    await pumpStockShell(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
    );

    // Filter via popup menu to Low Stock
    await tester.tap(
      find.byWidgetPredicate((w) => w is PopupMenuButton<String>),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low Stock').last);
    await tester.pumpAndSettle();
    expect(find.text('2 medicines'), findsOneWidget);
    expect(find.text('1 g (demo)'), findsOneWidget);
    expect(find.text('Medicine B'), findsOneWidget);

    // Search non-matching query triggers empty state
    await tester.enterText(find.byType(TextField), 'NonExistentMed');
    await tester.pumpAndSettle();
    expect(find.text('No medicines'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    // Clear filters restores all 4 medicines
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('4 medicines'), findsOneWidget);
  });

  testWidgets('Offline and sync conflict banners appear when toggled', (
    tester,
  ) async {
    await pumpStockShell(
      tester,
      size: const Size(1280, 800),
      isDesktopPlatform: true,
    );

    expect(find.text('Offline / sync pending'), findsNothing);
    expect(find.text('Sync conflict'), findsNothing);

    Get.find<ConnectivityService>().isOnline.value = false;
    StockController.to.hasSyncConflict.value = true;
    await tester.pumpAndSettle();

    expect(find.text('Offline / sync pending'), findsOneWidget);
    expect(find.text('Sync conflict'), findsOneWidget);
  });

  testWidgets(
    'MedicineStockDetailsView & Batch details open cleanly and hide bottom nav on Tablet and Mobile',
    (tester) async {
      // 1. Desktop
      await pumpStockShell(
        tester,
        size: const Size(1280, 800),
        isDesktopPlatform: true,
      );
      await tester.tap(find.text('View Details').first);
      await tester.pumpAndSettle();

      expect(find.byType(MedicineStockDetailsView), findsOneWidget);
      expect(find.text('Back to Stock'), findsOneWidget);
      expect(find.text('Expiring soon'), findsOneWidget);
      expect(find.text('BATCH-2025-A12'), findsOneWidget);
      expect(find.text('BATCH-2024-Z09'), findsOneWidget);

      // Open valid batch details drawer
      final firstViewBatch = find.text('View Batch').first;
      await tester.ensureVisible(firstViewBatch);
      await tester.tap(firstViewBatch);
      await tester.pumpAndSettle();
      expect(find.text('Batch details'), findsOneWidget);
      expect(find.text('Expiring within 90 days'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Open expired batch details drawer
      final lastViewBatch = find.text('View Batch').last;
      await tester.ensureVisible(lastViewBatch);
      await tester.tap(lastViewBatch);
      await tester.pumpAndSettle();
      expect(find.text('Expired batch — not usable'), findsOneWidget);
      expect(find.text('Expired — not usable'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Back to Stock'));
      await tester.tap(find.text('Back to Stock'));
      await tester.pumpAndSettle();
      expect(find.byType(StockView), findsOneWidget);

      // 2. Tablet (bottom nav hidden on MedicineStockDetailsView and Batch details)
      await pumpStockShell(
        tester,
        size: const Size(800, 1024),
        isDesktopPlatform: false,
      );
      await tester.tap(find.text('View Details').first);
      await tester.pumpAndSettle();
      expect(find.byType(MedicineStockDetailsView), findsOneWidget);
      expect(find.byType(AppBottomNavigation), findsNothing);

      final tabletExpiredBatch = find.text('View Batch').last;
      await tester.ensureVisible(tabletExpiredBatch);
      await tester.tap(tabletExpiredBatch);
      await tester.pumpAndSettle();
      expect(find.text('Batch details'), findsOneWidget);
      expect(find.byType(AppBottomNavigation), findsNothing);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(AppIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(find.byType(AppBottomNavigation), findsOneWidget);

      // 3. Mobile (bottom nav hidden on pushed sub-page)
      await pumpStockShell(
        tester,
        size: const Size(390, 844),
        isDesktopPlatform: false,
      );
      await tester.tap(find.text('View Details').first);
      await tester.pumpAndSettle();
      expect(find.byType(MedicineStockDetailsView), findsOneWidget);
      expect(find.byType(AppBottomNavigation), findsNothing);
    },
  );

  testWidgets(
    'StockMovementsView & Movement detail render cleanly and hide bottom nav on Tablet/Mobile',
    (tester) async {
      // Desktop
      await pumpStockShell(
        tester,
        size: const Size(1280, 800),
        isDesktopPlatform: true,
      );
      await tester.tap(find.text('View Details').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Movements'));
      await tester.pumpAndSettle();

      expect(find.byType(StockMovementsView), findsOneWidget);
      expect(find.text('Stock movements'), findsOneWidget);
      expect(find.text('BATCH-2026-C01'), findsOneWidget);

      await tester.tap(find.text('View').first);
      await tester.pumpAndSettle();
      expect(find.text('Movement detail'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Back to Stock'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back to Stock'));
      await tester.pumpAndSettle();

      // Mobile sub-page has no bottom nav
      await pumpStockShell(
        tester,
        size: const Size(390, 844),
        isDesktopPlatform: false,
      );
      await tester.tap(find.text('View Details').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View Movements'));
      await tester.tap(find.text('View Movements'));
      await tester.pumpAndSettle();

      expect(find.byType(StockMovementsView), findsOneWidget);
      expect(find.byType(AppBottomNavigation), findsNothing);
    },
  );

  testWidgets(
    'Receive stock panel validates and records incoming batch + movement across Desktop, Tablet, Mobile',
    (tester) async {
      // Desktop flow with live state update
      await pumpStockShell(
        tester,
        size: const Size(1280, 800),
        isDesktopPlatform: true,
      );
      await tester.tap(find.text('Receive Stock'));
      await tester.pumpAndSettle();

      expect(find.text('Receive stock'), findsOneWidget);
      expect(find.text('Review Receipt'), findsOneWidget);

      // Update batch field & quantity then submit
      await tester.enterText(
        find.widgetWithText(TextField, '100'),
        '50',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'BATCH-2026-C01'),
        'BATCH-2026-NEW',
      );
      await tester.tap(find.text('Review Receipt'));
      await tester.pumpAndSettle();

      // Step 2: Review receipt before confirm
      expect(find.text('Review receipt'), findsOneWidget);
      expect(StockController.to.medicines.first.availableQty, 180);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('Stock received'), findsOneWidget);
      expect(StockController.to.medicines.first.availableQty, 230);
      expect(
        StockController.to.medicines.first.batches.first.batchCode,
        'BATCH-2026-NEW',
      );
      expect(StockController.to.movements.first.qtyChange, '+50');
      await tester.tap(find.text('View Stock'));
      await tester.pumpAndSettle();

      // Tablet hides bottom nav on Receive stock full-page route
      await pumpStockShell(
        tester,
        size: const Size(800, 1024),
        isDesktopPlatform: false,
      );
      await tester.tap(find.text('Receive Stock'));
      await tester.pumpAndSettle();
      expect(find.text('Receive stock'), findsOneWidget);
      expect(find.byType(AppBottomNavigation), findsNothing);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Mobile opens bottom sheet and validates empty quantity
      await pumpStockShell(
        tester,
        size: const Size(390, 844),
        isDesktopPlatform: false,
      );
      await tester.tap(find.text('Receive Stock'));
      await tester.pumpAndSettle();
      expect(find.text('Receive stock'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, '100'),
        '0',
      );
      await tester.tap(find.text('Review Receipt'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a valid quantity greater than 0.'),
        findsOneWidget,
      );
    },
  );
}
