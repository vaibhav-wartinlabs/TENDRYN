import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/role/role_controller.dart';
import 'package:tendryn/core/theme/app_icons.dart';
import 'package:tendryn/core/theme/app_theme.dart';
import 'package:tendryn/features/pharmacy/controllers/dispensing_controller.dart';
import 'package:tendryn/features/pharmacy/views/dispensing_view.dart';
import 'package:tendryn/features/pharmacy/views/stock_view.dart';
import 'package:tendryn/features/pharmacy/views/suppliers_view.dart';
import 'package:tendryn/routes/app_routes.dart';
import 'package:tendryn/services/connectivity_service.dart';
import 'package:tendryn/widgets/common/app_action_menu.dart';
import 'package:tendryn/widgets/common/app_shell.dart';
import 'package:tendryn/widgets/common/doctor_coming_soon_view.dart';
import 'package:tendryn/widgets/common/nav_destination.dart';
import 'package:tendryn/widgets/mobile/bottom_navigation.dart';

class _FakeConnectivityService extends GetxService implements ConnectivityService {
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

  test('ClinicRole.pharmacist exposes expected metadata and nav destinations', () {
    expect(ClinicRole.pharmacist.label, 'Pharmacist');
    expect(ClinicRole.pharmacist.jobTitle, 'Pharmacist');
    expect(ClinicRole.pharmacist.demoUserName, 'Sipho Mokoena');

    final desktop = NavDestinations.forRole(ClinicRole.pharmacist);
    final bottom = NavDestinations.forRoleBottom(ClinicRole.pharmacist);
    expect(desktop.map((d) => d.label), ['Dispensing', 'Stock', 'Suppliers']);
    expect(bottom.map((d) => d.label), ['Dispensing', 'Stock', 'Suppliers']);
    expect(RoleController.to.homeRoute, AppRoutes.dispensing);
  });

  testWidgets('DispensingView renders Desktop, Tablet, and Mobile layouts cleanly', (tester) async {
    // 1. Desktop
    ResponsiveHelper.debugIsDesktopPlatformOverride = true;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dispensing'), findsWidgets);
    expect(find.text('Dispensing queue'), findsOneWidget);
    expect(find.text('2 awaiting dispensing · 2 dispensed'), findsOneWidget);
    expect(find.text('John Smith'), findsOneWidget);
    expect(find.text('Naledi Molefe'), findsOneWidget);
    expect(find.text('Amahle Khumalo'), findsOneWidget);
    expect(find.text('Sipho Dlamini'), findsOneWidget);
    expect(find.text('Showing 1-4 of 4 prescriptions'), findsOneWidget);

    // Tapping page 2 / Next must not throw rangeLabel clamp error
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(DispensingController.to.currentPage.value, 2);
    expect(find.text('Showing 1-4 of 4 prescriptions'), findsOneWidget);

    // Tapping 3-dots opens the 4 prescription actions
    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Open prescription'), findsOneWidget);
    expect(find.text('Begin dispensing'), findsOneWidget);
    expect(find.text('Check stock'), findsOneWidget);
    expect(find.text('Request clarification'), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    // Tapping Filter opens compact status filter menu and filters rows
    await tester.tap(find.byTooltip('Filter prescriptions'));
    await tester.pumpAndSettle();
    expect(find.text('All Prescriptions'), findsOneWidget);
    await tester.tap(find.text('Dispensed').last);
    await tester.pumpAndSettle();
    expect(DispensingController.to.filteredPrescriptions.length, 2);
    DispensingController.to.clearFilters();
    await tester.pumpAndSettle();

    // 2. Tablet
    ResponsiveHelper.debugIsDesktopPlatformOverride = false;
    tester.view.physicalSize = const Size(800, 1024);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('RX-0042'), findsOneWidget);

    // 3. Mobile
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsOneWidget);
    expect(find.text('RX-0042'), findsOneWidget);
    expect(find.text('John Smith'), findsOneWidget);
  });

  testWidgets('DispensingView search filters prescriptions and clears cleanly', (tester) async {
    ResponsiveHelper.debugIsDesktopPlatformOverride = true;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Naledi');
    await tester.pumpAndSettle();
    expect(find.text('Naledi Molefe'), findsOneWidget);
    expect(find.text('John Smith'), findsNothing);

    await tester.enterText(find.byType(TextField), 'NoSuchPatient');
    await tester.pumpAndSettle();
    expect(find.text('No prescriptions match your search'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(DispensingController.to.filteredPrescriptions.length, 4);
    expect(find.text('John Smith'), findsOneWidget);
  });

  testWidgets('Pharmacist Stock and Suppliers routes render live views', (tester) async {
    ResponsiveHelper.debugIsDesktopPlatformOverride = true;
    tester.view.physicalSize = const Size(1280, 800);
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
    expect(find.byType(DoctorComingSoonView), findsNothing);
    expect(find.byType(StockView), findsOneWidget);
    expect(find.text('Stock'), findsAtLeastNWidgets(1));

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
    expect(find.byType(DoctorComingSoonView), findsNothing);
    expect(find.byType(SuppliersView), findsOneWidget);
    expect(find.text('MedSupply Distribution'), findsOneWidget);
  });

  testWidgets('Open prescription opens PrescriptionDetailsView across Desktop, Tablet, and Mobile without bottom nav', (tester) async {
    // 1. Desktop
    ResponsiveHelper.debugIsDesktopPlatformOverride = true;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open prescription'));
    await tester.pumpAndSettle();

    expect(find.text('Prescription details'), findsOneWidget);
    expect(find.text('CRITICAL ALERT · Allergy: Penicillin (anaphylaxis)'), findsNothing);
    expect(find.text('Patient & prescription'), findsOneWidget);
    expect(find.text('Medication (from approved prescription)'), findsOneWidget);
    expect(find.text('Back to Dispensing'), findsOneWidget);

    await tester.tap(find.text('Back to Dispensing'));
    await tester.pumpAndSettle();
    expect(find.text('Dispensing queue'), findsOneWidget);

    // 2. Tablet: no bottom nav + boxed back button
    ResponsiveHelper.debugIsDesktopPlatformOverride = false;
    tester.view.physicalSize = const Size(800, 1024);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open prescription'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Prescription details'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsOneWidget);

    // 3. Mobile: no bottom nav + top header with boxed back button
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open prescription'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Prescription details'), findsOneWidget);
    expect(find.text('Begin dispensing'), findsOneWidget);
  });

  testWidgets('Check stock opens StockCheckView across Desktop, Tablet, and Mobile without bottom nav', (tester) async {
    // 1. Desktop
    ResponsiveHelper.debugIsDesktopPlatformOverride = true;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();

    expect(find.text('Stock check & batch selection'), findsOneWidget);
    expect(find.text('BATCH-2025-A12'), findsOneWidget);
    expect(find.text('BATCH-2025-B04'), findsOneWidget);
    expect(find.text('BATCH-2024-Z09'), findsOneWidget);
    expect(find.text('Selected'), findsOneWidget);

    // Selecting second valid batch updates selection; expired batch stays unselectable
    await tester.tap(find.text('BATCH-2025-B04'));
    await tester.pumpAndSettle();
    expect(find.text('Selected'), findsOneWidget);

    await tester.tap(find.text('BATCH-2024-Z09'));
    await tester.pumpAndSettle();
    expect(find.text('Expired — not selectable'), findsOneWidget);

    await tester.ensureVisible(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Dispensing queue'), findsOneWidget);

    // 2. Tablet: no bottom nav + boxed back button
    ResponsiveHelper.debugIsDesktopPlatformOverride = false;
    tester.view.physicalSize = const Size(800, 1024);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Stock check & batch selection'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsOneWidget);

    // 3. Mobile: no bottom nav + boxed back button
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Stock check & batch selection'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsOneWidget);
  });

  testWidgets('Continue to review opens DispensingReviewView across Desktop, Tablet, and Mobile without bottom nav', (tester) async {
    // 1. Desktop
    ResponsiveHelper.debugIsDesktopPlatformOverride = true;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('BATCH-2025-B04'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue to review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();

    expect(find.text('Dispensing review'), findsOneWidget);
    expect(find.text('BATCH-2025-B04'), findsOneWidget);
    expect(find.text('40 tablets'), findsOneWidget);
    expect(find.text('Back / edit selection'), findsOneWidget);
    expect(find.text('Confirm dispensing'), findsOneWidget);

    await tester.tap(find.text('Back / edit selection'));
    await tester.pumpAndSettle();
    expect(find.text('Stock check & batch selection'), findsOneWidget);
    await tester.ensureVisible(find.text('Back to Dispensing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to Dispensing'));
    await tester.pumpAndSettle();

    // 2. Tablet: no bottom nav + boxed back button
    ResponsiveHelper.debugIsDesktopPlatformOverride = false;
    tester.view.physicalSize = const Size(800, 1024);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Dispensing review'), findsOneWidget);
    expect(find.text('20 tablets'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsOneWidget);

    // 3. Mobile: no bottom nav + boxed back button
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue to review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Dispensing review'), findsOneWidget);
    expect(find.text('Confirm dispensing'), findsOneWidget);
  });

  testWidgets('Confirm dispensing opens DispensingCompletedView across Desktop, Tablet, and Mobile without bottom nav', (tester) async {
    // 1. Desktop
    ResponsiveHelper.debugIsDesktopPlatformOverride = true;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue to review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm dispensing'));
    await tester.pumpAndSettle();

    expect(find.text('Dispensing completed'), findsOneWidget);
    expect(find.text('John Smith · TND-000124'), findsOneWidget);
    expect(find.text('RX-0042'), findsOneWidget);
    expect(find.text('BATCH-2025-A12'), findsOneWidget);
    expect(find.text('Sipho Mokoena'), findsWidgets);
    expect(find.text('Recorded — no delete'), findsOneWidget);
    expect(find.text('Return to queue'), findsOneWidget);
    expect(find.text('View dispensing record'), findsOneWidget);
    expect(find.text('Print medicine label'), findsOneWidget);

    await tester.tap(find.text('Return to queue'));
    await tester.pumpAndSettle();
    expect(find.text('Dispensing queue'), findsOneWidget);
    expect(find.text('1 awaiting dispensing · 3 dispensed'), findsOneWidget);

    // 2. Tablet: no bottom nav + white header back button + Return to queue
    ResponsiveHelper.debugIsDesktopPlatformOverride = false;
    tester.view.physicalSize = const Size(800, 1024);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm dispensing'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Dispensing completed'), findsOneWidget);
    expect(find.text('Print medicine label'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsOneWidget);

    // 3. Mobile: no bottom nav + white header back button + stacked buttons
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light(),
        home: const AppShell(
          route: AppRoutes.dispensing,
          child: DispensingView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppActionsBoxButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check stock'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue to review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm dispensing'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(find.byIcon(AppIcons.chevronLeft), findsOneWidget);
    expect(find.text('Dispensing completed'), findsOneWidget);
    expect(find.text('Print medicine label'), findsOneWidget);
    expect(find.text('Return to queue'), findsOneWidget);
    expect(find.text('View dispensing record'), findsOneWidget);
  });
}
