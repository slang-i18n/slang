import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mcp_dart/mcp_dart.dart';

// ignore: implementation_imports
import 'package:slang/src/builder/builder/slang_file_collection_builder.dart';

// ignore: implementation_imports
import 'package:slang/src/builder/builder/translation_map_builder.dart';

// ignore: implementation_imports
import 'package:slang/src/builder/builder/translation_model_list_builder.dart';

// ignore: implementation_imports
import 'package:slang/src/builder/model/i18n_locale.dart';

// ignore: implementation_imports
import 'package:slang/src/builder/utils/map_utils.dart';

// ignore: implementation_imports
import 'package:slang/src/runner/analyze.dart';

// ignore: implementation_imports
import 'package:slang/src/runner/generate.dart';

// ignore: implementation_imports
import 'package:slang/src/runner/wip.dart';
import 'package:slang_mcp/src/tools/add_locale.dart';
import 'package:slang_mcp/src/tools/apply.dart';

const version = '0.2.2';
const notesKey = '@@notes';

void main(List<String> arguments) async {
  if (arguments.isNotEmpty) {
    await _runCli(arguments);
    return;
  }

  // With the stdio transport, stdout is reserved for JSON-RPC messages.
  // Redirect all prints (including those of slang itself) to stderr.
  await runZoned(
    _runServer,
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) => stderr.writeln(line),
    ),
  );
}

Future<void> _runServer() async {
  final server = McpServer(
    Implementation(
      name: 'slang-mcp-server',
      description:
          'The MCP server for slang, the i18n library for Dart/Flutter.',
      version: version,
    ),
    options: McpServerOptions(
      capabilities: ServerCapabilities(
        tools: ServerCapabilitiesTools(),
        resources: ServerCapabilitiesResources(),
        prompts: ServerCapabilitiesPrompts(),
      ),
    ),
  );

  server.registerTool(
    'get-locales',
    description: 'Gets the list of locales in the project',
    callback: (args, extra) async {
      return CallToolResult.fromStructuredContent(await getLocales());
    },
  );

  server.registerTool(
    'get-translations',
    description:
        'Gets the translations of the given locale. Defaults to the base locale if no locale is provided.',
    inputSchema: ToolInputSchema(
      properties: {
        'locale': JsonSchema.string(
          description:
              'Locale identifier (e.g., en, de, fr-CA). Defaults to the base locale.',
        ),
        'path': JsonSchema.string(
          description:
              'Optional dot-separated path to a subset of translations (e.g., "login.button"). Returns all translations if omitted.',
        ),
      },
    ),
    outputSchema: JsonSchema.object(
      description:
          '''A nested map containing the translation keys and their corresponding strings.''',
    ),
    callback: (args, extra) async {
      final locale = args['locale'] as String?;
      final path = args['path'] as String?;
      final result = await getTranslations(locale: locale, path: path);
      // A path may resolve to a leaf (e.g. a string) or a list, which is not
      // a valid structured content map, so wrap it in an object.
      return CallToolResult.fromStructuredContent(
        result is Map<String, dynamic> ? result : {'value': result},
      );
    },
  );

  server.registerTool(
    'get-missing-translations',
    description:
        'Gets the translations existing in base locale but not in secondary locales.',
    inputSchema: ToolInputSchema(
      properties: {
        'locale': JsonSchema.string(
          description:
              'Optional locale identifier (e.g., en, de, fr-CA) to only get missing translations of this locale',
        ),
      },
    ),
    outputSchema: JsonSchema.object(
      description: '''
A map where each key is a locale identifier (e.g., "de", "fr-CA")
and the value is a nested map containing the missing translation keys and their corresponding base locale strings.
The $notesKey entry are just hints and should not be translated''',
    ),
    callback: (args, extra) async {
      return CallToolResult.fromStructuredContent(
          await getMissingTranslationsMap(
        locale: args['locale'] as String?,
      ));
    },
  );

  server.registerTool(
    'get-wip-translations',
    description:
        'Gets the translations found in source code (in base locale) that should be translated',
    callback: (args, extra) async {
      return CallToolResult.fromStructuredContent(await getWipTranslations());
    },
  );

  server.registerTool(
    'apply-wip-translations',
    description: '''
Adds the found translations from source code to the actual translation files.
Note: Running apply-translations with **base locale** is not needed afterwards.''',
    callback: (args, extra) async {
      await applyWipTranslations();
      return CallToolResult.fromContent([
        TextContent(text: 'OK'),
      ]);
    },
  );

  server.registerTool(
    'apply-translations',
    description: '''
Adds translations from the provided map to the actual translation files.
Call get-missing-translations first.''',
    inputSchema: ToolInputSchema(
      properties: {
        'locale': JsonSchema.string(
          description: 'Locale identifier (e.g., en, de, fr-CA)',
        ),
        'translations': JsonSchema.object(
          description:
              'A nested map of translation keys and their corresponding translated strings',
        ),
      },
      required: ['locale', 'translations'],
    ),
    callback: (args, extra) async {
      final locale = args['locale'] as String;
      final translations = args['translations'] as Map<String, dynamic>;

      translations.remove(notesKey);

      await apply(
        locale: I18nLocale.fromString(locale),
        translations: translations,
      );

      return CallToolResult.fromContent([
        TextContent(text: 'OK'),
      ]);
    },
  );

  server.registerTool(
    'add-locale',
    description: 'Adds a new locale with translations from the provided map',
    inputSchema: ToolInputSchema(
      properties: {
        'locale': JsonSchema.string(
          description: 'Locale identifier (e.g., en, de, fr-CA)',
        ),
        'translations': JsonSchema.object(
          description:
              'A nested map of translation keys and their corresponding translated strings',
        ),
      },
      required: ['locale', 'translations'],
    ),
    callback: (args, extra) async {
      final locale = args['locale'] as String;
      final translations = args['translations'] as Map<String, dynamic>;

      await addLocale(
        locale: I18nLocale.fromString(locale),
        translations: translations,
      );

      return CallToolResult.fromContent([
        TextContent(text: 'OK'),
      ]);
    },
  );

  await server.connect(StdioServerTransport());

  print('Running slang_mcp!');
}

Future<Map<String, dynamic>> getLocales() async {
  final fileCollection = SlangFileCollectionBuilder.readFromFileSystem(
    verbose: false,
  );
  return {
    'baseLocale': fileCollection.config.baseLocale.languageTag,
    'locales': {
      ...fileCollection.files.map((f) => f.locale.languageTag),
    }.toList(),
  };
}

Future<dynamic> getTranslations({String? locale, String? path}) async {
  final fileCollection = SlangFileCollectionBuilder.readFromFileSystem(
    verbose: false,
  );
  final translationMap = await TranslationMapBuilder.build(
    fileCollection: fileCollection,
  );
  final targetLocale = locale != null
      ? I18nLocale.fromString(locale)
      : fileCollection.config.baseLocale;
  final translations = translationMap[targetLocale];
  if (translations == null) {
    throw ArgumentError('Locale "${targetLocale.languageTag}" not found.');
  }
  final result = fileCollection.config.namespaces
      ? translations
      : translations.values.first;

  if (path != null) {
    return MapUtils.getValueAtPath(map: result, path: path);
  }

  return result;
}

Future<Map<String, dynamic>> getMissingTranslationsMap({
  String? locale,
}) async {
  final fileCollection = SlangFileCollectionBuilder.readFromFileSystem(
    verbose: false,
  );
  final translationMap = await TranslationMapBuilder.build(
    fileCollection: fileCollection,
  );
  translationMap.prepareForAnalysis(
    baseLocale: fileCollection.config.baseLocale,
  );
  final translationModelList = TranslationModelListBuilder.build(
    fileCollection.config,
    translationMap,
  );
  final baseTranslations =
      findBaseTranslations(fileCollection.config, translationModelList);
  final result = getMissingTranslations(
    baseTranslations: baseTranslations,
    translations: translationModelList,
  );

  if (locale != null) {
    final parsedLocale = I18nLocale.fromString(locale);
    result.removeWhere((key, value) => key != parsedLocale);
  }

  for (final entry in result.entries) {
    final translations = fileCollection.config.namespaces
        ? translationMap[entry.key]!
        : translationMap[entry.key]!.values.first;

    final notes = translations[notesKey];
    if (notes != null) {
      result[entry.key] = {
        notesKey: notes,
        ...entry.value,
      };
    }
  }

  return {
    for (final entry in result.entries) entry.key.languageTag: entry.value,
  };
}

Future<Map<String, dynamic>> getWipTranslations() async {
  return readWipMapFromFileSystem();
}

Future<void> applyWipTranslations() async {
  await runWip(
    fileCollection: SlangFileCollectionBuilder.readFromFileSystem(
      verbose: false,
    ),
    arguments: ['apply'],
  );

  // Generate after applying with new translations
  await generateTranslations(
    fileCollection: SlangFileCollectionBuilder.readFromFileSystem(
      verbose: false,
    ),
  );
}

Future<void> _runCli(List<String> arguments) async {
  final encoder = JsonEncoder.withIndent('  ');
  final Map<String, Future<String?> Function()> commands = {
    '--version': () async {
      return version;
    },
    'get-locales': () async {
      return encoder.convert(await getLocales());
    },
    'get-translations': () async {
      final locale = arguments.length > 1 ? arguments[1] : null;
      final path = arguments.length > 2 ? arguments[2] : null;
      return encoder.convert(await getTranslations(
        locale: locale,
        path: path,
      ));
    },
    'get-missing-translations': () async {
      return encoder.convert(await getMissingTranslationsMap(
        locale: arguments.length > 1 ? arguments[1] : null,
      ));
    },
    'get-wip-translations': () async {
      return encoder.convert(await getWipTranslations());
    },
    'apply-wip-translations': () async {
      await applyWipTranslations();
      return null;
    },
  };

  final command = arguments[0];
  final fn = commands[command];
  if (fn == null) {
    print('Unknown command: $command');
    print('Available commands: ${commands.keys.join(', ')}');
    return;
  }

  final output = await fn();
  if (output != null) {
    print('');
    print(output);
    print('');
  }
  print('Command "$command" executed successfully.');
}
