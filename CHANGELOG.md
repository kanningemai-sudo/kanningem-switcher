# Changelog

[English](CHANGELOG.md) | [Русский](CHANGELOG.ru.md)

All notable project changes are recorded here. Dates use `YYYY-MM-DD`.

## Unreleased

### Added

- switchable System, English, and Russian application interface;
- instant language switching from both the settings window and menu-bar panel;
- persisted language preference and localized runtime status, permissions,
  diagnostics, errors, onboarding, settings, and menu commands;
- localization completeness and dynamic-message tests.

## 2026-07-24

### Added

- first public Apple Silicon prototype;
- global RU ↔ EN correction, input-source switching, and `⌥⌘Z` undo;
- frequency, technical, and user dictionaries;
- 146,269-entry Russian Hunspell morphology dictionary;
- secure-field, application-exclusion, and synthetic-event recursion guards;
- Chromium/Electron clipboard compatibility with conditional restoration;
- English and Russian project documentation and community templates.

### Verified

- live correction in TextEdit, Terminal, Chrome, Claude Desktop, and Codex
  desktop;
- Chrome password-field protection;
- offline runtime with no open network sockets.
