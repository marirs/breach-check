---
name: breach-check
description: Audits a codebase, including AI-generated (vibe-coded) apps, against the root causes of public breaches and attacks, research demonstrations and recurring failure patterns (GitLab, Okta, Storm-0558, Snowflake, Optus, MOVEit, Capital One, Log4Shell, SolarWinds, xz, Salesloft Drift, EchoLeak, Tea, TikTok, StrandHogg and more) across web apps, APIs, sign-in and sessions, multi-tenant isolation, injection, secrets, supply chain, CI, AI features, desktop apps and iOS/Android apps. A static, read-only review by default, with file:line verdicts for the inspected scope. This skill should be used when asked to check a project for known vulnerabilities, compare code with past breaches or attacks, run a breach-driven security review, or check whether an incident in the news could happen to us. For a review against standards (OWASP ASVS, MASVS, MVSP, NIST 800-63B, OWASP Top 10) or browser session behaviour, use security-baseline.
---

# Breach check

Check a codebase for the mistakes behind public security failures. The catalogs hold three kinds
of entry: incidents (a named breach or CVE), research demonstrations (a flaw shown by
researchers) and failure patterns (a mistake found across many apps). Each entry gives the root
cause in one line and what to look for in code. Details a vendor has not confirmed are marked as
reported.

The output is one verdict per entry with file:line evidence. A verdict covers only the code,
configuration and evidence inspected. NOT AFFECTED means the inspected code has the protection;
it does not prove the failure is impossible in parts of the deployment the review did not see.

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

1. **Map the project.** List the repositories, languages, frameworks and databases, and which surfaces exist: web pages, public API, mobile apps, desktop app, background jobs, integrations that call out, AI features, CI and the release pipeline. Pick the catalogs that apply. Note what is out of view (deployed configuration, proxy rules, cloud consoles, other repositories): these are the scope limits of every verdict.
2. **Split the work.** For a large project, give each catalog to its own read-only subagent with the repository paths, the catalog file and these rules. Run small projects in one pass.
3. **Check every entry:**
   - Find the equivalent code paths by concept (routes and their guards, queries, outbound URL fetches, file paths, token checks), not only by name.
   - Read the real handler and follow the data from input to effect.
   - Give one verdict:
     - **NOT AFFECTED**: cite the file:line that shows the protection (the check, the scoping, the escaping) in the inspected code.
     - **AFFECTED**: file:line, the concrete attack steps through the code, and a severity (Critical, High, Medium, Low).
     - **UNCLEAR**: what evidence would settle it (a deployed config value, a proxy rule, an owner decision about intended behaviour, a live check).
     - **N/A**: only when the surface does not exist (no mobile app, no AI feature).
   - An entry whose surface exists but whose code was not inspected, or only in part (a catalog not loaded, a repository not provided, a subagent that did not finish), is **UNCLEAR (not reviewed)** with the reason. It is never NOT AFFECTED or N/A.
4. **Settle deployment questions.** Many findings turn on what is deployed: whether a key in the repo is the one in production, whether a proxy forwards unknown hosts, whether accounts sit in a setup state. Ask the owner for that evidence. Run a read-only command on a host (compare hashes, count rows) only after the owner approves that host and that command, and print no secrets or personal data. Without approval, the item stays UNCLEAR with the command that would settle it.
5. **Live checks need the owner's approval.** Static review is the default. A live check (for example the two-account test below) runs only after the owner explicitly approves, in chat, all of: the target instance (local or test, never production), the test accounts and test data, and the actions allowed, including any writes such as creating test users. Stay within what was approved; ask again before anything else. Without approval, list the live checks that would settle an item.
   - **Two-account test** (access control): with two owner-approved test accounts holding synthetic records only, as user B, request user A's records by ID through the UI routes, the API and any public database key the front end ships (Supabase anon key, Firebase config). Record only the status code and the minimum identifier needed to show access (for example a record id or a row count); never print response bodies, cookies or tokens. Any row of A's that B can read or change is AFFECTED, whatever the code review said.
6. **Verify before reporting.** Re-read the code for every AFFECTED item yourself. Drop anything that needs an ability the attacker does not have, or that a guard higher up already stops.
7. **Report in chat.** First anything live and exploitable today, with the smallest safe stopgap. Then the AFFECTED and UNCLEAR items ranked by severity, each with file:line, one line of impact and the fix as a question for the owner. Then one line with the counts of NOT AFFECTED, UNCLEAR (not reviewed) and N/A entries, and the scope limits from step 1. The entry-by-entry list with the evidence for each NOT AFFECTED verdict is given in chat when the owner asks for it. Write a full report file (one section per entry) only when the owner asks for one, at the path the owner names or, if none is named, in the current project's folder.

## Rules

- Static and read-only unless the owner asks for more: no code changes, builds, test runs, requests to a running instance or database writes during an audit. A release may be using the machine.
- Never print a secret or a password, in tool output or in the report. Search with commands that return only paths and line numbers (see the first entry in `references/secrets-supply-ci.md`), or with a local scanner whose output is redacted. Report a found secret by file:line and type only. Compare a deployed secret with a repo value by hash, on the host, with the owner's approval.
- Never change production data and never run live checks against production. Read production state only through a command the owner approved in step 4.
- No theoretical findings: every AFFECTED item has a concrete path through the code.
- Fixes are proposals for the owner. A fix changes only what the finding needs.
- Rank by real reach: an issue only an admin can trigger, or one that needs a guessed random UUID, ranks below one any signed-in or anonymous user can reach. In multi-tenant products, anything one tenant can do to another or to the platform ranks up.
- Check edition and platform parity: a protection present in one edition, app or platform (web and mobile, iOS and Android, organisation SSO and workspace SSO, free and paid plans) and missing in another is a finding.

## Keeping the catalogs current

When a new incident makes the news, add an entry to the matching catalog: the name and year,
the root cause in one line, and "Check:" with what to look for in code. Mark details the vendor
has not confirmed as reported. Keep entries short: the catalog is a checklist, not a history.
