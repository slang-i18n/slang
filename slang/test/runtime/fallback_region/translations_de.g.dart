///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsDe extends Translations
    with BaseTranslations<AppLocale, Translations> {
  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  TranslationsDe(
      {Map<String, Node>? overrides,
      PluralResolver? cardinalResolver,
      PluralResolver? ordinalResolver,
      TranslationMetadata<AppLocale, Translations>? meta})
      : assert(overrides == null,
            'Set "translation_overrides: true" in order to enable this feature.'),
        _meta = meta ??
            TranslationMetadata(
              locale: AppLocale.de,
              overrides: overrides ?? {},
              cardinalResolver: cardinalResolver,
              ordinalResolver: ordinalResolver,
            ),
        super(
            cardinalResolver: cardinalResolver,
            ordinalResolver: ordinalResolver) {
    _meta.setFlatMapFunction(_flatMapFunction);
  }

  /// Metadata for the translations of <de>.
  final TranslationMetadata<AppLocale, Translations> _meta;
  @override
  TranslationMetadata<AppLocale, Translations> get $meta => _meta;

  /// Access flat map
  @override
  dynamic operator [](String key) => _meta.getTranslation(key) ?? super[key];

  late final TranslationsDe _root = this; // ignore: unused_field

  @override
  TranslationsDe $copyWith(
          {TranslationMetadata<AppLocale, Translations>? meta}) =>
      TranslationsDe(meta: meta ?? this.$meta);

  // Translations
  @override
  String get greet => 'Hallo';
  @override
  late final Translations$parent$de parent =
      Translations$parent$de.internal(_root);
}

// Path: parent
class Translations$parent$de extends Translations$parent$en {
  Translations$parent$de.internal(TranslationsDe root)
      : this._root = root,
        super.internal(root);

  final TranslationsDe _root; // ignore: unused_field

  // Translations
  @override
  String get child => 'Ich bin ein Kind (DE)';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
  dynamic _flatMapFunction(String path) {
    return switch (path) {
      'greet' => 'Hallo',
      'parent.child' => 'Ich bin ein Kind (DE)',
      _ => null,
    };
  }
}
