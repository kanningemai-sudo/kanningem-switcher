# Security

[English](SECURITY.md) | [Русский](SECURITY.ru.md)

Please report security issues privately through
[GitHub private vulnerability reporting](https://github.com/kanningemai-sudo/kanningem-switcher/security/advisories/new)
before filing a public issue. Do not include passwords, private typed text, or
other sensitive data in a public report.

Security properties of the prototype:

- no network entitlement or networking implementation;
- no keystroke logging;
- bounded in-memory current-word buffer (64 characters);
- synthetic events carry an app-specific marker and source PID and are never
  reprocessed;
- password/security applications and Accessibility secure fields are skipped;
- permissions are requested through documented macOS APIs;
- the local build uses an available Apple Development identity so macOS
  permissions survive rebuilds, with ad-hoc signing as the open-source
  fallback.

Protected-field detection is defense in depth, not a guarantee for
accessibility-incompatible third-party controls. Exclude any app that handles
sensitive text and does not expose standard macOS Accessibility metadata.

The Codex desktop editor currently does not expose its focused element through
Accessibility. Its reviewed bundle ID has a narrow fallback: input is allowed
only while macOS Secure Event Input is off. Other applications remain
fail-closed when focused-control metadata is unavailable.

Chromium/Electron compatibility uses a temporary clipboard value. The original
clipboard is restored only if no newer copy occurred, but local clipboard
manager software may observe the transient corrected word.

## Supported versions

Kanningem Switcher is an early prototype. Security fixes are applied to the
latest commit on `main`; older commits and locally modified builds are not
supported.

## What to include

- macOS version and Mac architecture;
- application and bundle identifier where the behavior occurred;
- exact Kanningem Switcher commit;
- reproducible steps with all secrets and private text removed;
- expected and observed protection behavior.
