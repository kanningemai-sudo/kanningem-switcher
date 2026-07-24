# Architecture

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
        frequency + technical + user score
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
- Focus safety: reads Accessibility control metadata, never its value.
- Text state: only the current word; no sentence or document history.
- Persistent state: explicit user words, exclusions, threshold, and an integer
  correction count.
- Compatibility paste: transient corrected word only; full clipboard snapshot
  is restored after 0.5 seconds unless the user copied newer content.
- Network: absent.
- Third-party data: two attributed CC BY-SA frequency subsets in an isolated
  Swift resource bundle.

## Scoring

The converted candidate must be recognized by a bundled frequency list, the
technical vocabulary, or the user dictionary. Correct technical/user words are
never changed. A recognized original raises the required advantage to limit
false positives. The threshold is user-adjustable.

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
