# Test report

Environment: Apple Silicon, macOS 26.5.2, Xcode 26.2, Swift 6.2.3.

## Automated verification

- Swift core test suites: 18 tests in 5 suites, passing.
- Required mappings: `ghbdtn → привет`, `руддщ → hello`,
  `Штзге → Input`, `Ыщгксу → Source`.
- AI/development mappings: `пзе → gpt`, `сдфгву → claude`,
  `сщву → code`.
- Correct and protected words: unchanged.
- User dictionary: protects original words and recognizes mapped candidates.
- Unknown-to-unknown text: unchanged.
- Current-word buffer: delimiter handling, backspace, and 64-character bound.
- Release build: thin arm64 Mach-O.
- App bundle: available Apple Development identity is preferred; ad-hoc is the
  fallback. Strict deep signature verification passes.
- Runtime resources: English/Russian frequency files and technical vocabulary
  are sealed inside the signed app bundle.
- Installed build: `/Applications/KanningemSwitcher.app`, 1.1 MB, launches.

## UI smoke test

- App launches as a visible onboarding window plus menu-bar utility.
- Permission state is rendered correctly.
- Accessibility, Input Monitoring, and Event Posting controls are present.
- Behavior, confidence threshold, undo shortcut, user dictionary, exclusions,
  and privacy copy are visible.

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
| Codex desktop | fix installed | temporary clipboard | AX-unavailable field fallback added; awaiting final owner typing check |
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
- a local Chrome secure-field page reported `UNCHANGED`;
- the installed executable is arm64, 1.2 MB, Apple Development signed, and
  passes strict deep signature verification;
- no network sockets were open for the running process.

Observed runtime footprint for the SwiftUI prototype was approximately 95 MB
RSS. No local model is bundled or loaded.
