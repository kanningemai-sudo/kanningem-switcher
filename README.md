# Kanningem Switcher

Free, open-source, local-only automatic RU ↔ EN keyboard-layout correction for
macOS. It is an early working prototype intended as a transparent alternative
to Punto Switcher.

Examples:

```text
ghbdtn        → привет
руддщ         → hello
Штзге Ыщгксу → Input Source
пзе сдфгву    → gpt claude
```

## What works

- global keyboard observation with a documented Quartz Event Tap;
- deterministic Russian/English QWERTY ↔ ЙЦУКЕН mapping;
- bundled 20k English and Russian frequency tables;
- bundled 146k-entry Russian Hunspell dictionary with suffix morphology for
  cases, numbers, genders, verb persons, tenses, and imperatives;
- protected AI/LLM/development vocabulary;
- persistent user dictionary;
- default and user-managed application exclusions;
- secure-field detection through Accessibility metadata;
- bounded current-word buffer, never a text history;
- synthetic-event marker to prevent recursive correction;
- `⌥⌘Z` undo for the latest correction (15-second window);
- input-source switching after a correction;
- compatibility delivery for Chromium/Electron editors with full clipboard
  snapshot and conditional restoration;
- fully offline runtime with no telemetry, ads, accounts, or subscriptions;
- Apple Silicon build and Swift tests.

## Requirements

- Apple Silicon Mac;
- macOS 14 or newer;
- Xcode 16+ command-line tools for building from source.

## Build

```bash
git clone https://github.com/kanningemai-sudo/kanningem-switcher.git
cd kanningem-switcher
Scripts/build-app.sh release
open dist/KanningemSwitcher.app
```

The build script creates and ad-hoc signs
`dist/KanningemSwitcher.app`. When an Apple Development identity is available
in Keychain, the script uses it so macOS permissions survive rebuilds. Without
one, it falls back to an ad-hoc local signature; no paid account is required.

To build, install into `/Applications`, verify, and launch in one step:

```bash
Scripts/install.sh
```

## First launch

1. Open the menu-bar keyboard icon and choose **Настройки**.
2. In section **Разрешения macOS**, request Accessibility, Input Monitoring,
   and Event Posting.
3. Select `/Applications/KanningemSwitcher.app` if macOS asks which app to
   add, then enable `KanningemSwitcher` in **System Settings →
   Privacy & Security → Accessibility/Input Monitoring** and relaunching it.
4. The status becomes green and says **Автокоррекция активна**.

These permissions are powerful. Read [PRIVACY.md](PRIVACY.md) and
[SECURITY.md](SECURITY.md), inspect the source, and exclude any sensitive app
whose custom text controls do not expose standard Accessibility metadata.

## Usage

Type normally. Correction happens when a word delimiter (space, punctuation,
Return, or Tab) is pressed. The app then switches to the corrected language so
the next word uses the expected layout.

- Undo: `⌥⌘Z` within 15 seconds.
- Pause: menu-bar toggle.
- Add project names in the user dictionary.
- Add a bundle identifier to exclude an application completely.
- Raise the confidence threshold if corrections are too aggressive.

## Tests

```bash
swift test
```

Core tests require no Accessibility permission and cover mapping, scoring,
technical/user dictionaries, Russian inflection recognition, false-positive
guards, and bounded buffering.
Live app compatibility results are recorded in
[Docs/TEST_REPORT.md](Docs/TEST_REPORT.md).

Chromium/Electron editors that reject direct Unicode events use a temporary
local clipboard insertion. The previous clipboard is restored after the paste
unless the user copies something new first. See [PRIVACY.md](PRIVACY.md) for
the exact trade-off.

## Licenses

Code: MIT. Bundled frequency data: CC BY-SA 4.0. Bundled Russian Hunspell
dictionary: BSD-3-Clause. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Roadmap

- per-app confidence profiles;
- signed/notarized community releases;
- opt-in tiny local model for only low-confidence ambiguous cases, never the
  default hot path and never network-backed.
