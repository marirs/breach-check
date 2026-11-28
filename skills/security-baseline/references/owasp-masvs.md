# OWASP MASVS 2 (Mobile Application Security Verification Standard)

MASVS groups mobile requirements into eight control groups. The OWASP MASTG
(https://mas.owasp.org/MASTG/) has the test procedures for each. This file is screening
guidance: per group, the checks most worth running in code, not every MASVS control or MASTG
test. Cite the group in findings (for example "MASVS-STORAGE"), say which checks were run, and
report the rest of the group as UNVERIFIED.

- **MASVS-STORAGE:** no sensitive data in plain files, `UserDefaults`, `SharedPreferences`, SQLite, logs, the clipboard, keyboard caches, screenshots or backups. Tokens in the Keychain or Android Keystore-backed storage; `android:allowBackup` and backup rules reviewed.
- **MASVS-CRYPTO:** platform crypto APIs, no hard-coded keys, keys generated in the Secure Enclave or Keystore where possible, secure randomness, no deprecated algorithms.
- **MASVS-AUTH:** authentication and authorisation enforced by the backend; biometrics bound to a Keychain or Keystore key rather than a yes/no flag; step-up for sensitive actions; OAuth through the system browser with PKCE.
- **MASVS-NETWORK:** TLS for all traffic; App Transport Security and the Android network security config strict; no custom trust that accepts every certificate; certificate pinning (when used) with a backup pin and hostname checks.
- **MASVS-PLATFORM:** deep links and App Links / Universal Links verified and validated; exported Android components intended and protected; WebViews load only first-party content, with JavaScript bridges limited; sensitive screens hidden from the app switcher and screenshots; overlays and obscured touches handled.
- **MASVS-CODE:** current minimum OS and SDK targets, third-party libraries and SDKs kept current, input from IPC, links and files validated, the app forces updates when a version is no longer safe.
- **MASVS-RESILIENCE:** for apps that need it (banking, DRM, high-value accounts): root and jailbreak detection, anti-tampering, anti-debugging, obfuscation, integrity checks. Not a substitute for server-side controls.
- **MASVS-PRIVACY:** data minimisation, purpose limitation, user control over data, transparency about SDK and tracker data flows, App Store privacy labels and Google data safety forms that match what the code does.
