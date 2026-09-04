import 'dart:io';

import 'package:slang/src/builder/decoder/json_decoder.dart';
import 'package:slang/src/builder/generator_facade.dart';
import 'package:slang/src/builder/model/enums.dart';
import 'package:slang/src/builder/model/format_config.dart';
import 'package:slang/src/builder/model/i18n_locale.dart';
import 'package:slang/src/builder/model/raw_config.dart';
import 'package:slang/src/builder/model/translation_map.dart';
import 'package:slang/src/builder/utils/path_utils.dart';
import 'package:slang/src/runner/utils/format.dart';
import 'package:test/test.dart';

import '../util/resources_utils.dart';
import '../util/setup.dart';
import 'fallback_region/translations.g.dart';

/// Executes the generated code of the region fallback setup.
///
/// en.json    -> base locale
/// de.json    -> falls back to en (fallback_strategy: base_locale)
/// de-DE.json -> falls back to de (always), which falls back to en
///
/// The generated files in test/runtime/fallback_region are created by
/// test/integration/update.dart and must be kept in sync.
void main() {
  setUpAll(() {
    runSetupAll();
  });

  test('generated runtime files are up to date', () {
    final result = GeneratorFacade.generate(
      rawConfig: RawConfig.defaultConfig.copyWith(
        flutterIntegration: false,
        fallbackStrategy: FallbackStrategy.baseLocale,
        outputFileName: 'translations.g.dart',
        renderTimestamp: false,
        format: FormatConfig(
          enabled: true,
          width: 80,
        ),
      ),
      translationMap: TranslationMap()
        ..addTranslations(
          locale: I18nLocale.fromString('en'),
          translations: JsonDecoder()
              .decode(loadResource('main/fallback_region_en.json')),
        )
        ..addTranslations(
          locale: I18nLocale.fromString('de'),
          translations: JsonDecoder()
              .decode(loadResource('main/fallback_region_de.json')),
        )
        ..addTranslations(
          locale: I18nLocale.fromString('de-DE'),
          translations: JsonDecoder()
              .decode(loadResource('main/fallback_region_de_de.json')),
        ),
      inputDirectoryHint: 'fake/path/integration',
    );

    const mainPath = 'fallback_region/translations.g.dart';
    final formatted = _format({
      mainPath: result.main,
      for (final entry in result.translations.entries)
        BuildResultPaths.localePath(
          outputPath: mainPath,
          locale: entry.key,
        ): entry.value,
    });

    for (final entry in formatted.entries) {
      expect(
        _loadRuntimeFile(entry.key),
        entry.value,
        reason: 'Run "dart test/integration/update.dart" to update',
      );
    }
  });

  group('flat map', () {
    late Translations en;
    late Translations de;
    late Translations deDe;

    setUpAll(() async {
      en = await AppLocale.en.build();
      de = await AppLocale.de.build();
      deDe = await AppLocale.deDe.build();
    });

    test('base locale', () {
      expect(en['greet'], 'Hello');
      expect(en['onlyInEn'], 'Only in English');
      expect(en['parent.child'], 'I am a child');
      expect(en['parent.parent2.child2'], 'I am a child of parent2');
      expect(en['unknown'], isNull);
    });

    test('language locale falls back to base locale', () {
      expect(de['greet'], 'Hallo');
      expect(de['onlyInEn'], 'Only in English');
      expect(de['parent.child'], 'Ich bin ein Kind (DE)');
      expect(de['parent.parent2.child2'], 'I am a child of parent2');
      expect(de['unknown'], isNull);
    });

    test('region locale falls back to language locale, then base locale', () {
      // own key
      expect(deDe['parent.child'], 'Ich bin ein Kind (de-DE)');
      expect(deDe['parent.parent2.child2'],
          'Ich bin ein Kind von parent2 (de-DE)');

      // inherited from de
      expect(deDe['greet'], 'Hallo');

      // inherited from en (absent in de-DE and de)
      expect(deDe['onlyInEn'], 'Only in English');

      expect(deDe['unknown'], isNull);
    });

    test('flat map matches typed getters', () {
      for (final t in [en, de, deDe]) {
        expect(t['greet'], t.greet);
        expect(t['onlyInEn'], t.onlyInEn);
        expect(t['parent.child'], t.parent.child);
        expect(t['parent.parent2.child2'], t.parent.parent2.child2);
      }
    });

    test('metadata only contains the own flat map', () {
      expect(deDe.$meta.locale, AppLocale.deDe);
      expect(deDe.$meta.getTranslation('parent.child'),
          'Ich bin ein Kind (de-DE)');
      expect(deDe.$meta.getTranslation('greet'), isNull);
      expect(deDe.$meta.getTranslation('onlyInEn'), isNull);

      expect(de.$meta.locale, AppLocale.de);
      expect(de.$meta.getTranslation('greet'), 'Hallo');
      expect(de.$meta.getTranslation('onlyInEn'), isNull);
    });

    test('copyWith keeps the fallback chain', () {
      final copy = deDe.$copyWith();
      expect(copy.$meta.locale, AppLocale.deDe);
      expect(copy['greet'], 'Hallo');
      expect(copy['onlyInEn'], 'Only in English');
    });
  });
}

String get _testDir {
  final current = Directory.current.path.replaceAll('\\', '/');
  return current.endsWith('test') ? current : '$current/test';
}

String _loadRuntimeFile(String path) {
  return File('$_testDir/runtime/$path').readAsStringSync();
}

/// The generator does not format its output (the CLI runs dart format
/// afterwards, see update.dart). Mirror that here so the comparison
/// against the committed files is done on formatted code.
///
/// The temporary directory lives inside this package so that dart format
/// picks up the same language version (and therefore the same style)
/// from pubspec.yaml as it does for the committed files.
Map<String, String> _format(Map<String, String> files) {
  final tempDir = Directory('$_testDir/runtime').createTempSync('.tmp_format_');
  try {
    for (final entry in files.entries) {
      File('${tempDir.path}/${entry.key}')
        ..createSync(recursive: true)
        ..writeAsStringSync(entry.value);
    }
    runDartFormat(dir: tempDir.path, width: 80);
    return {
      for (final key in files.keys)
        key: File('${tempDir.path}/$key').readAsStringSync(),
    };
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}
