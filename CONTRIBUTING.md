# Contributing

[English](CONTRIBUTING.md) | [Русский](CONTRIBUTING.ru.md)

Thank you for helping improve Kanningem Switcher. Reports and pull requests in
English or Russian are welcome.

## Before opening an issue

1. Confirm that you are using the latest `main` build.
2. Read the [README](README.md), [Privacy](PRIVACY.md), and current
   [test report](Docs/TEST_REPORT.md).
3. Search existing issues for the same application, word, or failure mode.
4. Remove passwords, private typed text, clipboard contents, tokens, paths, and
   other sensitive data from screenshots and logs.

Security vulnerabilities must be reported privately according to
[SECURITY.md](SECURITY.md).

## Useful bug reports

Include:

- macOS version and Mac architecture;
- affected application name and bundle identifier;
- exact Kanningem Switcher commit;
- source and target input sources;
- minimal non-sensitive example such as `ecnfyjdb → установи`;
- expected and actual result;
- whether Undo worked;
- whether the field was normal, protected, or Accessibility-incompatible.

Never attach real passwords or private messages.

## Development setup

```bash
git clone https://github.com/kanningemai-sudo/kanningem-switcher.git
cd kanningem-switcher
swift test
Scripts/build-app.sh release
```

The app requires Accessibility and Input Monitoring only for live integration
testing. Core tests do not require those permissions.

## Pull requests

Keep pull requests focused and explain:

- the problem and root cause;
- the proposed behavior;
- privacy and security impact;
- tests performed;
- applications verified live, if applicable.

Before submitting:

```bash
swift format lint --strict --recursive Package.swift Sources Tests Scripts
git diff --check
swift test -c release
```

Add regression tests for scoring, layout conversion, buffering, morphology, or
event behavior whenever possible. Do not weaken secure-field fail-closed
behavior to make a compatibility test pass.

User-visible strings must use the typed keys in `SwitcherLocalization`.
Update both English and Russian values and keep the completeness test passing;
do not add language-specific logic to the event-tap or scoring engine.

## Dictionaries and licenses

Every new dictionary or corpus must have:

- a stable source URL and pinned revision;
- a license compatible with redistribution;
- attribution in `THIRD_PARTY_NOTICES.md`;
- a clear boundary from the MIT-licensed application code;
- tests that demonstrate the intended coverage.

Do not copy proprietary dictionaries or data with unclear terms.

## Language synchronization

English files are the canonical GitHub-facing documentation. When changing
user-visible behavior or project policy, update the corresponding `.ru.md`
file in the same pull request. License translations are informational only;
original license texts remain authoritative.
