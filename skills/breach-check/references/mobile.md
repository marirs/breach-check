# Mobile apps (iOS and Android) and their backends

## Backends the app talks to

- **Tea dating-safety app (2025):** a Firebase storage bucket was open, and users' ID photos and selfies were downloaded. Check: Firebase Storage, Firestore and Realtime Database rules deny by default and scope by `request.auth.uid`; no legacy buckets left public; uploaded identity documents deleted when no longer needed.
- **Firebase misconfiguration at scale (thousands of apps, 2020 and 2024 studies):** databases readable or writable without auth. Check: rules in the repo and in the console, test-mode rules expired, App Check on.
- **Mobile API IDOR (Peloton 2021, Optus 2022):** the mobile API trusted ids from the app. Check: every mobile endpoint authorises on the server exactly like the web; nothing relies on the app hiding a feature.
- **Client-side trust:** premium features, prices, roles or limits decided in the app. Check: the server decides and re-checks every entitlement.

## Secrets and storage on the device

- **Keys in app binaries (many App Store and Play studies, 2022-2025):** cloud keys, API secrets and backend admin tokens shipped inside the app. Check: decompile (`strings`, jadx, class-dump); only public, restricted client keys in the binary; anything secret stays on the server.
- **Insecure local storage:** tokens in `UserDefaults`, `SharedPreferences`, plain SQLite or files, included in backups. Check: tokens in the Keychain or Android Keystore-backed storage; `allowBackup` and backup rules; data protection classes; logout clears everything.
- **Session replay SDKs (Glassbox, 2019):** SDKs recorded screens including passwords and card fields. Check: replay and analytics SDKs mask sensitive views or are not used on them.
- **App switcher and screenshots:** sensitive screens visible in the task switcher. Check: `FLAG_SECURE` or a privacy overlay on sensitive screens.
- **Clipboard (TikTok on iOS 14, 2020):** apps read the clipboard silently. Check: the app reads the clipboard only on user action and clears codes it wrote.

## Network

- **TLS validation flaws ("Spinner" study of banking apps, 2017):** apps pinned a certificate but skipped hostname checks, or trusted all certificates in debug code that shipped. Check: no custom TrustManager or `NSAllowsArbitraryLoads`; ATS and Android network security config strict; pinning, if used, has a backup pin and checks the hostname.

## Links, WebViews and components

- **TikTok Android deep link (CVE-2022-28799):** a deep link loaded any URL into a WebView with a JavaScript bridge, giving account takeover in one click. Check: deep link handlers allowlist hosts and paths; WebViews with `addJavascriptInterface` or message handlers load only first-party content; file access in WebViews off.
- **OAuth through custom URL schemes:** another app registered the same scheme and caught the authorisation code. Check: Universal Links or App Links with verified domains; PKCE on every mobile OAuth flow (RFC 8252); system browser, not an embedded WebView, for sign-in.
- **StrandHogg (2019):** task affinity let a malicious app overlay a real app's screen. Check: `taskAffinity` and `launchMode` on sensitive activities; target SDK current.
- **Dirty Stream (Microsoft, 2024):** share targets trusted the file name from a content provider and wrote outside their folder (Xiaomi File Manager, WPS Office). Check: received files get generated names; exported activities, services, receivers and providers are intended, permission-protected and validate intents; no intent redirection.
- **Accessibility and overlay abuse (banking trojans such as Cerberus and FluBot):** malware read screens or drew over the app. Check: sensitive actions detect obscured touches (`filterTouchesWhenObscured`) and need re-authentication.

## Biometrics and push

- **Boolean biometric checks:** `LAContext.evaluatePolicy` or `BiometricPrompt` results used as a plain yes/no, which Frida flips. Check: biometrics unlock a Keychain or Keystore key (`.biometryCurrentSet`, `setUserAuthenticationRequired`), not a flag.
- **Push notification content:** codes and personal data in push payloads show on lock screens and pass through Apple and Google, which governments can request (2023 disclosures). Check: payloads carry ids only; the app fetches content after unlock.

## Location and privacy

- **Grindr (2018) and Strava heatmap (2018):** precise or aggregate location exposed users and military bases. Check: APIs return rounded distances or areas, never coordinates of others; aggregated data excludes small or sensitive areas; location sharing is opt-in.
- **GoodRx and BetterHelp (FTC, 2023):** health data went to advertising SDKs. Check: which SDKs receive which events; no personal or health data in analytics.

## Supply chain and memory safety

- **XcodeGhost (2015), SpinOk (2023), Goldoson (2023):** a trojaned build tool or SDK put malware into many apps. Check: Xcode and Android Studio from official sources; every SDK listed with version, source and what data it collects; SDK updates reviewed.
- **WhatsApp CVE-2019-3568 (2019), FORCEDENTRY (2021), BLASTPASS and libwebp CVE-2023-4863 (2023):** zero-click exploits in media and message parsing. Check: native parsers of untrusted media or messages, bundled image libraries kept current, parsing off the main process where the platform allows.
