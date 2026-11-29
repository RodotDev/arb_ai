/// Configuration model for `arb_ai.yaml` config files.
class ArbAiConfig {
  /// The AI translation provider: 'gemini' (default) or 'anthropic'.
  final String provider;

  /// The environment variable name holding the API key.
  /// Defaults to 'ARB_AI_API_KEY'. When it is not set, the provider's
  /// conventional variable is used (`GEMINI_API_KEY`, `ANTHROPIC_API_KEY`).
  final String apiKeyEnv;

  /// The specific LLM model name to use.
  /// Defaults to 'gemini-3.5-flash'. When parsed from YAML without a model,
  /// each provider falls back to its own default.
  final String model;

  /// An optional custom API base URL.
  final String? baseUrl;

  /// Path to the source ARB template file (typically English).
  /// Defaults to 'lib/l10n/app_en.arb'.
  final String sourceArb;

  /// List of target language codes to translate into (e.g., 'pt', 'pl', 'ar').
  final List<String> targets;

  /// Optional target-language-specific mapping of terms to force specific translations (glossary).
  final Map<String, Map<String, String>> glossary;

  /// Optional list of words/terms that must not be translated.
  final List<String> doNotTranslate;

  /// Optional instruction for translation tone (e.g. 'formal', 'informal').
  final String? tone;

  /// The maximum number of translation keys sent in a single batch to the provider.
  /// Defaults to 100.
  final int batchSize;

  /// Whether Flutter gen-l10n treats single quotes as escaping syntax, read
  /// from `use-escaping` in `l10n.yaml`. Defaults to false, as in gen-l10n.
  final bool useEscaping;

  /// Creates an [ArbAiConfig] configuration instance manually.
  const ArbAiConfig({
    required this.provider,
    required this.apiKeyEnv,
    required this.model,
    this.baseUrl,
    required this.sourceArb,
    required this.targets,
    required this.glossary,
    required this.doNotTranslate,
    this.tone,
    this.batchSize = 100,
    this.useEscaping = false,
  });

  /// Creates a default configuration instance.
  factory ArbAiConfig.defaults() {
    return const ArbAiConfig(
      provider: 'gemini',
      apiKeyEnv: 'ARB_AI_API_KEY',
      model: 'gemini-3.5-flash',
      sourceArb: 'lib/l10n/app_en.arb',
      targets: [],
      glossary: {},
      doNotTranslate: [],
      batchSize: 100,
    );
  }

  /// Copies this configuration with optional overrides.
  ArbAiConfig copyWith({
    String? provider,
    String? apiKeyEnv,
    String? model,
    String? baseUrl,
    String? sourceArb,
    List<String>? targets,
    Map<String, Map<String, String>>? glossary,
    List<String>? doNotTranslate,
    String? tone,
    int? batchSize,
    bool? useEscaping,
  }) {
    return ArbAiConfig(
      provider: provider ?? this.provider,
      apiKeyEnv: apiKeyEnv ?? this.apiKeyEnv,
      model: model ?? this.model,
      baseUrl: baseUrl ?? this.baseUrl,
      sourceArb: sourceArb ?? this.sourceArb,
      targets: targets ?? this.targets,
      glossary: glossary ?? this.glossary,
      doNotTranslate: doNotTranslate ?? this.doNotTranslate,
      tone: tone ?? this.tone,
      batchSize: batchSize ?? this.batchSize,
      useEscaping: useEscaping ?? this.useEscaping,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ArbAiConfig &&
          runtimeType == other.runtimeType &&
          provider == other.provider &&
          apiKeyEnv == other.apiKeyEnv &&
          model == other.model &&
          baseUrl == other.baseUrl &&
          sourceArb == other.sourceArb &&
          _listEquals(targets, other.targets) &&
          _glossaryEquals(glossary, other.glossary) &&
          _listEquals(doNotTranslate, other.doNotTranslate) &&
          tone == other.tone &&
          batchSize == other.batchSize &&
          useEscaping == other.useEscaping;

  @override
  int get hashCode => Object.hash(
    provider,
    apiKeyEnv,
    model,
    baseUrl,
    sourceArb,
    Object.hashAll(targets),
    Object.hashAll(doNotTranslate),
    _hashGlossary(glossary),
    tone,
    batchSize,
    useEscaping,
  );

  static bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _glossaryEquals(
    Map<String, Map<String, String>> a,
    Map<String, Map<String, String>> b,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      final bMap = b[entry.key];
      if (bMap == null || entry.value.length != bMap.length) return false;
      for (final subEntry in entry.value.entries) {
        if (bMap[subEntry.key] != subEntry.value) return false;
      }
    }
    return true;
  }

  static int _hashGlossary(Map<String, Map<String, String>> map) {
    var hash = 0;
    for (final entry in map.entries) {
      var subHash = 0;
      for (final subEntry in entry.value.entries) {
        subHash ^= Object.hash(subEntry.key, subEntry.value);
      }
      hash ^= Object.hash(entry.key, subHash);
    }
    return hash;
  }
}
