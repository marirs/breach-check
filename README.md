# breach-check

Two agent skills that check your codebase for security mistakes, with file:line evidence:

- **breach-check** compares your code with the root causes of real, public breaches and reports, for each one, whether your code has the same mistake.
- **security-baseline** checks your app against OWASP ASVS 5.0, OWASP MASVS, MVSP, NIST SP 800-63B and the OWASP Top 10 lists, plus the behaviour users expect, such as not being able to press Back into the app after logging out.

Both work with Claude Code, OpenAI Codex, Kimi Code and any agent that reads the open `SKILL.md`
skill format. Every install method below installs both.

## Why

Most breaches are not new. GitLab mailed password resets to an attacker's address. Optus served
customer records by guessable ID. Capital One's server fetched a URL that reached cloud
metadata. Apps built with Lovable shipped Supabase tables without row-level security, so the
public key in the browser could read every row. The Tea app left a Firebase bucket of ID photos
open.

AI-written code repeats these mistakes because it copies the patterns that are most common, not
the ones that are safe. A model that writes a working login page rarely adds a per-account rate
limit, binds SSO to the issuer, or checks that an uploaded SVG cannot run script. breach-check
gives the agent a checklist of 96 failure patterns, each tied to named incidents, and makes it
look for each one in your code.

## Install

### Claude Code

As a plugin:

```text
/plugin marketplace add marirs/breach-check
/plugin install breach-check@breach-check
```

Or copy the skill into your skills folder:

```bash
git clone https://github.com/marirs/breach-check && ./breach-check/install.sh claude
```

### OpenAI Codex

Codex reads skills from `~/.agents/skills` (or `.agents/skills` in a repository):

```bash
git clone https://github.com/marirs/breach-check && ./breach-check/install.sh codex
```

You can also ask Codex's built-in `$skill-installer` to install `marirs/breach-check`.

### Kimi Code

Kimi Code reads `~/.kimi-code/skills` and `~/.agents/skills`:

```bash
git clone https://github.com/marirs/breach-check && ./breach-check/install.sh kimi
```

### Any agent (Cursor, OpenCode, Gemini CLI and more)

With the open skills installer:

```bash
npx skills add marirs/breach-check
```

### Per project

To install into the current repository instead of your home folder, add `--project`:

```bash
./breach-check/install.sh all --project
```

## Use

Ask in plain words:

- "Check this repo against past breaches."
- "Could the Salesloft Drift token theft happen to us?"
- "Run breach-check on the API and the mobile app."

In Claude Code you can also call them directly: `/breach-check:breach-check` and
`/breach-check:security-baseline` when installed as a plugin, or `/breach-check` and
`/security-baseline` when copied into `~/.claude/skills`. In Kimi Code they are
`/skill:breach-check` and `/skill:security-baseline`.

The agent maps the project (web, API, mobile, AI features, CI), loads only the catalogs that
apply, and gives every entry one verdict:

- **NOT AFFECTED**, with the file:line that proves it;
- **AFFECTED**, with file:line, the attack steps through your code and a severity;
- **UNCLEAR**, with what would settle it (a deployed setting, a proxy rule, a decision about intended behaviour);
- **N/A**, when the surface does not exist.

Only AFFECTED and UNCLEAR items come back in chat, ranked by severity. The full report goes to a
file. The audit is read-only: the skill tells the agent not to change code, run builds or touch
production data unless you ask.

Example finding:

```text
[High] Password reset link built from the request Host header (Host-header poisoning)
  app/api/auth/forgot/route.ts:31 builds the link as `https://${req.headers.host}/reset?t=...`.
  Attack: send a reset request for the victim with Host: evil.example; the victim's email
  links to evil.example, and the token arrives there when they click it.
  Fix (for the owner to decide): build emailed links from a configured public origin.
```

## breach-check: what it checks

### Sign-in and sessions

| Breach | What went wrong |
|---|---|
| GitLab 2023 | Password reset emails could be sent to an extra address the attacker added |
| Host-header poisoning | Reset links were built from a request header an attacker can set |
| Okta 2023, Citrix Bleed 2023 | Session tokens leaked and were reused |
| Microsoft Storm-0558 2023 | A signing key meant for one purpose was accepted for another |
| Snowflake 2024, 23andMe 2023 | Reused stolen passwords worked on accounts without MFA |
| Uber 2022 | Repeated MFA prompts wore the victim down; covers one-time-code guessing and reuse |
| Classic CSRF | Settings changed by a forged request from another site |

### Access control and tenant isolation

| Breach | What went wrong |
|---|---|
| Optus 2022, Parler 2021, Peloton 2021 | Records fetched by guessable ID without checking ownership |
| Confluence 2023 | Setup could be re-run to create a new admin |
| Azure Cosmos DB ChaosDB 2021 | One customer reached another customer's data |
| GitHub 2012 mass assignment | A form quietly set fields like role or site |
| Role escalation | A user granted a role higher than their own |
| Public share links | A link reached more than the one record it was for |

### Injection and untrusted input

| Breach | What went wrong |
|---|---|
| MOVEit 2023 | SQL injection |
| NoSQL injection | Mongo query operators smuggled in through user input |
| Confluence 2022 | User text run as a template |
| Capital One 2019, Exchange ProxyLogon 2021 | The server fetched internal URLs on an attacker's behalf |
| Zip Slip, path traversal | File names escaped the upload folder |
| XXE, zip bombs | Malicious Office files in imports |
| Log4Shell 2021 | Attacker text in logs was interpreted |
| Stored XSS | Saved text ran as script in other users' browsers |
| British Airways 2018, polyfill.io 2024 | Third-party scripts were tampered with |
| Spreadsheet export injection | Exported cells ran as formulas in Excel |
| Email header injection | Line breaks in a name or subject added extra mail headers |

### Secrets, supply chain and AI

| Breach | What went wrong |
|---|---|
| Salesloft Drift 2025 | Stored integration tokens were stolen and used to pull customer data |
| Uber 2022, Codecov 2021 | Credentials were committed to code or CI |
| CircleCI 2023, tj-actions 2025 | CI secrets leaked through a compromised action |
| xz-utils 2024, Shai-Hulud 2025, SAP npm 2026 | Malicious dependencies |
| SolarWinds 2020 | Release builds were tampered with |
| LastPass 2022 | Backups were stolen, with weak encryption at rest |
| EchoLeak 2025, Slack AI 2024 | Hidden instructions in a document made the AI leak data |

### Full list

All 96 checks, including mobile (iOS and Android), one table per catalog. The catalog entry
adds what to look for in code.


#### Sign-in, sessions and account takeover (19)

Catalog: [`auth-sessions.md`](skills/breach-check/references/auth-sessions.md)

| Breach | What went wrong |
|---|---|
| GitLab CVE-2023-7028 (2023) | The password reset accepted an array of emails and mailed the reset link to an unverified, attacker-supplied address as well. |
| Unicode look-alike resets (several apps, GitHub 2019) | A case-folded or normalised email matched an account and the mail went to the typed address on a look-alike domain. |
| Host-header reset poisoning (many apps) | Reset and invite links were built from the `Host` or `X-Forwarded-Host` header. |
| Unauthenticated account setup (many "first run" and invite pages) | A public setup page set the password on any account without one, given only its email. |
| Okta support HAR files (2023) and Citrix Bleed CVE-2023-4966 (2023) | Session tokens leaked (uploaded HAR files, a memory over-read) and were replayed. |
| CircleCI (2023) | Malware stole an engineer's SSO session cookie, which already carried MFA. |
| Microsoft Storm-0558 (2023) | A consumer signing key was accepted for enterprise tokens because validation did not bind key to audience and issuer. |
| nOAuth (Microsoft Entra, 2023) | Apps signed users in by the email claim from a multi-tenant identity provider, which any tenant can set. |
| OAuth login CSRF and code interception (many apps) | `state` was not bound to the browser, and no PKCE. |
| Okta AD/LDAP delegated auth (2024) | The cache key was bcrypt over user id, username and password; bcrypt reads only 72 bytes, so long usernames signed in without the right password. |
| Passkey and WebAuthn replay (various) | A challenge kept in a client-set cookie, no server-side state, sign counter and origin unchecked. |
| Snowflake (2024) and 23andMe (2023) | Stolen or reused passwords worked on accounts without MFA. |
| Microsoft Midnight Blizzard (2024) | A password spray hit a legacy test tenant without MFA, then an OAuth app with broad rights. |
| Uber (2022) | MFA push fatigue, then admin credentials hard-coded in a script. |
| Instagram reset-code brute force (2019) | Six-digit codes with a per-IP limit fell to many IPs in parallel. |
| iCloud (2014, widely reported) | A sign-in API without a rate limit allowed password guessing. |
| SIM swap (Twitter CEO account, 2019) and MGM help desk (2023) | SMS codes and help-desk resets handed over accounts. |
| Twitter API enumeration (2022) and user enumeration generally | An endpoint answered whether an email or phone had an account. |
| Classic CSRF (many apps) | State-changing requests were accepted from other sites. |

#### Access control and tenant isolation (14)

Catalog: [`access-control.md`](skills/breach-check/references/access-control.md)

| Breach | What went wrong |
|---|---|
| Optus (2022), Parler (2021), Peloton (2021) | API endpoints returned records by guessable id with no or weak authorisation (IDOR / BOLA). |
| Atlassian Confluence CVE-2023-22515 (2023) and ConnectWise ScreenConnect CVE-2024-1709 (2024) | Setup or install paths stayed reachable after setup and created an admin. |
| Next.js middleware bypass CVE-2025-29927 (2025) | Authorisation lived in middleware that an internal request header could skip. |
| Azure Cosmos DB ChaosDB (2021) and other cross-tenant bugs | One tenant reached another's data through a shared feature. |
| ChatGPT (2023) | A client-library bug in a shared cache returned other users' data. |
| Lovable apps without row-level security, CVE-2025-48757 (2025) | Generated apps shipped Supabase tables without RLS policies, so the public anon key in the front end read and wrote every row. |
| Base44 (Wiz, 2025) | Registration and verification endpoints needed only an app's public id, so anyone could join private apps. |
| Front-end-only authorisation (common in AI-built apps) | The UI hid admin pages and buttons, but the API behind them checked nothing. |
| GitHub mass assignment (2012) | A form update bound whatever fields were sent, including ownership. |
| Role escalation (many SaaS) | A user granted a role or permission above their own. |
| Overbroad read endpoints (dashboards, analytics, pickers) | Aggregate or lookup endpoints returned the whole tenant's records to any role with one coarse permission. |
| AI assistants reading past the user's rights (Microsoft Copilot oversharing, 2024 reports) | The assistant answered from data the user could not open. |
| Public share links (exposed Box and Slack links, 2019 onward) | Link holders reached more than the one record, or links never expired. |
| Licence and admin consoles (vendor portals) | Any signed-in staff or partner user read other customers' records or secrets. |

#### Injection and untrusted input (16)

Catalog: [`injection-input.md`](skills/breach-check/references/injection-input.md)

| Breach | What went wrong |
|---|---|
| MOVEit Transfer CVE-2023-34362 (2023) | SQL injection in a web endpoint. |
| NoSQL operator injection (many Node and Mongo apps) | Request JSON reached a Mongo filter as a document (`{"$ne": null}`), or user text reached `$regex` or `$where`. |
| Equifax (2017, Apache Struts CVE-2017-5638) and Confluence CVE-2022-26134 (2022) | Input was evaluated as an expression (OGNL). |
| Log4Shell CVE-2021-44228 (2021) | Logged text was interpreted. |
| SIEM and CEF field injection | User-controlled names written unescaped into CEF, LEEF or syslog lines forged fields in the customer's SOC. |
| Capital One (2019) and Exchange ProxyLogon CVE-2021-26855 (2021) | The server fetched an attacker-chosen URL and reached internal services or cloud metadata (SSRF). |
| Secrets sent to a changed host | Editing an integration's base URL and pressing Test sent the stored secret to the new host. |
| Fortinet CVE-2018-13379 (2018), Zip Slip (2018), WinRAR CVE-2025-8088 (2025) | File names from users or archives escaped the intended folder. |
| Zip bombs and XXE in Office files (many parsers) | A small DOCX or XLSX expanded to gigabytes, or XML resolved external entities. |
| Stored XSS (MySpace Samy worm, 2005; many SaaS since) | Saved text ran as script for other users. |
| SVG uploads as XSS (many CMS and SaaS) | An uploaded SVG logo served inline from the app origin ran script with the viewer's session. |
| `javascript:` links | A URL field from an outside party rendered as a link. |
| British Airways (2018) and polyfill.io (2024) | A third-party script was changed and skimmed users. |
| CSV formula injection (many exports) | Exported cells starting with `=`, `+`, `-`, `@` ran as formulas in Excel. |
| Email header injection | CR/LF in a name or subject added headers or recipients. |
| Heartbleed (2014), Cloudbleed (2017) | Memory-unsafe parsing leaked memory. |

#### Secrets, supply chain and CI (18)

Catalog: [`secrets-supply-ci.md`](skills/breach-check/references/secrets-supply-ci.md)

| Breach | What went wrong |
|---|---|
| Uber (2022), Toyota T-Connect (2022), Codecov (2021) | Credentials sat in scripts, a public repository for years, or a Docker image. |
| Secrets in front-end bundles (common in AI-built apps) | Service-role database keys, AI provider keys and payment secret keys shipped in client JavaScript, often through `NEXT_PUBLIC_`/`VITE_` variables. |
| Committed signing seeds | A value in the repo's config became the cookie or token signing key, so anyone with the repo could forge sessions. |
| Facebook (2019), Twitter (2018), GitHub (2018), Robinhood (2019) | Passwords were written to logs in plain text. |
| LastPass (2022) | A developer's home machine was compromised and encrypted vault backups were taken; old accounts had weak key-derivation settings. |
| MongoDB ransom wave (2017), Elasticsearch leaks, DeepSeek ClickHouse (2025) | Databases were reachable from the internet without auth. |
| Open S3 buckets (Accenture and Verizon, 2017) and Microsoft AI research SAS token (2023) | Storage links or buckets granted far more than intended. |
| Salesloft Drift (2025) and Heroku/Travis CI GitHub OAuth tokens (2022) | Stored tokens for connected apps were stolen from the integration and used to pull customer data. |
| Cloudflare (2023) | Tokens exposed in the Okta breach were not rotated, and were used months later. |
| TLS verification turned off | Clients set "accept invalid certificates" to talk to self-signed appliances, so anyone on the path collected the credentials. |
| Forged licences (common in self-hosted products) | Offline keys checked with a symmetric key compiled into the binary, or licence server answers not signed. |
| SolarWinds SUNBURST (2020) and 3CX (2023) | The build system or a build input was tampered with and signed releases shipped malware. |
| xz-utils CVE-2024-3094 (2024), event-stream (2018), ua-parser-js (2021), Shai-Hulud npm worm (2025), SAP npm packages (2026, reported) | A dependency or its maintainer account was compromised. |
| Slopsquatting (2024-2025 research) | AI assistants suggest package names that do not exist, and attackers register them. |
| Dependency confusion (Alex Birsan, 2021; PyTorch torchtriton, 2022) | A public package with an internal package's name won the resolver. |
| Unpatched known flaws (Equifax 2017; SAP NetWeaver and Commerce Cloud 2025-2026) | A known CVE stayed unpatched, and attackers moved within days of the patch. |
| CircleCI (2023), tj-actions/changed-files CVE-2025-30066 (2025) | A compromised CI vendor or action read or printed secrets. |
| Dropbox (2022), SAP "Project Granite" (2026, reported) | Phished or stolen GitHub credentials and tokens gave access to source, and reportedly to change it. |

#### AI features (8)

Catalog: [`ai.md`](skills/breach-check/references/ai.md)

| Breach | What went wrong |
|---|---|
| EchoLeak, Microsoft 365 Copilot CVE-2025-32711 (2025) and Slack AI (2024) | Hidden instructions in an email or message made the assistant put private data into a link or image URL, which leaked it when rendered. |
| GitHub MCP "toxic agent flow" (2025) and Supabase MCP (2025) | An agent with tools read an attacker's issue or ticket and used its own rights to leak private repositories or tables. |
| Amazon Q Developer extension (2025) | A malicious prompt was merged into a released AI tool. |
| Over-sharing assistants (Copilot oversharing reports, 2024) | The assistant answered from data the user could not open. |
| Samsung (2023) | Staff pasted source code into a public chatbot. |
| Exposed AI runtimes (Ray ShadowRay, 2024; Ollama CVE-2024-37032 "Probllama", 2024) | Model servers without auth were reachable or had path traversal. |
| Air Canada chatbot ruling (2024) and the dealership chatbot that agreed to a $1 car (2023) | Customers relied on AI output as the company's word. |
| Replit agent deletes a production database (2025) | An AI coding agent with production credentials ran destructive commands during a code freeze. |

#### Mobile apps (iOS and Android) (21)

Catalog: [`mobile.md`](skills/breach-check/references/mobile.md)

| Breach | What went wrong |
|---|---|
| Tea dating-safety app (2025) | A Firebase storage bucket was open, and users' ID photos and selfies were downloaded. |
| Firebase misconfiguration at scale (thousands of apps, 2020 and 2024 studies) | Databases readable or writable without auth. |
| Mobile API IDOR (Peloton 2021, Optus 2022) | The mobile API trusted ids from the app. |
| Client-side trust | Premium features, prices, roles or limits decided in the app. |
| Keys in app binaries (many App Store and Play studies, 2022-2025) | Cloud keys, API secrets and backend admin tokens shipped inside the app. |
| Insecure local storage | Tokens in `UserDefaults`, `SharedPreferences`, plain SQLite or files, included in backups. |
| Session replay SDKs (Glassbox, 2019) | SDKs recorded screens including passwords and card fields. |
| App switcher and screenshots | Sensitive screens visible in the task switcher. |
| Clipboard (TikTok on iOS 14, 2020) | Apps read the clipboard silently. |
| TLS validation flaws ("Spinner" study of banking apps, 2017) | Apps pinned a certificate but skipped hostname checks, or trusted all certificates in debug code that shipped. |
| TikTok Android deep link (CVE-2022-28799) | A deep link loaded any URL into a WebView with a JavaScript bridge, giving account takeover in one click. |
| OAuth through custom URL schemes | Another app registered the same scheme and caught the authorisation code. |
| StrandHogg (2019) | Task affinity let a malicious app overlay a real app's screen. |
| Dirty Stream (Microsoft, 2024) | Share targets trusted the file name from a content provider and wrote outside their folder (Xiaomi File Manager, WPS Office). |
| Accessibility and overlay abuse (banking trojans such as Cerberus and FluBot) | Malware read screens or drew over the app. |
| Boolean biometric checks | `LAContext.evaluatePolicy` or `BiometricPrompt` results used as a plain yes/no, which Frida flips. |
| Push notification content | Codes and personal data in push payloads show on lock screens and pass through Apple and Google, which governments can request (2023 disclosures). |
| Grindr (2018) and Strava heatmap (2018) | Precise or aggregate location exposed users and military bases. |
| GoodRx and BetterHelp (FTC, 2023) | Health data went to advertising SDKs. |
| XcodeGhost (2015), SpinOk (2023), Goldoson (2023) | A trojaned build tool or SDK put malware into many apps. |
| WhatsApp CVE-2019-3568 (2019), FORCEDENTRY (2021), BLASTPASS and libwebp CVE-2023-4863 (2023) | Zero-click exploits in media and message parsing. |

## security-baseline

Standards and expected behaviour, checked in code and, when a test instance runs, in a browser.
Each check gets PASS, FAIL, PARTIAL, PROCESS (a company process the code cannot show) or N/A,
mapped to the standard it comes from, so the report also answers vendor security questionnaires.

Ask for it in plain words:

- "Run a security baseline on this app at ASVS level 2."
- "Can someone press Back into the app after logging out?"
- "Sign in as two users and check neither can read the other's records."
- "Check us against MVSP before the customer's security review."

| Catalog | What it checks |
|---|---|
| Browser and session behaviour | Back button after logout and after sign-in, `Cache-Control: no-store` on signed-in pages, the back-forward cache, logout across tabs and devices, sessions ended on password reset, idle and absolute timeouts, session id rotation, remember-me tokens, cookie flags, `autocomplete` on password and code fields, security headers, clickjacking, error pages, debug surfaces and source maps, HTTP methods, open redirects, CORS, `security.txt`, rate limits, account recovery |
| OWASP ASVS 5.0 | Chapters V1 to V17: encoding, validation, frontend, API, files, authentication, sessions, authorisation, tokens, OAuth and OIDC, cryptography, TLS, configuration, data protection, secure coding, logging, WebRTC |
| OWASP MASVS 2 | Storage, crypto, auth, network, platform, code, resilience and privacy for iOS and Android |
| MVSP | All 25 controls, split into what the code can show and what is company process |
| NIST SP 800-63B-4 | Password length (15 alone, 8 with MFA), no composition rules or forced rotation, blocklists, at most 100 failed attempts, and session timeouts per level (AAL2: 24 hours overall, 1 hour idle; AAL3: 12 hours, 15 minutes) |
| OWASP Top 10 lists | Web Top 10:2025, API Security Top 10 (2023) and Top 10 for LLM Applications (2025), as a coverage map |

The catalogs are in [`skills/security-baseline/references/`](skills/security-baseline/references/).

## Most common in AI-built apps

From the catalogs, these show up most often in vibe-coded projects:

1. Database rules left open: Supabase tables without RLS, Firebase in test mode.
2. Secret keys in the browser bundle: service-role keys, AI provider keys, payment secret keys.
3. Authorisation only in the UI, with API routes that check nothing.
4. Records loaded by ID without checking who owns them.
5. Sign-in with no rate limit per account, no MFA option, and user enumeration in error messages.
6. Server-side fetches of user-supplied URLs with no block on internal addresses.
7. File uploads trusted by extension, including SVG served inline.
8. AI features that render model output as HTML or links, or give the model tools and private data in one context.
9. Dependencies the model suggested without checking they exist or are the right package.
10. CI workflows using unpinned third-party actions with broad permissions.

## How it works

The skill is a `SKILL.md` with the method and rules, plus six catalogs the agent loads on
demand, so only the relevant parts take up context. Large projects can be split across
subagents, one catalog each. Every AFFECTED item must have a concrete path through the code,
and the agent re-reads it before reporting. Severity reflects real reach: an issue any anonymous
user can trigger ranks above one that needs an admin or a guessed random ID.

## Thanks

The two-account check (sign in as a second user and try to read the first user's rows) comes from a suggestion by Michael Sosa.

## Contributing

New incidents are welcome. Add one entry to the matching catalog in this form:

```text
- **Name (year):** the root cause in one line. Check: what to look for in code.
```

Mark details the vendor has not confirmed as reported, and link a public write-up in the pull
request. Keep entries short: the catalog is a checklist, not a history.

## Licence

MIT. See [LICENSE](LICENSE).
