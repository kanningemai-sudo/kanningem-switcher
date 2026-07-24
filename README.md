# Kanningem Switcher

[English](README.md) | [Русский](README.ru.md)

Free, open-source, local-only automatic RU ↔ EN keyboard-layout correction for
macOS. Kanningem Switcher is a transparent, privacy-first alternative to Punto
Switcher.

> [!IMPORTANT]
> This is an early working prototype. There is no notarized public release yet;
> install it from source and review the requested macOS permissions before use.

```text
ghbdtn        → привет
руддщ         → hello
Штзге Ыщгксу → Input Source
ecnfyjdb      → установи
пзе сдфгву    → gpt claude
```

## Highlights

- global keyboard observation through a documented Quartz Event Tap;
- deterministic QWERTY ↔ ЙЦУКЕН conversion;
- 20,000-entry English and Russian frequency tables;
- 146,269-entry Russian Hunspell dictionary with cases, numbers, genders,
  verb persons, tenses, and imperatives;
- protected AI, LLM, and development vocabulary;
- persistent local user dictionary and application exclusions;
- secure-field protection through Accessibility metadata and Secure Event
  Input;
- bounded 64-character current-word buffer—never a text history;
- recursion protection for generated keyboard events;
- `⌥⌘Z` undo during the 15-second window;
- automatic input-source switching after a correction;
- Chromium/Electron compatibility with conditional clipboard restoration;
- no network code, telemetry, ads, accounts, or subscriptions;
- switchable System, English, and Russian interface without a restart;
- native Apple Silicon build with a Swift test suite.

## Requirements

- Apple Silicon Mac;
- macOS 14 or newer;
- Xcode 16 or newer command-line tools for building from source.

Intel Macs and older macOS versions are not currently supported or tested.

## Install from source

```bash
git clone https://github.com/kanningemai-sudo/kanningem-switcher.git
cd kanningem-switcher
Scripts/install.sh
```

The installer builds an arm64 release, creates
`dist/KanningemSwitcher.app`, signs it, copies it to `/Applications`, verifies
the signature, and launches it.

When an Apple Development identity is available in Keychain, the build uses it
so macOS permissions survive rebuilds. Otherwise it falls back to an ad-hoc
local signature. A paid Apple Developer account is not required for a local
build.

To build without installing:

```bash
Scripts/build-app.sh release
open dist/KanningemSwitcher.app
```

## First launch

1. Open the keyboard icon in the menu bar and choose **Settings…**. The
   interface follows macOS by default; use **Interface language** in the menu
   or settings window to select English or Russian immediately.
2. In **macOS permissions**, request Accessibility, Input Monitoring, and Event
   Posting.
3. If macOS opens a file picker, select
   `/Applications/KanningemSwitcher.app`.
4. Enable `KanningemSwitcher` in **System Settings → Privacy & Security →
   Accessibility** and **Input Monitoring**.
5. Relaunch the app if macOS requests it. The status should become green and
   display **Autocorrection is active**.

These permissions are powerful. Read [Privacy](PRIVACY.md) and
[Security](SECURITY.md), inspect the source, and exclude sensitive apps whose
custom controls do not expose standard Accessibility metadata.

## Usage

Type normally. A correction is evaluated when you press a word delimiter:
space, punctuation, Return, or Tab. After a correction, the app selects the
target input source for the next word.

- Undo: `⌥⌘Z` within 15 seconds.
- Pause: use the menu-bar toggle.
- Add project names and specialist terms to the user dictionary.
- Add a bundle identifier to exclude an application completely.
- Raise the confidence threshold if corrections are too aggressive.
- Select **System**, **English**, or **Russian** from the menu-bar panel or the
  settings header. The choice is applied immediately and remembered.

## Verified compatibility

| Application | Result | Delivery |
|---|---:|---|
| TextEdit | Pass | Unicode events |
| Terminal | Pass | Unicode events |
| Google Chrome | Pass | Temporary clipboard |
| Chrome password field | Pass, no correction | Protected |
| Claude Desktop | Pass | Temporary clipboard |
| Codex desktop | Pass | Temporary clipboard |
| Notes | Not tested | — |

The complete evidence and limitations are in the
[test report](Docs/TEST_REPORT.md).

## Privacy model

The correction engine is deterministic and completely offline. It stores only
explicit settings and user-dictionary entries. Typed words are not logged or
persisted. A tiny local model is only a possible future opt-in ambiguity
resolver; no model is bundled or loaded today.

Some Chromium/Electron editors reject direct Unicode events. For those apps,
the corrected word briefly passes through the local clipboard. The previous
clipboard snapshot is restored after about 0.5 seconds unless the user copied
something newer. See [Privacy](PRIVACY.md) for the exact boundary.

## Development

Run the core tests:

```bash
swift test
```

Run the release checks used for the current prototype:

```bash
swift format lint --strict --recursive Package.swift Sources Tests Scripts
git diff --check
swift test -c release
Scripts/build-app.sh release
```

## Documentation

| Document | English | Русский |
|---|---|---|
| Privacy | [PRIVACY.md](PRIVACY.md) | [PRIVACY.ru.md](PRIVACY.ru.md) |
| Security | [SECURITY.md](SECURITY.md) | [SECURITY.ru.md](SECURITY.ru.md) |
| Architecture | [Docs/ARCHITECTURE.md](Docs/ARCHITECTURE.md) | [Docs/ARCHITECTURE.ru.md](Docs/ARCHITECTURE.ru.md) |
| API and dictionary recon | [Docs/RECON.md](Docs/RECON.md) | [Docs/RECON.ru.md](Docs/RECON.ru.md) |
| Test report | [Docs/TEST_REPORT.md](Docs/TEST_REPORT.md) | [Docs/TEST_REPORT.ru.md](Docs/TEST_REPORT.ru.md) |
| Changelog | [CHANGELOG.md](CHANGELOG.md) | [CHANGELOG.ru.md](CHANGELOG.ru.md) |
| Contributing | [CONTRIBUTING.md](CONTRIBUTING.md) | [CONTRIBUTING.ru.md](CONTRIBUTING.ru.md) |
| Code of Conduct | [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | [CODE_OF_CONDUCT.ru.md](CODE_OF_CONDUCT.ru.md) |
| Third-party notices | [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) | [THIRD_PARTY_NOTICES.ru.md](THIRD_PARTY_NOTICES.ru.md) |

## Contributing

Bug reports, compatibility results, dictionary improvements, and focused pull
requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before
opening an issue or pull request. Security reports must follow
[SECURITY.md](SECURITY.md), not a public issue.

## Licenses

- application code: [MIT](LICENSE);
- bundled frequency data: CC BY-SA 4.0;
- bundled Russian Hunspell dictionary: BSD-3-Clause.

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for pinned sources and
attribution. Translations are provided for convenience; original English
license texts remain authoritative.

## Roadmap

- per-application confidence profiles;
- signed and notarized community releases;
- broader live compatibility coverage;
- optional tiny local ambiguity model with strict memory and timeout limits,
  never in the default hot path and never network-backed.
