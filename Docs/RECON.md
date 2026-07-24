# macOS API and dictionary recon

[English](RECON.md) | [Русский](RECON.ru.md)

Recon date: 2026-07-24. Local build environment: macOS 26.5.2, Xcode 26.2,
Swift 6.2.3, Apple Silicon.

## Selected APIs

- `CGEvent.tapCreate`: documented Quartz event tap for keyboard event
  observation/filtering. A session-level active tap is sufficient; no root
  access is required when assistive access is granted.
- `CGPreflightListenEventAccess` / `CGRequestListenEventAccess`: documented
  Input Monitoring preflight and request APIs (macOS 10.15+).
- `CGPreflightPostEventAccess` / `CGRequestPostEventAccess`: documented event
  synthesis preflight and request APIs (macOS 10.15+).
- `AXIsProcessTrustedWithOptions`: Accessibility trust status and system
  prompt.
- `AXUIElementCreateSystemWide` plus `kAXFocusedUIElementAttribute`,
  `kAXRoleAttribute`, and `kAXSubroleAttribute`: focused-control inspection.
  `kAXSecureTextFieldSubrole` is treated as protected.
- `TISCopyCurrentKeyboardInputSource`, `TISCreateInputSourceList`, and
  `TISSelectInputSource`: documented HIToolbox input-source selection APIs.
- `NSWorkspace.frontmostApplication`: bundle ID used for per-app exclusions.

The implementation uses no private API, kernel extension, driver, or network.

Primary references:

- Apple `CGEvent`, including event taps, Unicode strings, and process-targeted
  posting: https://developer.apple.com/documentation/coregraphics/cgevent
- Apple Input Monitoring preflight:
  https://developer.apple.com/documentation/coregraphics/cgpreflightlisteneventaccess()
- Apple Event Posting request:
  https://developer.apple.com/documentation/coregraphics/cgrequestposteventaccess()
- Apple Accessibility trust:
  https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions
- Apple secure text-field subrole:
  https://developer.apple.com/documentation/applicationservices/kaxsecuretextfieldsubrole

## Dictionary decision

FrequencyWords provides English and Russian token frequencies derived from
OpenSubtitles. Its README explicitly licenses content under CC BY-SA 4.0.
Bundling a small attributed subset gives useful scoring while keeping startup
and memory cost low.

Source: https://github.com/hermitdave/FrequencyWords

The Russian Hunspell package from the normalized `wooorm/dictionaries`
catalog is bundled at revision
`8cfea406b505e4d7df52d5a19bce525df98c54ab`. It contains 146,269 dictionary
entries plus suffix rules for Russian inflection. The dictionary and affix
files are BSD-3-Clause; the original copyright and license are included in the
app resource bundle.

Source: https://github.com/wooorm/dictionaries/tree/main/dictionaries/ru

The source uses single-character flags and suffix rules only. Kanningem
Switcher therefore performs reverse suffix recognition against sorted
dictionary bases instead of pre-generating all forms. This covers noun cases
and numbers, adjective gender/case/number, and verb person/tense/imperative
forms without a local model or a large expanded in-memory set.

OpenCorpora is useful for future Russian morphology, but its CC BY-SA 3.0 data
would need its own attribution/share-alike boundary. It is not bundled now.

## Deliberately deferred

A tiny local LLM may later be offered as an opt-in ambiguity resolver. It is
not needed for Russian morphology. It must never receive every keystroke, must
have a strict memory/time budget, and must not be required for offline
deterministic correction.
