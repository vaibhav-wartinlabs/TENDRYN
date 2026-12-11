import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tendryn/core/constants/dimensions.dart';
import 'package:tendryn/core/responsive/responsive_helper.dart';
import 'package:tendryn/core/theme/app_colors.dart';
import 'package:tendryn/core/theme/app_text_styles.dart';
import 'package:tendryn/core/theme/app_theme.dart';
import 'package:tendryn/widgets/common/app_button.dart';
import 'package:tendryn/widgets/common/app_page_header.dart';
import 'package:tendryn/widgets/common/app_pagination_footer.dart';
import 'package:tendryn/widgets/common/app_search_toolbar.dart';
import 'package:tendryn/widgets/common/status_badge.dart';

Future<void> _pumpScoped(
  WidgetTester tester, {
  required Size size,
  required Widget child,
}) async {
  ResponsiveHelper.debugIsDesktopPlatformOverride = true;
  addTearDown(() => ResponsiveHelper.debugIsDesktopPlatformOverride = null);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(Dimensions.pageMarginMobile),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Shared UI consistency primitives', () {
    testWidgets('AppPageHeader uses Web H1 on desktop/tablet and Mobile H1 stacked on mobile', (tester) async {
      await _pumpScoped(
        tester,
        size: const Size(1280, 900),
        child: AppPageHeader(
          title: 'Billing',
          subtitle: 'Manage invoices and cash up.',
          trailing: AppButton.primary(label: 'Cash Up', onPressed: () {}),
        ),
      );

      final desktopTitle = tester.widget<Text>(find.text('Billing'));
      expect(desktopTitle.style?.fontSize, AppTextStyles.h1.fontSize);
      expect(find.text('Manage invoices and cash up.'), findsOneWidget);
      expect(find.text('Cash Up'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _pumpScoped(
        tester,
        size: const Size(390, 844),
        child: AppPageHeader(
          title: 'Billing',
          subtitle: 'Manage invoices and cash up.',
          trailing: AppButton.primary(label: 'Cash Up', onPressed: () {}),
        ),
      );

      final mobileTitle = tester.widget<Text>(find.text('Billing'));
      expect(mobileTitle.style?.fontSize, AppTextStyles.h1Mobile.fontSize);
      final titleBox = tester.getRect(find.text('Billing'));
      final ctaBox = tester.getRect(find.text('Cash Up'));
      expect(ctaBox.top, greaterThan(titleBox.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppSearchToolbar enforces 48dp touch targets and fires callbacks', (tester) async {
      var query = '';
      var filterTapped = false;

      await _pumpScoped(
        tester,
        size: const Size(900, 900),
        child: AppSearchToolbar(
          hint: 'Search patients',
          onChanged: (value) => query = value,
          showFilter: true,
          onFilterTap: () => filterTapped = true,
        ),
      );

      final filterSize = tester.getSize(find.byType(AppFilterButton));
      expect(filterSize.width, Dimensions.touchTarget);
      expect(filterSize.height, Dimensions.touchTarget);

      await tester.enterText(find.byType(TextField), 'Lerato');
      await tester.tap(find.byType(AppFilterButton));
      await tester.pump();

      expect(query, 'Lerato');
      expect(filterTapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppPaginationFooter adapts between desktop pages and mobile prev/next', (tester) async {
      var selectedPage = 1;

      await _pumpScoped(
        tester,
        size: const Size(1280, 900),
        child: AppPaginationFooter(
          currentPage: 2,
          totalPages: 6,
          rangeLabel: 'Showing 6–10 of 30',
          onPageSelected: (p) => selectedPage = p,
        ),
      );

      expect(find.text('Showing 6–10 of 30'), findsOneWidget);
      await tester.tap(find.text('3'));
      await tester.pump();
      expect(selectedPage, 3);
      expect(tester.takeException(), isNull);

      await _pumpScoped(
        tester,
        size: const Size(390, 844),
        child: AppPaginationFooter(
          currentPage: 1,
          totalPages: 3,
          rangeLabel: 'Page 1 of 3',
          showMobileRange: true,
          onPageSelected: (p) => selectedPage = p,
        ),
      );

      expect(find.text('Page 1 of 3'), findsOneWidget);
      expect(find.text('Previous'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(selectedPage, 2);
      expect(tester.takeException(), isNull);
    });

    test('AppTheme.light centralizes overlay themes and StatusBadge supports lab tones', () {
      final theme = AppTheme.light();
      expect(theme.popupMenuTheme.color, AppColors.backgroundSurface);
      expect(theme.popupMenuTheme.elevation, 6);
      expect(theme.popupMenuTheme.shadowColor, AppColors.shadowMenu);
      expect(theme.bottomSheetTheme.backgroundColor, AppColors.backgroundSurface);

      final modalShape = theme.bottomSheetTheme.shape as RoundedRectangleBorder?;
      expect(modalShape, isNotNull);
      expect(Dimensions.radiusModalTop, 16);

      const tones = BadgeTone.values;
      expect(tones, containsAll([
        BadgeTone.critical,
        BadgeTone.requested,
        BadgeTone.sampleTaken,
        BadgeTone.awaiting,
        BadgeTone.received,
      ]));
    });
  });
}
