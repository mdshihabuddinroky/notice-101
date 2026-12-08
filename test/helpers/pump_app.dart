import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/app/app.dart';
import 'package:notice101/app/di/providers.dart';
import 'package:notice101/features/notices/presentation/providers/notice_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

Future<void> pumpApp(
  WidgetTester tester,
  FakeRepository repo, {
  String language = 'en',
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reduceMotion = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.runAsync(EasyLocalization.ensureInitialized);
  EasyLocalization.logger.enableBuildModes = [];
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  }
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });

  await tester.pumpWidget(
    ProviderScope(
      retry: (count, error) => null,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs), noticeRepositoryProvider.overrideWithValue(repo)],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: Locale(language),
        saveLocale: false,
        useOnlyLangCode: true,
        assetLoader: const FileAssetLoader(),
        child: const NoticeApp(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}
