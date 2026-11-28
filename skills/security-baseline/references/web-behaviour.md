# Browser and session behaviour

Each check has a code check (read the source) and, for some, a live check (run it in a browser
or with `curl` against a running instance). Code checks are the default. A live check runs only
after the owner approves, in chat, the instance (local or test, never production), the test
accounts and test data, and the actions allowed, including writes such as creating users or
submitting forms (SKILL.md step 3). Without that approval, the live part is UNVERIFIED.

## Logout, back button and caching

- **Back button after logout.** After logout, pressing Back must not show any signed-in page, from the network or from the cache.
  - Code: signed-in responses send `Cache-Control: no-store` (and `Pragma: no-cache` for old proxies). Logout clears the session on the server, not only the cookie.
  - Live: sign in, open two signed-in pages, log out, press Back twice and reload. Every view shows the sign-in page or a "signed out" page. A page restored from the back-forward cache (bfcache) shows no signed-in content: either the page is not eligible for bfcache (for example `Cache-Control: no-store` in browsers that honour it), or the signed-in content is hidden before the page becomes visible and shown again only after the session is re-checked (an asynchronous check in a `pageshow` handler alone can let the old content appear first). Check in each supported browser. This is expected-behaviour guidance, not a requirement of a named standard.
- **Back button after sign-in.** After signing in, pressing Back must not show the sign-in form with the typed email and password still in it, and must not resubmit it.
  - Code: the sign-in POST answers with a redirect (POST, redirect, GET); the sign-in page sends `no-store`.
  - Live: sign in, press Back: the form is empty, and reloading does not resend credentials.
- **Back button after a sensitive action.** Back after a payment, password change, MFA setup or export must not resubmit the action or show the secret again (TOTP seed, recovery codes, API keys).
  - Code: one-time secrets are shown once from a POST response with `no-store`; actions use POST, redirect, GET.
- **Shared and public computers.** Signed-in pages, downloads and API responses carrying personal data are not stored by the browser or any proxy.
  - Code: `Cache-Control: no-store` on signed-in HTML and JSON; `private` at least on downloads; CDN rules never cache responses that set or depend on a session cookie.
- **Other tabs and devices.** Logout ends the session everywhere it should: other tabs of the same browser show signed-out on their next request (recommended: at once, through a `storage` or BroadcastChannel event); "sign out everywhere" and a password change end other devices' sessions.
- **Session after password reset.** A completed password reset ends existing sessions and remembered-device tokens.

## Session lifetime

- **Idle and absolute timeouts** are enforced on the server, not only by a timer in the page. Values follow the product's risk (see `nist-800-63b.md` for the NIST figures).
  - Live: sign in, leave the tab idle past the idle timeout, then make a request: it is refused and the page goes to sign-in.
- **Session id rotation** on sign-in, MFA completion and privilege change (no session fixation).
  - Live: note the session cookie before sign-in, sign in, compare: it changed.
- **Remember me** issues a separate long-lived token that is single use, rotated on use, revocable and bound to the account; it never extends the normal session cookie silently.
- **Concurrent sessions** (recommended): the user sees a list of signed-in devices and can end any of them.

## Cross-account access (two-account test)

- **Another user's records.** With two test users, A and B (and two tenants for a multi-tenant app), created or provided as the owner approved: as B, request A's records by ID: page URLs, API routes, downloads and exports, and through any public database key the front end ships (Supabase anon key, Firebase config). Every request is refused or returns only B's data.
  - Code: every lookup by ID filters by the caller's tenant and ownership on the server (ASVS V8, OWASP API1); row-level security policies exist for every table the browser can reach.
  - Live: with owner-approved test accounts and synthetic records only, copy a record URL or API call from A's session and replay it with B's session cookie or token; repeat with no session at all. Record only the status code and the minimum identifier that shows access; never print response bodies, cookies or tokens.
- **Another user's actions.** As B, try A's state-changing actions (edit, delete, approve, invite) by replaying A's requests with B's session: refused.

## Cookies

- Session cookies have `HttpOnly`, `Secure`, `SameSite=Lax` or `Strict`, a narrow `Path`, no `Domain` wider than needed, and the `__Host-` prefix where the app can use it.
- No session or personal data in `localStorage` or `sessionStorage`, where any injected script can read it.

## Forms and fields

- Password fields use `autocomplete="current-password"` on sign-in and `autocomplete="new-password"` on sign-up and change, so password managers work and do not fill the wrong field. One-time code fields use `autocomplete="one-time-code"`.
- Sensitive fields (card numbers, secrets shown once) are not kept by the browser's form history.
- Password managers and autofill work on password fields (NIST: SHALL). Pasting into password fields is allowed (NIST: SHOULD), and into one-time code fields.

## Responses and headers

- **Security headers** on HTML responses: `Strict-Transport-Security` (with a long max-age, and `includeSubDomains` when every subdomain is HTTPS), a `Content-Security-Policy` without `unsafe-inline` for scripts, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin` or stricter, `frame-ancestors 'none'` (or `X-Frame-Options: DENY`) unless framing is a feature, and a `Permissions-Policy` that turns off what the app does not use.
  - Live: `curl -sI` the sign-in page and a signed-in page, and check each header.
- **Clickjacking.** Signed-in pages cannot be framed by another origin.
  - Live: load the page in an iframe from another origin: it refuses.
- **Error pages** show no stack traces, framework versions, SQL, file paths or internal hostnames, in production mode, for 404, 405, 500 and malformed input.
- **Debug and admin surfaces** are off in production: framework debug pages, `/actuator`, `/debug`, `/metrics` without authentication, Swagger UI with live credentials, directory listings. Risk-based, not failures in themselves: public source maps (a finding when they expose server code, comments with secrets or internal URLs) and GraphQL introspection (a finding when the schema exposes operations the caller may not use, or when the API is private).
- **HTTP methods.** Only the methods the app uses are accepted; `TRACE` is off; state changes never happen on GET.
- **Open redirects.** `next`, `return_to` and `redirect_uri` parameters accept only relative paths or allowlisted hosts.
  - Live: sign in with `?next=https://example.org`: it stays on the app.
- **CORS.** No `Access-Control-Allow-Origin` reflecting any origin together with `Allow-Credentials: true`; preflight is answered only for listed origins.
- **`security.txt`** at `/.well-known/security.txt` names a contact for vulnerability reports. This is evidence of a contact only, one part of MVSP 1.1 (see `mvsp.md`).

## Rate limits and abuse

- Every endpoint that checks a password, code or token (sign-in, MFA, reset, invite acceptance, API key use, share-link access codes) has limits per account and per IP, and the limit survives a restart.
- Expensive endpoints (exports, reports, AI calls, search, uploads) have per-user limits and size caps (OWASP API4).
- Sign-up and contact forms resist automated abuse (proof of work, CAPTCHA or rate limits), and never confirm whether an email has an account.

## Account recovery

- Recovery and reset tokens are single use, expire in minutes to an hour, are stored hashed, and are invalidated when a new one is issued or the password changes.
- Changing the account email or MFA notifies the old address and needs re-authentication.
- Support and admin resets are logged, notify the user, and cannot be done by a role with fewer rights than the target account.
