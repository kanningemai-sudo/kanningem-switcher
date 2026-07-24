# Security

Please report security issues privately to the repository owner before filing
a public issue.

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
