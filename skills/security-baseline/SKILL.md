---
name: security-baseline
description: Checks an application against security standards and expected behaviour, with a pass or fail and file:line evidence per check, mapped to OWASP ASVS 5.0, OWASP MASVS 2, MVSP, NIST SP 800-63B-4 and the OWASP Top 10 lists (web 2025, API 2023, LLM 2025). Covers browser and session behaviour such as the back button after logout or sign-in, caching of signed-in pages, logout across tabs, session timeouts, cookies, security headers, error pages, rate limits and account recovery, by reading code and, when a running instance exists, testing it in a browser. This skill should be used when asked for a security baseline, standards or compliance-style security review (ASVS, MASVS, MVSP, NIST, OWASP Top 10), a pre-release or customer-readiness security check, or questions like "can you go back into the app after logout".
---

# Security baseline

Check an application against the standards customers and auditors ask about, and against the
behaviour users expect from a secure app. Each check gets a verdict with evidence, mapped to the
standard it comes from, so the report doubles as an answer to a vendor security questionnaire.

This skill complements `breach-check`, which works from real incidents. Run both for a full
review: `breach-check` finds the known ways apps get broken, this skill shows coverage against
the standards and the expected behaviour.

## Catalogs

| File | Covers |
|---|---|
| `references/web-behaviour.md` | back button after logout and sign-in, caching of signed-in pages, logout across tabs and devices, timeouts, session rotation, cookies, form fields, security headers, clickjacking, error pages, debug surfaces, open redirects, CORS, rate limits, account recovery |
| `references/owasp-asvs.md` | ASVS 5.0 chapters V1 to V17 for web apps and APIs |
| `references/owasp-masvs.md` | MASVS 2 control groups for iOS and Android apps |
| `references/mvsp.md` | the 25 MVSP controls, with which ones are code and which are process |
| `references/nist-800-63b.md` | NIST passwords, rate limits, and session and reauthentication timeouts per assurance level |
| `references/owasp-top10.md` | OWASP Top 10:2025, API Security Top 10 (2023) and Top 10 for LLM Applications (2025) as a coverage map |

## Method

1. **Scope.** List the surfaces (web, API, mobile, desktop, AI features) and pick the target level: ASVS L1 for any app, L2 for apps holding business or personal data (the usual B2B SaaS target), L3 for high-assurance apps; NIST AAL2 for password plus MFA sign-in. Load the catalogs that apply. `web-behaviour.md` applies to every app with a browser UI.
2. **Code checks.** For each check, find where the behaviour is implemented (middleware, guards, response headers, session store, templates, config) and read it. Verdicts:
   - **PASS**: the file:line that implements it.
   - **FAIL**: file:line, what happens instead, and the impact.
   - **PARTIAL**: what is covered and what is missing (for example a limit enforced in the page but not on the server).
   - **PROCESS**: a company process the code cannot show (MVSP training, pen tests, physical access); list it for the owner.
   - **N/A**: the surface does not exist.
3. **Live checks.** When a local or test instance runs, confirm the behaviour checks in a browser with test accounts only: sign in, sign out, press Back, reload, idle past the timeout, open a second tab, read response headers with `curl -sI`. Record what was seen. Never run live checks against production or with real customer accounts, and never submit forms with real credentials.
4. **Verify before reporting.** Re-read the code for every FAIL and PARTIAL. A check that a reverse proxy or framework default already satisfies is a PASS, with that config as the evidence.
5. **Report.** Write the full report to the scratchpad, grouped by catalog, each row with the standard reference (for example "ASVS V7", "MVSP 2.3", "NIST AAL2 inactivity", "API4"). In chat, list FAIL and PARTIAL items ranked by severity, each with file:line, the standard it maps to, one line of impact, and the fix as a question for the owner. Then a short coverage line per standard (for example "MVSP: 17 pass, 3 fail, 5 process").

## Rules

- Read-only unless the owner asks for fixes: no code changes, migrations or production access during a review.
- Never print secrets or passwords; use test accounts and test data for live checks.
- Quote a standard's exact requirement number only after checking it in the standard; otherwise cite the chapter or control group.
- A limit enforced only in the browser is a FAIL or PARTIAL: the server must enforce every rule.
- Fixes are proposals for the owner. A fix changes only what the finding needs.
