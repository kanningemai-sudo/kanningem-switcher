# Test report

[English](TEST_REPORT.md) | [Русский](TEST_REPORT.ru.md)

Environment: Apple Silicon, macOS 26.5.2, Xcode 26.2, Swift 6.2.3.

## Automated verification

- Swift core, focus-safety, and localization suites: 32 tests in 7 suites,
  passing.
- Required mappings: `ghbdtn → привет`, `руддщ → hello`,
  `Штзге → Input`, `Ыщгксу → Source`.
- AI/development mappings: `пзе → gpt`, `сдфгву → claude`,
  `сщву → code`.
- Russian morphology: noun/adjective cases, numbers, and genders; verb
  persons, past/present/future forms, and imperatives. The reported failure
  `ecnfyjdb → установи` is covered by a regression test.
- Correct and protected words: unchanged.
- User dictionary: protects original words and recognizes mapped candidates.
- Unknown-to-unknown text: unchanged.
- Current-word buffer: delimiter handling, backspace, and 64-character bound.
- Release build: thin arm64 Mach-O.
- App bundle: available Apple Development identity is preferred; ad-hoc is the
  fallback. Strict deep signature verification passes.
- Runtime resources: English/Russian frequency files, the Russian Hunspell
  dictionary/affix rules, their BSD license, and technical vocabulary are
  sealed inside the signed app bundle.
- Localization completeness: every typed string key is non-empty in English
  and Russian; dynamic status, error, delivery, and diagnostic messages are
  covered.
- Installed build: version 0.2.1 (build 3) at
  `/Applications/KanningemSwitcher.app`, 4.8 MB, launches.

## UI smoke test

- App launches as a visible onboarding window plus menu-bar utility.
- Permission state is rendered correctly.
- Accessibility, Input Monitoring, and Event Posting controls are present.
- Behavior, confidence threshold, undo shortcut, user dictionary, exclusions,
  and privacy copy are visible.
- System, English, and Russian can be selected from both the settings header
  and menu-bar panel; the selected mode updates observed SwiftUI text without
  restarting.
- Installed-runtime persistence smoke test: explicit English produced English
  diagnostics after relaunch, explicit Russian produced Russian diagnostics,
  and restoring System mode followed the Russian macOS preference.

## Live application matrix

Permissions were granted for the stable
`/Applications/KanningemSwitcher.app` identity. Tests below are live
end-to-end runs through the installed event tap, not direct calls to the
correction engine.

| Application | Live result | Delivery | Notes |
|---|---:|---|---|
| TextEdit | pass | Unicode/PostToPid | Both directions, undo, and next physical word confirm the target layout |
| Terminal | pass | Unicode/PostToPid | Both directions and undo in disposable shell windows; no command executed |
| Google Chrome | pass | temporary clipboard | Both directions, exact delimiter order, undo, and clipboard restoration |
| Chrome password field | pass | none | Local `type=password` fixture remained `ghbdtn `; no correction |
| Claude Desktop | pass | temporary clipboard | `ghbdtn → привет`; draft cleared after inspection |
| Codex desktop | pass | temporary clipboard | Owner confirmed `ecnfyjdb → установи` directly in the target editor |
| Notes | not tested | — | No compatibility claim yet |

Additional live checks:

- adding `com.apple.TextEdit` to exclusions produced zero corrections and
  counted excluded events; the temporary setting was removed and normal
  correction resumed;
- the clipboard sentinel and all original clipboard representations survived
  the Chrome compatibility paste;
- synthetic events did not recurse;
- Chrome standard field produced exact `привет `, `hello `, and undo
  `ghbdtn `;
- the morphology regression `ecnfyjdb → Установи` passed through the
  installed app in a live TextEdit document;
- the owner confirmed `ecnfyjdb → установи` directly in the Codex desktop
  input field;
- a local Chrome secure-field page reported `UNCHANGED`;
- the installed app is a 4.8 MB thin arm64 build, Apple Development signed,
  and passes strict deep signature verification;
- no network sockets were open for the running process.
- Claude Desktop 1.24012.9 exposes its composer as a normal `AXTextArea`;
  process-scoped focus lookup succeeds with a 100 ms bound while Secure Event
  Input remains off;
- regression coverage includes the screenshot sentence
  `gjxtve nen yt hf,jnftn fdnjrjhhtrwbz` and punctuation-shaped layout keys.

Observed runtime footprint after loading the full Russian morphology layer was
approximately 140 MB RSS in the latest 0.2.1 smoke run. No local model is
bundled or loaded.
