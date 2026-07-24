# Privacy

[English](PRIVACY.md) | [Русский](PRIVACY.ru.md)

Kanningem Switcher is local-only software.

- It has no networking code, telemetry, advertising, accounts, subscriptions,
  analytics SDKs, or crash-reporting service.
- It keeps only the current word in memory and clears that buffer when focus,
  application, navigation, or editing context changes.
- It does not log keystrokes or persist typed text.
- The only persisted language data is the user's explicit custom dictionary.
- Password and security applications are excluded by default. Focused secure
  fields are detected through macOS Accessibility metadata and are never
  buffered. macOS Secure Keyboard Entry also prevents the event tap from
  receiving protected keystrokes.
- Native text controls receive synthetic Unicode events. Some
  Chromium/Electron editors require a temporary local clipboard paste instead.
  In that path the clipboard contains only the corrected word plus delimiter
  for about 0.5 seconds, then every captured clipboard item and representation
  is restored. Restoration never overwrites a newer user copy. Clipboard
  managers may still observe the temporary value, so exclude a sensitive app
  if that local exposure is unacceptable.

The app needs Accessibility and Input Monitoring solely to observe keyboard
events, replace a mistyped word, and switch the active input source.

For security properties and responsible reporting, see
[SECURITY.md](SECURITY.md).
