---
name: security-baseline
description: Screens an application against the main requirements of security standards and expected behaviour, with a verdict and file:line evidence per check, mapped to OWASP ASVS 5.0, MASVS 2, MVSP, NIST SP 800-63B-4 and the OWASP Top 10 lists (web 2025, API 2023, LLM 2025). Covers browser and session behaviour such as the back button after logout or sign-in, caching of signed-in pages, logout across tabs, session timeouts, cookies, security headers, error pages, rate limits and account recovery. Static and read-only by default; browser checks run only on a test instance the owner approves. The result is screening guidance, not a certification or a completed questionnaire. This skill should be used when asked for a security baseline, a standards-based security review (ASVS, MASVS, MVSP, NIST, OWASP Top 10), a pre-release or customer-readiness security check, or questions like "can you go back into the app after logout". For checks drawn from past breaches and incidents, use breach-check.
---

# Security baseline

Screen an application against the standards customers and auditors ask about, and against the
behaviour users expect from a secure app. Each check gets a verdict with evidence, mapped to the
chapter, control group or control it comes from.

The catalogs are screening guidance. Each lists the checks most worth running in code for a
chapter or control, not every requirement of the standard. The result is not a completed
standards assessment, a certification or an answer to a vendor security questionnaire. Coverage
is claimed only for the requirements actually checked; every other requirement of a standard
stays UNVERIFIED.

This skill complements `breach-check`, which works from incidents and failure patterns. Run both
for a wider review: `breach-check` looks for known ways apps get broken, this skill screens
against the standards and the expected behaviour.

## Catalogs

| File | Covers |
|---|---|
| `references/web-behaviour.md` | back button after logout and sign-in, caching of signed-in pages, logout across tabs and devices, timeouts, session rotation, cookies, form fields, security headers, clickjacking, error pages, debug surfaces, open redirects, CORS, rate limits, account recovery |
| `references/owasp-asvs.md` | ASVS 5.0 chapters V1 to V17 for web apps and APIs |
| `references/owasp-masvs.md` | MASVS 2 control groups for iOS and Android apps |
| `references/mvsp.md` | the 25 MVSP controls, with which ones code can show and which are process |
| `references/nist-800-63b.md` | NIST passwords, rate limits, and session and reauthentication timeouts per assurance level |
| `references/owasp-top10.md` | OWASP Top 10:2025, API Security Top 10 (2023) and Top 10 for LLM Applications (2025) as a coverage map |

## Method

1. **Scope.** List the surfaces (web, API, mobile, desktop, AI features). Ask the owner for the targets: the ASVS level (L1 for any app, L2 for apps holding business or personal data, L3 for high-assurance apps) and the NIST authenticator assurance level (AAL). Do not infer the AAL from the factors in use: password plus MFA does not by itself make AAL2, because each AAL also sets requirements for authenticator types, verifiers, protocols and the authenticator lifecycle. If the owner names no AAL, check the level-independent NIST items and mark the level-specific ones UNVERIFIED. Load the catalogs that apply. `web-behaviour.md` applies to every app with a browser UI.
2. **Code checks.** For each check, find where the behaviour is implemented (middleware, guards, response headers, session store, templates, config) and read it. Verdicts:
   - **PASS**: the file:line that implements it.
   - **FAIL**: file:line, what happens instead, and the impact.
   - **PARTIAL**: what is covered and what is missing (for example a limit enforced in the page but not on the server).
   - **UNVERIFIED**: the evidence needed is not available; name it (a reverse proxy or CDN config, production settings, a repository not provided, a test that was not run, a live check that was not approved).
   - **PROCESS**: a company process the code cannot show (MVSP training, pen tests, physical access). Say which of two states the evidence supports: "policy documented" (a policy or runbook in view, with its path) or "evidence it operates" (records that the process ran, such as a dated pen-test report, training records or a restore-test log). A policy file alone is "policy documented". With neither, list it for the owner.
   - **N/A**: the surface does not exist.
3. **Live checks need the owner's approval.** Static review is the default. A browser or HTTP check runs only after the owner explicitly approves, in chat, all of: the target instance (local or test, never production), the test accounts and test data, and the actions allowed, including any writes such as creating test users or submitting forms. Then confirm the behaviour checks with those accounts only: sign in, sign out, press Back, reload, idle past the timeout, open a second tab, read response headers with `curl -sI`. Record what was seen. Stay within what was approved. Without approval, the live part of a check is UNVERIFIED.
4. **Verify before reporting.** Re-read the code for every FAIL and PARTIAL. A check that a reverse proxy or framework default satisfies is a PASS when that config or framework version is in view as evidence; otherwise it is UNVERIFIED, naming the config to look at.
5. **Report in chat.** List FAIL and PARTIAL items ranked by severity, each with file:line, the chapter or control it maps to (for example "ASVS V7", "MVSP 2.3", "NIST AAL2 inactivity", "API4"), one line of impact and the fix as a question for the owner. Then UNVERIFIED items with the evidence each needs, and PROCESS items with their state. Then a coverage line per standard that counts only what was checked, for example "MVSP: 12 checked (8 pass, 3 fail, 1 partial), 6 process (2 policy documented), 7 unverified", and the NIST requirements assessed and against which AAL. Write a full report file (grouped by catalog, one row per check) only when the owner asks for one, at the path the owner names or, if none is named, in the current project's folder.

## Rules

- Static and read-only unless the owner asks for more: no code changes, migrations, requests to a running instance or production access during a review.
- Never print secrets or passwords, in tool output or in the report. Live checks use the approved test accounts and synthetic test data only, and record status codes, headers and the minimum identifiers that show a result, never response bodies with another user's data, cookies or tokens.
- Quote a standard's exact requirement number only after checking it in the standard version named; otherwise cite the chapter, control group or control.
- A limit enforced only in the browser is a FAIL or PARTIAL: the server must enforce every rule.
- Fixes are proposals for the owner. A fix changes only what the finding needs.
