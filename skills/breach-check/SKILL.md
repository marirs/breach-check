---
name: breach-check
description: Audits a codebase, including AI-generated (vibe-coded) apps, against the root causes of real past breaches and attacks (GitLab, Okta, Storm-0558, Snowflake, Optus, MOVEit, Capital One, Log4Shell, SolarWinds, xz, Salesloft Drift, EchoLeak, Tea, TikTok, StrandHogg and more) across web apps, APIs, sign-in and sessions, multi-tenant isolation, injection, secrets, supply chain, CI, AI features, desktop apps and iOS/Android apps. This skill should be used when asked to check a project for known vulnerabilities, compare code with past breaches or attacks, run a breach-driven security review, or check whether an incident in the news could happen to us.
---

# Breach check

Check a codebase for the mistakes that caused real, public breaches. Each catalog entry names
the incident, its root cause in one line, and what to look for in code. The output is a verdict
per entry with file:line evidence, so the owner sees which known failures cannot happen here
and which can.

## Catalogs

Load only the catalogs that match the project's surfaces:

| File | Covers |
|---|---|
| `references/auth-sessions.md` | password reset, account setup, sessions, signing keys, SSO, passkeys, MFA and OTP, credential stuffing, CSRF |
| `references/access-control.md` | IDOR/BOLA, row-level security, front-end-only checks, setup and admin re-entry, tenant isolation, mass assignment, role escalation, share links, caches, data scoping in reports and AI |
| `references/injection-input.md` | SQL and NoSQL injection, template injection, SSRF, path traversal, archives and zip bombs, file uploads (SVG), XSS, third-party scripts, exports, log and SIEM output, mail headers, memory-unsafe parsers |
| `references/secrets-supply-ci.md` | committed secrets, keys in front-end bundles, hallucinated packages, cookie and signing keys, secrets in logs and URLs, encryption at rest, backups, exposed databases and buckets, TLS verification, integration tokens, licence signing, dependencies, build and release tampering, CI |
| `references/ai.md` | prompt injection, agents with production access, exfiltration through AI output, agent and MCP tools, AI runtimes, data sent to AI vendors, trusting AI output |
| `references/mobile.md` | iOS and Android apps and their backends: cloud backends (Firebase), keys in binaries, local storage, TLS, deep links and WebViews, exported components, SDKs, location and privacy, push, biometrics, memory-unsafe parsing |

## Method

1. **Map the project.** List the repositories, languages, frameworks and databases, and which surfaces exist: web pages, public API, mobile apps, desktop app, background jobs, integrations that call out, AI features, CI and the release pipeline. Pick the catalogs that apply.
2. **Split the work.** For a large project, give each catalog to its own read-only subagent with the repository paths and the catalog file. Run small projects in one pass.
3. **Check every entry:**
   - Find the equivalent code paths by concept (routes and their guards, queries, outbound URL fetches, file paths, token checks), not only by name.
   - Read the real handler and follow the data from input to effect.
   - Give one verdict:
     - **NOT AFFECTED**: cite the file:line that proves it (the check, the scoping, the escaping).
     - **AFFECTED**: file:line, the concrete attack steps through our code, and a severity (Critical, High, Medium, Low).
     - **UNCLEAR**: what would settle it (a deployed config value, a proxy rule, an owner decision about intended behaviour).
     - **N/A**: only when the surface does not exist (no mobile app, no AI feature).
4. **Settle deployment questions.** Many findings turn on what is deployed: whether a key in the repo is the one in production, whether a proxy forwards unknown hosts, whether accounts are sitting in a setup state. Check these read-only on the hosts (compare hashes, count rows) without printing secrets or personal data, and only with the owner's yes for production.
5. **Confirm access-control findings live, with two accounts.** When a local or test instance runs, create two test users (in two tenants too, for a multi-tenant app). As user B, request user A's records by ID through the UI routes, the API and any public database key the front end ships (Supabase anon key, Firebase config). Any row of A's that B can read or change is AFFECTED, whatever the code review said. Use test accounts and test data only.
6. **Verify before reporting.** Re-read the code for every AFFECTED item yourself. Drop anything that needs an ability the attacker does not have, or that a guard higher up already stops.
7. **Report.** Write the full report to the scratchpad, one section per entry. In chat, list only AFFECTED and UNCLEAR items, ranked by severity, each with file:line, one line of impact, and the fix as a question for the owner. Call out anything live and exploitable today first, with the smallest safe stopgap.

## Rules

- Stay read-only unless the owner asks for fixes: no builds, test runs or database writes during an audit. A release may be using the machine.
- Never print a secret or a password. Report a found secret by file:line and type only. Compare deployed secrets with repo values by hash.
- Never query or change production data without the owner's yes.
- No theoretical findings: every AFFECTED item has a concrete path through our code.
- Fixes are proposals for the owner. A fix changes only what the finding needs.
- Rank by real reach: an issue only an admin can trigger, or one that needs a guessed random UUID, ranks below one any signed-in or anonymous user can reach. In multi-tenant products, anything one tenant can do to another or to the platform ranks up.
- Check edition and platform parity: a protection present in one edition, app or platform (web vs mobile, iOS vs Android, group SSO vs site SSO) and missing in another is a finding.

## Keeping the catalogs current

When a new incident makes the news, add an entry to the matching catalog: the name and year,
the root cause in one line, and "Check:" with what to look for in code. Mark details the vendor
has not confirmed as reported. Keep entries short: the catalog is a checklist, not a history.
