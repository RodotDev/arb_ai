# Changelog

## [0.4.3] - 2026-11-29

### Fixed

- Translations could show doubled apostrophes (e.g. "You''ve used 80%") in Flutter apps. The prompt told the model to double every apostrophe in a message with a placeholder, but gen-l10n only reads `''` as one apostrophe when `use-escaping` is enabled in `l10n.yaml`. `arb_ai` now reads `use-escaping` from `l10n.yaml`: without it (the gen-l10n default) the model is asked for single apostrophes and a target that adds `''` fails validation; with it, every literal apostrophe must be doubled, in plain messages too.
- ICU validation now reads apostrophes the way gen-l10n does for the configured mode instead of following ICU quoting rules: without `use-escaping` an apostrophe is always literal text, and with it a lone apostrophe is a syntax error.

## [0.4.2] - 2026-11-29

### Added

- Explicit language names for `pt_PT` (European Portuguese), `es_ES` (European Spanish), `fr_FR`, `fr_CA`, `en_AU` and `en_CA`, so the model is told the variant instead of a generic "Portuguese (Region: PT)".

### Fixed

- A regional glossary (e.g. `pt_PT`) replaced the base-language glossary (`pt`) instead of extending it, so every base term was lost for that region. The regional entry is now merged over the base one: the target gets all base terms plus its regional terms, and a regional term wins when both define it. Language keys still match regardless of case and separator (`pt_PT` equals `pt-pt`).
- Plural translations could show a raw `#` (e.g. "up to # people") in Flutter apps, because the prompt asked for `#` and Flutter gen-l10n does not replace it with the number. The prompt now asks for the plural's own placeholder (e.g. `{count}`) as the source writes it, and a target that adds `#` where the source has none fails validation with feedback naming the placeholder, so the retry loop corrects it.

## [0.4.1] - 2026-11-18

### Added

- The resource `context` attribute (e.g. `"@print": {"context": "homePage:Print dialog box"}`) is now sent to the model as the key's location in the app.
- The global `@@context` attribute is now sent to the model as context for every string in the file.
- Generated target files now record `"@@author": "ARB AI"`, as the ARB specification suggests for localized files. Existing files gain it the next time `arb_ai` updates them.
- `ArbKeyMetadata.type`, `ArbKeyMetadata.context` and `ArbFile.context` accessors.

### Changed

- `TranslationProvider.translate` gained the optional named parameters `contexts` and `fileContext`. Custom providers must declare both to compile.
- The per-key prompt now labels the ARB description as `Description:` instead of `Context:`.

### Fixed

- Placeholder `type` and `format` were documented as forwarded to the model but were left out of the prompt.
- A non-string `type` attribute in a key's metadata crashed the run; it is now ignored.

## [0.4.0] - 2026-11-11

### Added

- Anthropic Claude provider (`provider: anthropic`) built on the Messages REST API with structured JSON outputs. Defaults to `claude-sonnet-5-5` and accepts any Claude model ID via `model`.
- Provider registry (`ProviderRegistry`) that selects the provider from the `provider` configuration key, making each provider a self-contained module under `lib/src/ai/providers/`.
- Per-provider default `model` when it is omitted from `arb_ai.yaml`.
- API key fallback to the provider's conventional variable (`GEMINI_API_KEY`, `ANTHROPIC_API_KEY`) when `api_key_env` is not set.
- "Did you mean" suggestions for mistyped provider names (e.g. `claude`).

### Changed

- Extracted the translation prompt, API key lookup, and HTTP retry logic from `GeminiProvider` into shared modules reused by every provider.
- **Breaking**: `provider: openai` is now rejected. It was accepted by the configuration parser but silently translated with Gemini.

### Fixed

- The orchestrator ignored the `provider` configuration key and always used Gemini.
- The missing API key help text always mentioned `ARB_AI_API_KEY` instead of the configured `api_key_env`.
- Invalid `arb_ai.yaml` values were reported as "Error parsing arguments" followed by the CLI usage; they are now reported as a configuration error.
- Fixed translations silently dropping the source's zero branch (e.g. `=0{Your cart is empty}`), which made an empty state render as "0 items". The prompt now asks for it to be kept, and ICU validation fails (and retries) when a source `=0`/`zero` or `=2`/`two` branch has no counterpart in the target.
- Fixed plural branches written for a single number where the category covers several: the prompt now asks for `#` instead of literal digits inside category branches (e.g. `one` also covers 0 in Portuguese and French), and ICU validation rejects an exact-value message in Latvian `zero` or Slovenian `two`.

## [0.3.0] - 2026-09-02

### Added

- Automatic detection and pruning of obsolete/orphan keys from target `.arb` files and local state cache (`.arb_ai_state.json`) when keys are removed from the source ARB template.
- Obsolete/deleted key diagnostics in `--check` and `--dry-run` modes.
- Output sink customization in `Logger` (`outputSink`, `errorSink`) for isolated testing while preserving `const Logger()` compatibility.
- Unit test coverage for `ArbAiCommandRunner.run()` exit codes and usage outputs.

### Changed

- Updated `ArbAiCommandRunner.run()` to return integer exit codes (`0`, `1`, `64`) instead of calling `exit()` directly, enabling integration testing.
- Standardized `Logger` on `stdout.writeln` and `stderr.writeln`.
- Aligned `batch_size` default documentation and example in `example/arb_ai_example.yaml` to `100`.
- Updated GitHub Actions publish workflow to `actions/checkout@v6` for Node 24 runtime alignment.
- Upgraded dependencies: `yaml` to `^3.1.4`, `http` to `^1.6.0`, and `test` to `^1.31.2`, along with 13 transitive dependencies.
- Added `tmp/` and `coverage/` to `.gitignore` and `.pubignore`.

### Fixed

- Fixed target translation files accumulating deleted/obsolete keys indefinitely.
- Fixed `ArbAiConfig` equality and hash code calculation to adhere to Dart's `hashCode` contract (`a == b => a.hashCode == b.hashCode`) using deep collection comparison instead of `.toString()`.

## [0.2.1] - 2026-06-03

### Changed

- Updated default model from `gemini-2.5-flash` to `gemini-3.5-flash` after demonstrating stability in real-world tests.

### Fixed

- Fixed ICU plural syntax warnings caused by overlapping categories (e.g., having both `=1` and `one`) in target translations.
- Added base-language fallback (e.g., `pt` for `pt_BR`) for target locales to enforce CLDR category validations correctly.

## [0.2.0] - 2026-06-03

### Added

- Early "fail-fast" validation for the AI provider API key, ensuring the CLI halts immediately with clear instructions if the key is missing, rather than parsing files and starting the pipeline only to fail midway.
- Auto-formatting (pretty-print) for raw API JSON error responses in the terminal console to improve diagnostic readability.
- Progressive batch saving that writes target `.arb` files and updates the state cache (`.arb_ai_state.json`) immediately after each batch of translations is completed and validated, preventing data loss and maintaining translation integrity.

### Changed

- Updated default model from `gemini-3.5-flash` to `gemini-2.5-flash` for improved availability and stability.
- Increased default batch size from 25 to 100 to optimize API quota consumption.
- Expanded CLDR plural rules validation support to cover more languages: Czech (`cs`), Slovak (`sk`), Romanian (`ro`), Croatian (`hr`), Bosnian (`bs`), Serbian (`sr`), Lithuanian (`lt`), Latvian (`lv`), and Slovenian (`sl`).

### Fixed

- Added translation retry error feedback, passing validation issues from previous attempts back to the LLM context to enable self-correction.
- Implemented smart HTTP 429 rate limit backoff parser that respects the API's `retryDelay` and aborts if it exceeds 120 seconds.
- Added automated retries for transient server errors (`500`, `502`, `503`) and instant fail-fast for fatal API errors (`400`, `401`, `403`).


## [0.1.0] - 2026-05-31

### Added

- Initial release of `arb_ai`.
- Core CLI commands and options support (`--dry-run`, `--check`, `--config`, `--force`, `--clean`).
- Smart Diffing engine with cryptographic `.arb_ai_state.json` hash matching to save translation costs.
- Direct integration with the Gemini Native REST API (utilizing JSON schema constraints, safety flags, and exponential 429 backoff).
- Rigid ICU validation supporting plural forms and CLDR rules across languages (Polish, Arabic, Portuguese, Russian, and more).
- Auto-healing translation retry loop on failing ICU parser outputs.
- Deterministic ARB writer for clean, git-friendly output file styling.
