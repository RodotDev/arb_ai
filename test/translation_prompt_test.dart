import 'package:arb_ai/arb_ai.dart';
import 'package:arb_ai/src/ai/translation_prompt.dart';
import 'package:checks/checks.dart';
import 'package:test/test.dart';

void main() {
  group('TranslationPrompt.keyContext', () {
    test('returns null when there is nothing to say', () {
      check(TranslationPrompt.keyContext()).isNull();
    });

    test('renders description, location and placeholder details', () {
      final context = TranslationPrompt.keyContext(
        description: 'Due date of a task',
        context: 'tasks: Details sheet',
        placeholders: {
          'date': {
            'type': 'DateTime',
            'format': 'yMMMd',
            'description': 'The due date',
            'example': '2026-01-01',
          },
          'name': {'type': 'String'},
        },
      );

      check(context).equals(
        'Description: Due date of a task. '
        'Location in app: tasks > Details sheet. '
        'Placeholders info: '
        '{date} (type: DateTime, format: yMMMd, desc: The due date, example: 2026-01-01); '
        '{name} (type: String);',
      );
    });

    test('renders a location alone', () {
      check(
        TranslationPrompt.keyContext(context: 'homePage'),
      ).equals('Location in app: homePage.');
    });
  });

  group('TranslationPrompt.instructions', () {
    final config = ArbAiConfig.defaults();

    test('includes the file context when given', () {
      check(
        TranslationPrompt.instructions(
          targetLanguage: 'pt',
          config: config,
          fileContext: 'A recipe sharing app',
        ),
      ).contains('App context for all strings: A recipe sharing app.');
    });

    test('asks for the plural placeholder instead of #', () {
      check(
          TranslationPrompt.instructions(targetLanguage: 'fr', config: config),
        )
        ..contains('the plural placeholder exactly as the source does')
        ..contains('Never introduce # in a plural branch')
        ..not((it) => it.contains('with # instead'));
    });

    test('never doubles apostrophes without use-escaping', () {
      check(
          TranslationPrompt.instructions(targetLanguage: 'fr', config: config),
        )
        ..contains("never double them")
        ..not((it) => it.contains("in every message"));
    });

    test('doubles every apostrophe with use-escaping', () {
      check(
          TranslationPrompt.instructions(
            targetLanguage: 'fr',
            config: config.copyWith(useEscaping: true),
          ),
        )
        ..contains("as '' in every message")
        ..not((it) => it.contains('never double them'));
    });

    test('omits the file context line when absent', () {
      check(
        TranslationPrompt.instructions(targetLanguage: 'pt', config: config),
      ).not((it) => it.contains('App context'));
    });
  });

  group('TranslationPrompt glossary', () {
    String prompt(String target, Map<String, Map<String, String>> glossary) =>
        TranslationPrompt.instructions(
          targetLanguage: target,
          config: ArbAiConfig.defaults().copyWith(glossary: glossary),
        );

    String rule(String term, String translation) =>
        '- "$term" must be translated as "$translation"';

    final glossary = {
      'pt': {'owner': 'proprietário', 'plan': 'plano'},
      'pt-pt': {'owner': 'titular', 'photo': 'fotografia'},
    };

    test('merges the regional glossary over the base one', () {
      check(prompt('pt_PT', glossary))
        ..contains(rule('owner', 'titular'))
        ..contains(rule('plan', 'plano'))
        ..contains(rule('photo', 'fotografia'))
        ..not((it) => it.contains(rule('owner', 'proprietário')));
    });

    test('uses the base glossary when there is no regional entry', () {
      check(prompt('pt_BR', glossary))
        ..contains(rule('owner', 'proprietário'))
        ..contains(rule('plan', 'plano'))
        ..not((it) => it.contains('fotografia'));
    });

    test('uses only the base glossary for the base language', () {
      check(prompt('pt', glossary))
        ..contains(rule('owner', 'proprietário'))
        ..not((it) => it.contains('fotografia'));
    });

    test('uses a regional glossary without a base one', () {
      check(
        prompt('es_ES', {
          'ES_es': {'settings': 'ajustes'},
        }),
      ).contains(rule('settings', 'ajustes'));
    });

    test('omits the glossary section without matching terms', () {
      check(
        prompt('fr_FR', glossary),
      ).not((it) => it.contains('glossary mappings'));
    });
  });

  group('TranslationPrompt.languageName', () {
    test('names regional variants explicitly', () {
      check(
        TranslationPrompt.languageName('pt_PT'),
      ).equals('European Portuguese (Portugal)');
      check(
        TranslationPrompt.languageName('es-ES'),
      ).equals('European Spanish (Spain)');
      check(TranslationPrompt.languageName('fr_FR')).equals('French (France)');
      check(TranslationPrompt.languageName('fr_CA')).equals('Canadian French');
      check(
        TranslationPrompt.languageName('en_AU'),
      ).equals('Australian English');
      check(TranslationPrompt.languageName('en_CA')).equals('Canadian English');
    });

    test('falls back to the base name and region code', () {
      check(
        TranslationPrompt.languageName('pt_AO'),
      ).equals('Portuguese (Region: AO)');
    });
  });
}
