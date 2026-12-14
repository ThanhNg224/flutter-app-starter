import 'package:flutter/material.dart';
import 'package:flutter_core_base/core/config/app_config.dart';
import 'package:flutter_core_base/core/config/app_config_controller.dart';
import 'package:flutter_core_base/core/config/app_environment.dart';
import 'package:flutter_core_base/core/config/dev_tools.dart';
import 'package:flutter_core_base/core/errors/failure.dart';
import 'package:flutter_core_base/features/auth/presentation/views/login_screen.dart';
import 'package:flutter_core_base/l10n/app_localizations_en.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../support/widget_harness.dart';

class TestLoginConfig extends AppConfigController {
  @override
  Future<AppConfig> build() async => const AppConfig();

  @override
  Future<Either<Failure, void>> toggleMockSdk(bool enabled) async {
    state = AsyncData(AppConfig(mockSdkEnabled: enabled));
    return const Right(null);
  }
}

void main() {
  final l10n = AppLocalizationsEn();

  for (final environment in Environment.values) {
    testWidgets('login only offers demo recovery in ${environment.name} development mode', (tester) async {
      AppEnvironment.setForTest(environment);
      DevTools.setEnabledForTest(environment == Environment.development);
      addTearDown(() {
        AppEnvironment.setForTest(null);
        DevTools.setEnabledForTest(null);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appConfigControllerProvider.overrideWith(TestLoginConfig.new)],
          child: harness(child: const LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final demoAction = find.text(l10n.enableDemoModeAction);
      final demoHint = find.text(l10n.demoCredentialsHint);
      expect(demoHint, findsNothing);

      if (environment == Environment.development) {
        expect(demoAction, findsOneWidget);
        await tester.tap(demoAction);
        await tester.pumpAndSettle();
        expect(demoHint, findsOneWidget);
      }
      expect(demoAction, findsNothing);
    });
  }
}
