import 'package:slang/src/builder/builder/raw_config_builder.dart';
import 'package:slang/src/builder/decoder/json_decoder.dart';
import 'package:slang/src/builder/generator_facade.dart';
import 'package:slang/src/builder/model/build_result.dart';
import 'package:slang/src/builder/model/enums.dart';
import 'package:slang/src/builder/model/format_config.dart';
import 'package:slang/src/builder/model/i18n_locale.dart';
import 'package:slang/src/builder/model/obfuscation_config.dart';
import 'package:slang/src/builder/model/raw_config.dart';
import 'package:slang/src/builder/model/translation_map.dart';
import 'package:slang/src/builder/utils/file_utils.dart';
import 'package:slang/src/builder/utils/path_utils.dart';
import 'package:slang/src/runner/utils/format.dart';

import '../util/resources_utils.dart';

/// To run this:
/// -> dart test/integration/update.dart
///
/// Generates expected integration results
/// Using JSON files only.
void main() {
  print('Generate integration test results...');
  print('');

  final en = loadResource('main/json_en.json');
  final de = loadResource('main/json_de.json');
  final simple = loadResource('main/json_simple.json');
  final fallbackEn = loadResource('main/fallback_en.json');
  final fallbackDe = loadResource('main/fallback_de.json');
  final fallbackRegionEn = loadResource('main/fallback_region_en.json');
  final fallbackRegionDe = loadResource('main/fallback_region_de.json');
  final fallbackRegionDeDe = loadResource('main/fallback_region_de_de.json');
  final buildConfig =
      RawConfigBuilder.fromYaml(loadResource('main/build_config.yaml'))!;
  generateMainIntegration(buildConfig, en, de);
  generateNoFlutter(buildConfig, simple);
  generateNoLocaleHandling(buildConfig, simple);
  generateTranslationOverrides(buildConfig, en, de);
  generateFallbackBaseLocale(buildConfig, en, de);
  generateFallbackBaseLocaleSpecial(buildConfig, fallbackEn, fallbackDe);
  generateFallbackRegion(
    buildConfig,
    fallbackRegionEn,
    fallbackRegionDe,
    fallbackRegionDeDe,
  );
  generateFallbackRegionRuntime(
    fallbackRegionEn,
    fallbackRegionDe,
    fallbackRegionDeDe,
  );
  generateObfuscation(buildConfig, en, de);
  generateRichText();

  print('');
}

BuildResult _generate({
  required RawConfig rawConfig,
  required String baseName,
  required TranslationMap translationMap,
}) {
  return GeneratorFacade.generate(
    rawConfig: rawConfig,
    translationMap: translationMap,
    inputDirectoryHint: 'fake/path/integration',
  );
}

void generateMainIntegration(
  RawConfig buildConfig,
  String en,
  String de,
) {
  final result = _generate(
    rawConfig: buildConfig,
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de'),
        translations: JsonDecoder().decode(de),
      ),
  );

  _write(
    path: 'main/_expected_main',
    content: result.main,
  );

  _write(
    path: 'main/_expected_en',
    content: result.translations[I18nLocale.fromString('en')]!,
  );

  _write(
    path: 'main/_expected_de',
    content: result.translations[I18nLocale.fromString('de')]!,
  );
}

void generateNoFlutter(RawConfig buildConfig, String simple) {
  final result = _generate(
    rawConfig: buildConfig.copyWith(flutterIntegration: false),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(simple),
      ),
  );

  _write(
    path: 'main/_expected_no_flutter',
    content: result.main,
  );
}

void generateNoLocaleHandling(RawConfig buildConfig, String simple) {
  final result = _generate(
    rawConfig: buildConfig.copyWith(
      localeHandling: false,
      translationClassVisibility: CodeVisibility.public,
    ),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(simple),
      ),
  );

  _write(
    path: 'main/_expected_no_locale_handling',
    content: result.main,
  );
}

void generateTranslationOverrides(RawConfig buildConfig, String en, String de) {
  final result = _generate(
    rawConfig: buildConfig.copyWith(translationOverrides: true),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de'),
        translations: JsonDecoder().decode(de),
      ),
  );

  _write(
    path: 'main/_expected_translation_overrides_main',
    content: result.main,
  );

  _write(
    path: 'main/_expected_translation_overrides_en',
    content: result.translations[I18nLocale.fromString('en')]!,
  );

  _write(
    path: 'main/_expected_translation_overrides_de',
    content: result.translations[I18nLocale.fromString('de')]!,
  );
}

void generateFallbackBaseLocale(RawConfig buildConfig, String en, String de) {
  final result = _generate(
    rawConfig: buildConfig.copyWith(
      fallbackStrategy: FallbackStrategy.baseLocale,
    ),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de'),
        translations: JsonDecoder().decode(de),
      ),
  );

  _write(
    path: 'main/_expected_fallback_base_locale_main',
    content: result.main,
  );

  _write(
    path: 'main/_expected_fallback_base_locale_en',
    content: result.translations[I18nLocale.fromString('en')]!,
  );

  _write(
    path: 'main/_expected_fallback_base_locale_de',
    content: result.translations[I18nLocale.fromString('de')]!,
  );
}

void generateFallbackBaseLocaleSpecial(
  RawConfig buildConfig,
  String en,
  String de,
) {
  final result = _generate(
    rawConfig: buildConfig.copyWith(
      fallbackStrategy: FallbackStrategy.baseLocale,
    ),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de'),
        translations: JsonDecoder().decode(de),
      ),
  );

  _write(
    path: 'main/_expected_fallback_base_locale_special_main',
    content: result.main,
  );

  _write(
    path: 'main/_expected_fallback_base_locale_special_en',
    content: result.translations[I18nLocale.fromString('en')]!,
  );

  _write(
    path: 'main/_expected_fallback_base_locale_special_de',
    content: result.translations[I18nLocale.fromString('de')]!,
  );
}

void generateFallbackRegion(
  RawConfig buildConfig,
  String en,
  String de,
  String deDe,
) {
  final result = _generate(
    rawConfig: buildConfig.copyWith(
      fallbackStrategy: FallbackStrategy.baseLocale,
    ),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de'),
        translations: JsonDecoder().decode(de),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de-DE'),
        translations: JsonDecoder().decode(deDe),
      ),
  );

  _write(
    path: 'main/_expected_fallback_region_main',
    content: result.main,
  );

  _write(
    path: 'main/_expected_fallback_region_en',
    content: result.translations[I18nLocale.fromString('en')]!,
  );

  _write(
    path: 'main/_expected_fallback_region_de',
    content: result.translations[I18nLocale.fromString('de')]!,
  );

  _write(
    path: 'main/_expected_fallback_region_de_de',
    content: result.translations[I18nLocale.fromString('de-DE')]!,
  );
}

void generateObfuscation(RawConfig buildConfig, String en, String de) {
  final result = _generate(
    rawConfig: buildConfig.copyWith(
      obfuscation: ObfuscationConfig.fromSecretString(
        enabled: true,
        secret: 'abc',
      ),
    ),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de'),
        translations: JsonDecoder().decode(de),
      ),
  );

  _write(
    path: 'main/_expected_obfuscation_main',
    content: result.main,
  );

  _write(
    path: 'main/_expected_obfuscation_en',
    content: result.translations[I18nLocale.fromString('en')]!,
  );

  _write(
    path: 'main/_expected_obfuscation_de',
    content: result.translations[I18nLocale.fromString('de')]!,
  );
}

void generateRichText() {
  final en = loadResource('main/json_rich_text.json');
  final result = _generate(
    rawConfig: RawConfig.defaultConfig.copyWith(
      renderTimestamp: false,
    ),
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      ),
  );

  _write(
    path: 'main/_expected_rich_text',
    content: result.translations.values.first,
  );
}

/// Generates an importable (pure Dart) version of the region fallback setup.
/// The result is executed at runtime in test/runtime/fallback_region_runtime_test.dart
void generateFallbackRegionRuntime(String en, String de, String deDe) {
  final result = _generate(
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
    baseName: 'translations',
    translationMap: TranslationMap()
      ..addTranslations(
        locale: I18nLocale.fromString('en'),
        translations: JsonDecoder().decode(en),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de'),
        translations: JsonDecoder().decode(de),
      )
      ..addTranslations(
        locale: I18nLocale.fromString('de-DE'),
        translations: JsonDecoder().decode(deDe),
      ),
  );

  _writeRuntime(
      path: 'fallback_region/translations.g.dart', content: result.main);
  for (final entry in result.translations.entries) {
    _writeRuntime(
      path: BuildResultPaths.localePath(
        outputPath: 'fallback_region/translations.g.dart',
        locale: entry.key,
      ),
      content: entry.value,
    );
  }

  // The generator itself does not format
  runDartFormat(dir: 'test/runtime/fallback_region', width: 80);
}

void _writeRuntime({
  required String path,
  required String content,
}) {
  final finalPath = 'test/runtime/$path';
  print(' -> $finalPath');
  FileUtils.writeFile(path: finalPath, content: content);
}

void _write({
  required String path,
  required String content,
}) {
  final finalPath = 'test/integration/resources/$path.output';
  print(' -> $finalPath');
  FileUtils.writeFile(path: finalPath, content: content);
}
