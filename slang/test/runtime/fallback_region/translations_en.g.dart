///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element

class Translations with BaseTranslations<AppLocale, Translations> {
  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  Translations(
      {Map<String, Node>? overrides,
      PluralResolver? cardinalResolver,
      PluralResolver? ordinalResolver,
      TranslationMetadata<AppLocale, Translations>? meta})
      : assert(overrides == null,
            'Set "translation_overrides: true" in order to enable this feature.'),
        _meta = meta ??
            TranslationMetadata(
              locale: AppLocale.en,
              overrides: overrides ?? {},
              cardinalResolver: cardinalResolver,
              ordinalResolver: ordinalResolver,
            ) {
    _meta.setFlatMapFunction(_flatMapFunction);
  }

  /// Metadata for the translations of <en>.
  final TranslationMetadata<AppLocale, Translations> _meta;
  @override
  TranslationMetadata<AppLocale, Translations> get $meta => _meta;

  /// Access flat map
  dynamic operator [](String key) => _meta.getTranslation(key);

  late final Translations _root = this; // ignore: unused_field

  Translations $copyWith(
          {TranslationMetadata<AppLocale, Translations>? meta}) =>
      Translations(meta: meta ?? this.$meta);

  // Translations

  /// en: 'Hello'
  String get greet => 'Hello';

  /// en: 'Only in English'
  String get onlyInEn => 'Only in English';

  late final Translations$parent$en parent =
      Translations$parent$en.internal(_root);
}

// Path: parent
class Translations$parent$en {
  Translations$parent$en.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// en: 'I am a child'
  String get child => 'I am a child';

  late final Translations$parent$parent2$en parent2 =
      Translations$parent$parent2$en.internal(_root);
}

// Path: parent.parent2
class Translations$parent$parent2$en {
  Translations$parent$parent2$en.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// en: 'I am a child of parent2'
  String get child2 => 'I am a child of parent2';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
  dynamic _flatMapFunction(String path) {
    return switch (path) {
      'greet' => 'Hello',
      'onlyInEn' => 'Only in English',
      'parent.child' => 'I am a child',
      'parent.parent2.child2' => 'I am a child of parent2',
      _ => null,
    };
  }
}
