# Contributing to StashFlow

## Start a change

- For a bug, use the [issue tracker](https://github.com/Alchemist-Aloha/StashFlow/issues). Include the StashFlow and Stash versions, OS or browser, steps to reproduce, and expected and actual behavior. For connection problems, name the authentication mode but omit credentials.
- For a security vulnerability, follow the [security policy](SECURITY.md) instead of opening a public issue.
- For a change that affects several features or platforms, open an issue first to agree on the behavior. Keep each pull request focused and target `dev` for app changes.
- Use the [source build guide](docs/wiki/Building-from-Source.md) for the Flutter SDK, platform dependencies, and generators. Match the CI Flutter pin when investigating a platform regression.

## Work in the existing layers

Start with the affected feature under [`lib/features/`](lib/features/). Trace a change from the widget or page through its Riverpod provider to the repository. Keep domain models in `domain/`, Stash data access and mapping in `data/`, and state and UI in `presentation/`. Put code in [`lib/core/`](lib/core/) only when multiple features need it. The [product specification](docs/SPECS.md) owns behavior; update the relevant section when that behavior changes.

- Reuse the app's theme, shared widgets, and `context.dimensions` for layout. Check narrow and wide layouts, supported scale extremes, and the input methods the change affects.
- Put visible and spoken UI strings in ARB files. Update the supported locales, preserve placeholders, and [regenerate and check translations](docs/wiki/Building-from-Source.md#localization).
- Regenerate GraphQL, Riverpod, Freezed, serialization, or mock output when its inputs change. Review generated diffs; don't edit generated Dart by hand.

## Open a pull request

Use the [testing guide](docs/TESTING.md) to choose checks. Describe the user-visible change, list the commands and platforms you verified, and call out anything you could not verify. For UI changes, attach screenshots or a recording that shows the affected layout or input method. Remove passwords, API keys, cookies, private server URLs, and personal library content from logs and screenshots.
