# Architecture

[English](ARCHITECTURE.md) | [Русский](ARCHITECTURE.ru.md)

```text
documented CGEvent Tap
        │
        ├── excluded app? ──────────────── drop buffer, pass through
        ├── protected focused control? ─── drop buffer, pass through
        └── physical keyDown
                 │
          bounded WordBuffer (64)
                 │ delimiter
                 ▼
        deterministic RU ↔ EN map
                 │
        frequency + RU morphology
        + technical + user score
                 │ confidence threshold
                 ▼
        suppress delimiter event
        delete original word
        native: post Unicode replacement + delimiter
        Chromium/Electron: temporary clipboard paste
        mark synthetic events + reject own source PID
        select target TIS input source
```

## Trust boundaries

- Event Tap: only documented CoreGraphics APIs.
- Focus safety: reads the active process's focused Accessibility control
  metadata, never its value. Process-scoped lookup avoids Electron's
  unreliable global focus while retaining fail-closed behavior.
- Text state: only the current word; no sentence or document history.
- Persistent state: explicit user words, exclusions, threshold, and an integer
  correction count, plus the selected interface-language mode.
- Compatibility paste: transient corrected word only; full clipboard snapshot
  is restored after 0.5 seconds unless the user copied newer content.
- Network: absent.
- Third-party data: two attributed CC BY-SA frequency subsets and an
  attributed BSD-3-Clause Russian Hunspell dictionary in an isolated Swift
  resource bundle.

## Interface localization

`SwitcherLocalization` is independent of the event-tap and scoring engine. It
contains typed string keys, English and Russian text, structured diagnostic
messages, and the `System / English / Russian` selection model. The explicit
selection is stored in `UserDefaults`; System mode resolves from the preferred
macOS language and falls back to English. SwiftUI observes the selected mode,
so the settings window, menu-bar panel, runtime status, and diagnostics change
without relaunching the app.

## Scoring

The converted candidate must be recognized by a bundled frequency list, the
Russian morphology dictionary, the technical vocabulary, or the user
dictionary. Correct technical/user words are never changed. A recognized
original raises the required advantage to limit false positives. The threshold
is user-adjustable.

Punctuation-shaped keys that represent letters in the opposite layout remain
inside the bounded word candidate. A direct whole-word decision wins; only
when it fails may recognized trailing punctuation be separated and preserved.

## Russian morphology

The bundled Hunspell data contains 146,269 dictionary entries and 1,581 suffix
transformations across 25 rule classes. The recognizer keeps the sorted
dictionary bases and reverses only suffix rules whose final character can
match the current candidate. It does not expand every possible word form at
startup. This recognizes cases, numbers, adjective genders, verb persons,
tenses, and imperatives with bounded per-word work and no model.

## Undo

The latest replacement descriptor is kept in memory for 15 seconds. `⌥⌘Z`
deletes the replacement and its delimiter, restores the original plus the exact
delimiter, switches back to the source layout, then forgets the descriptor.

## Synthetic-event recursion

Every generated event gets a fixed nonzero `eventSourceUserData` marker. The
tap also rejects events whose source PID is the app itself. The replacement
sequence therefore cannot recursively trigger another replacement even if an
application strips one of the two identifiers.

## Optional local model

A future local model is an opt-in ambiguity resolver behind the deterministic
engine. It must receive only a bounded ambiguous token/context, have hard
memory and timeout limits, and be unnecessary for normal or offline operation.
