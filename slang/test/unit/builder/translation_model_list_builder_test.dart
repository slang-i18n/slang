import 'package:slang/src/builder/builder/translation_model_list_builder.dart';
import 'package:slang/src/builder/model/enums.dart';
import 'package:slang/src/builder/model/i18n_data.dart';
import 'package:slang/src/builder/model/i18n_locale.dart';
import 'package:slang/src/builder/model/node.dart';
import 'package:slang/src/builder/model/raw_config.dart';
import 'package:slang/src/builder/model/translation_map.dart';
import 'package:slang/src/builder/utils/regex_utils.dart';
import 'package:test/test.dart';

void main() {
  test('Should handle default namespace', () {
    final result = TranslationModelListBuilder.build(
      RawConfig.defaultConfig.copyWith(
        namespaces: true,
      ),
      TranslationMap()
        ..addTranslations(
          locale: I18nLocale(language: 'en'),
          namespace: 'l1',
          translations: {
            'l2': 'Cannot be empty',
          },
        )
        ..addTranslations(
          locale: I18nLocale(language: 'en'),
          namespace: RegexUtils.defaultNamespace,
          translations: {
            'appName': 'TestApp',
          },
        ),
    );

    expect(result.length, 1);

    final data = result.first;
    expect(data.locale, I18nLocale(language: 'en'));
    expect(data.root.entries.length, 2);

    final l1 = data.root.entries;
    expect(l1['appName'], isA<TextNode>());
    expect(l1['l1'], isA<ObjectNode>());
    expect((l1['l1'] as ObjectNode).entries['l2'], isA<TextNode>());
  });

  test('Should handle nested namespaces', () {
    final result = TranslationModelListBuilder.build(
      RawConfig.defaultConfig.copyWith(
        namespaces: true,
      ),
      TranslationMap()
        ..addTranslations(
          locale: I18nLocale(language: 'en'),
          namespace: 'l1.l2.l3',
          translations: {
            'title': 'Deep Title',
          },
        )
        ..addTranslations(
          locale: I18nLocale(language: 'en'),
          namespace: 'l1.l2b',
          translations: {
            'title': 'Third Title',
          },
        )
        ..addTranslations(
          locale: I18nLocale(language: 'en'),
          namespace: RegexUtils.defaultNamespace,
          translations: {
            'appName': 'TestApp',
          },
        ),
    );

    expect(result.length, 1);

    final data = result.first;
    expect(data.locale, I18nLocale(language: 'en'));
    expect(data.root.entries.length, 2);

    final l1 = data.root.entries;
    expect(l1['appName'], isA<TextNode>());
    expect(l1['l1'], isA<ObjectNode>());

    final l2 = (l1['l1'] as ObjectNode).entries;
    expect(l2.length, 2);
    expect(l2['l2b'], isA<ObjectNode>());
    expect(l2['l2'], isA<ObjectNode>());
    expect((l2['l2b'] as ObjectNode).entries['title'], isA<TextNode>());

    final l3 = (l2['l2'] as ObjectNode).entries;
    expect(l3['l3'], isA<ObjectNode>());
    expect((l3['l3'] as ObjectNode).entries['title'], isA<TextNode>());
  });

  test('Should fill a region map from its parent locale', () {
    final result = TranslationModelListBuilder.build(
      RawConfig.defaultConfig,
      TranslationMap()
        ..addTranslations(
          locale: I18nLocale(language: 'en'),
          translations: {
            'games(map, fallback)': {
              'chess': 'Chess',
              'checkers': 'Checkers',
            },
          },
        )
        ..addTranslations(
          locale: I18nLocale(language: 'de'),
          translations: {
            'games(map, fallback)': {
              'chess': 'Schach',
              'checkers': 'Dame',
            },
          },
        )
        ..addTranslations(
          locale: I18nLocale(language: 'de', country: 'AT'),
          translations: {
            'games(map, fallback)': {
              'chess': 'Schach AT',
            },
          },
        ),
    );

    final deAt = result.firstWhere(
      (data) => data.locale == I18nLocale(language: 'de', country: 'AT'),
    );
    final games = deAt.root.entries['games'] as ObjectNode;
    expect((games.entries['chess'] as StringTextNode).content, 'Schach AT');
    expect((games.entries['checkers'] as StringTextNode).content, 'Dame');
  });

  test('Should fill a region context from its parent locale', () {
    final result = TranslationModelListBuilder.build(
      RawConfig.defaultConfig.copyWith(
        fallbackStrategy: FallbackStrategy.baseLocale,
      ),
      TranslationMap()
        ..addTranslations(
          locale: I18nLocale(language: 'en'),
          translations: {
            'greet(context=Gender)': {
              'male': 'Hello Sir',
              'female': 'Hello Madam',
            },
          },
        )
        ..addTranslations(
          locale: I18nLocale(language: 'de'),
          translations: {
            'greet(context=Gender)': {
              'male': 'Hallo Herr',
              'female': 'Hallo Frau',
            },
          },
        )
        ..addTranslations(
          locale: I18nLocale(language: 'de', country: 'AT'),
          translations: {
            'greet(context=Gender)': {
              'male': 'Servus Herr',
            },
          },
        ),
    );

    final deAt = result.firstWhere(
      (data) => data.locale == I18nLocale(language: 'de', country: 'AT'),
    );
    final greet = deAt.root.entries['greet'] as ContextNode;
    expect((greet.entries['male'] as StringTextNode).content, 'Servus Herr');
    expect((greet.entries['female'] as StringTextNode).content, 'Hallo Frau');
  });

  group('Region extensions', () {
    TranslationMap buildMap({bool withParent = true}) => TranslationMap()
      ..addTranslations(
        locale: I18nLocale(language: 'en'),
        translations: {
          'games(map, fallback)': {'chess': 'Chess', 'checkers': 'Checkers'},
          'gender(context=Gender)': {'male': 'He', 'female': 'She'},
        },
      )
      ..addTranslations(
        locale: I18nLocale(language: withParent ? 'de' : 'fr'),
        translations: {
          'games(map, fallback)': {'chess': 'Schach', 'checkers': 'Dame'},
          'gender(context=Gender)': {'male': 'Er', 'female': 'Sie'},
        },
      )
      ..addTranslations(
        locale: I18nLocale(language: 'de', country: 'AT'),
        translations: {
          'games(map, fallback)': {'chess': 'Schach AT'},
          'gender(context=Gender)': {'male': 'Er AT'},
        },
      );

    I18nData regionData(List<I18nData> result) =>
        result.firstWhere((d) => d.locale.country == 'AT');

    Map<String, String> games(I18nData data) => {
          for (final e
              in (data.root.entries['games'] as ObjectNode).entries.entries)
            e.key: (e.value as StringTextNode).raw,
        };

    Map<String, String> gender(I18nData data) => {
          for (final e
              in (data.root.entries['gender'] as ContextNode).entries.entries)
            e.key: (e.value as StringTextNode).raw,
        };

    for (final strategy in FallbackStrategy.values) {
      test('Should fill map with fallback from parent locale ($strategy)', () {
        final result = TranslationModelListBuilder.build(
          RawConfig.defaultConfig.copyWith(fallbackStrategy: strategy),
          buildMap(),
        );

        expect(games(regionData(result)), {
          'chess': 'Schach AT',
          'checkers': 'Dame',
        });
      });

      test('Should fill context from parent locale ($strategy)', () {
        final result = TranslationModelListBuilder.build(
          RawConfig.defaultConfig.copyWith(fallbackStrategy: strategy),
          buildMap(),
        );

        expect(gender(regionData(result)), {'male': 'Er AT', 'female': 'Sie'});
      });
    }

    test('Should fill from base locale if parent locale does not exist', () {
      final result = TranslationModelListBuilder.build(
        RawConfig.defaultConfig.copyWith(
          fallbackStrategy: FallbackStrategy.baseLocale,
        ),
        buildMap(withParent: false),
      );

      final data = regionData(result);
      expect(games(data), {'chess': 'Schach AT', 'checkers': 'Checkers'});
      expect(gender(data), {'male': 'Er AT', 'female': 'She'});
    });

    test('Should not fill context of language locale with strategy none', () {
      final result = TranslationModelListBuilder.build(
        RawConfig.defaultConfig.copyWith(
          fallbackStrategy: FallbackStrategy.none,
        ),
        TranslationMap()
          ..addTranslations(
            locale: I18nLocale(language: 'en'),
            translations: {
              'gender(context=Gender)': {'male': 'He', 'female': 'She'},
            },
          )
          ..addTranslations(
            locale: I18nLocale(language: 'de'),
            translations: {
              'gender(context=Gender)': {'male': 'Er'},
            },
          ),
      );

      final data = result.firstWhere((d) => d.locale.language == 'de');
      expect(gender(data), {'male': 'Er'});
    });
  });
}
