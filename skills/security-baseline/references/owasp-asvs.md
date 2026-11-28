# OWASP ASVS 5.0 (Application Security Verification Standard)

ASVS 5.0 (May 2025) groups requirements into chapters and three levels: L1 (the minimum for any
app), L2 (apps handling sensitive or business data) and L3 (high-value or high-assurance apps).

This file is screening guidance, not the standard. Per chapter it lists a short set of checks
to run in code; each chapter of the standard holds many more numbered requirements, with a level
for each. Cite the chapter in findings (for example "ASVS V7 Session Management"), and say which
checks were run for it. The other requirements of that chapter at the target level are
UNVERIFIED. An ASVS level is met only when every requirement of that level has been checked in
the standard itself (https://owasp.org/www-project-application-security-verification-standard/).
Look up an exact requirement number there before quoting one, since numbering changed between
4.0 and 5.0.

- **V1 Encoding and Sanitization:** output encoding for HTML, attributes, JavaScript, URLs and CSS by context; parameterised queries; no user input in OS commands, templates, LDAP, XPath or file paths; HTML sanitising for rich text; safe parsers for XML (no external entities) and archives.
- **V2 Validation and Business Logic:** server-side validation of every field against type, range and length (the same limits as the page); business rules (limits, order of steps, amounts) enforced on the server; anti-automation on sensitive flows.
- **V3 Web Frontend Security:** CSP, framing protection, cookie attributes, `nosniff`, HSTS, Referrer-Policy, safe `postMessage`, no sensitive data in the DOM or local storage, Subresource Integrity for third-party scripts loaded from a host the app does not control (risk-based: it does not apply to scripts that change by design, which need another control), protection against browser caching of sensitive pages.
- **V4 API and Web Service:** content-type checks, method restrictions, schema validation, GraphQL depth and cost limits, WebSocket authentication, consistent authorisation across API versions.
- **V5 File Handling:** size and type limits checked on content, not extension; files stored outside the web root under generated names; uploaded HTML and SVG never served inline from the app origin; archives checked for traversal and size; antivirus where users share files.
- **V6 Authentication:** password rules (see `nist-800-63b.md`), breached-password checks, MFA available and enforceable, rate limits per account, secure recovery, no default accounts, authentication events logged.
- **V7 Session Management:** server-side sessions or validated tokens, rotation on sign-in and privilege change, idle and absolute timeouts, logout that invalidates on the server, terminate other sessions on password change, re-authentication before sensitive actions.
- **V8 Authorization:** deny by default; checks on every request at the server; object-level checks (IDOR); field-level checks (mass assignment); multi-tenant isolation; admin functions protected; authorisation decisions logged.
- **V9 Self-contained Tokens:** JWT and similar: algorithm pinned, signature verified, `iss`, `aud`, `exp`, `nbf` checked, keys separated by purpose, no secrets in the payload.
- **V10 OAuth and OIDC:** PKCE, exact redirect URI matching, `state` and `nonce` bound to the session, token audience checked, issuer bound to subject, no implicit flow, refresh token rotation.
- **V11 Cryptography:** approved algorithms and modes only, keys from a secure random source, keys kept apart from data, password hashing with Argon2id/scrypt/bcrypt, constant-time comparison of secrets, a key inventory and rotation plan.
- **V12 Secure Communication:** TLS 1.2+ everywhere, certificate validation never disabled for outbound calls, HSTS, internal service traffic encrypted.
- **V13 Configuration:** no secrets in source or images, production debug off, minimal exposed endpoints, dependency inventory and updates, secure defaults, separated environments.
- **V14 Data Protection:** sensitive data classified; not in URLs, logs or caches; retention and deletion; data minimisation; backups protected; privacy controls for personal data.
- **V15 Secure Coding and Architecture:** threat model for risky features, safe concurrency (no TOCTOU on balances, limits or one-time tokens), dangerous functions avoided, memory-safe handling of untrusted input.
- **V16 Security Logging and Error Handling:** security events logged with who, what, when and where; no secrets or personal data in logs; logs protected from tampering and injection; errors fail closed and reveal nothing internal.
- **V17 WebRTC:** TURN and media server authentication, DTLS-SRTP, signalling protected (only when the product uses WebRTC).
