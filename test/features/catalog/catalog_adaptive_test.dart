import 'package:flutter/material.dart';
import 'package:flutter_core_base/core/theme/app_spacing.dart';
import 'package:flutter_core_base/features/catalog/presentation/catalog_screen.dart';
import 'package:flutter_core_base/features/catalog/presentation/widgets/feature_card.dart';
import 'package:flutter_core_base/l10n/app_localizations_vi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/widget_harness.dart';

void main() {
  for (final width in [320.0, 1024.0]) {
    testWidgets('Vietnamese catalog fits and preserves its width limit at ${width.toInt()}dp', (tester) async {
      tester.view
        ..physicalSize = Size(width, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: harness(
            locale: const Locale('vi'),
            textScaler: TextScaler.linear(2),
            reduceMotion: true,
            child: const CatalogScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      final firstCard = find.byType(FeatureCard).first;
      expect(find.text(AppLocalizationsVi().catalogPostsTitle), findsOneWidget);
      expect(tester.getSize(firstCard).width, lessThanOrEqualTo(AppSpacing.maxContentWidth));
      expect(tester.takeException(), isNull);
    });
  }
}
