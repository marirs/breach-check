# breach-check

An agent skill that checks your codebase against the root causes of real, public breaches and
reports, for each one, whether your code has the same mistake, with file:line evidence.

It works with Claude Code, OpenAI Codex, Kimi Code and any agent that reads the open `SKILL.md`
skill format.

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

In Claude Code you can also call it directly: `/breach-check:breach-check` when installed as a
plugin, or `/breach-check` when copied into `~/.claude/skills`. In Kimi Code it is
`/skill:breach-check`.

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

## What it checks

| Catalog | Examples of the incidents behind the checks |
|---|---|
| Sign-in and sessions | GitLab reset to a second email (2023), Host-header reset poisoning, Okta HAR session tokens (2023), Citrix Bleed (2023), Microsoft Storm-0558 signing key (2023), nOAuth, Okta bcrypt 72-byte bypass (2024), Snowflake (2024), 23andMe (2023), Uber MFA fatigue (2022), Instagram reset-code brute force (2019), SIM swaps |
| Access control and tenants | Optus (2022), Parler (2021), Peloton (2021), Confluence and ScreenConnect setup bypasses, Next.js middleware bypass (2025), Azure Cosmos DB ChaosDB (2021), ChatGPT cache leak (2023), Lovable missing RLS (2025), Base44 (2025), GitHub mass assignment (2012), front-end-only authorisation |
| Injection and input | MOVEit SQL injection (2023), NoSQL operator injection, Equifax Struts (2017), Confluence OGNL (2022), Log4Shell (2021), Capital One SSRF (2019), ProxyLogon (2021), Zip Slip, WinRAR (2025), zip bombs and XXE, SVG uploads, British Airways Magecart (2018), polyfill.io (2024), CSV formula injection |
| Secrets, supply chain and CI | Toyota key on GitHub (2022), Codecov (2021), passwords in logs at Facebook, Twitter and GitHub, LastPass backups (2022), open MongoDB and ClickHouse databases, Microsoft SAS token (2023), Salesloft Drift (2025), keys in front-end bundles, SolarWinds (2020), 3CX (2023), xz-utils (2024), Shai-Hulud npm worm (2025), slopsquatting, tj-actions (2025), Dropbox GitHub phishing (2022) |
| AI features | EchoLeak in Microsoft 365 Copilot (2025), Slack AI (2024), GitHub MCP and Supabase MCP agent flows (2025), the Amazon Q extension prompt (2025), Replit agent deleting a production database (2025), Ollama "Probllama" (2024), Air Canada chatbot ruling (2024) |
| Mobile (iOS and Android) | Tea Firebase bucket (2025), open Firebase databases, keys in app binaries, TikTok deep link to WebView (2022), custom-scheme OAuth interception, StrandHogg (2019), Dirty Stream (2024), session-replay SDKs (2019), Grindr and Strava location (2018), XcodeGhost (2015), SpinOk (2023), FORCEDENTRY (2021), libwebp (2023) |

Each entry is one line of root cause and one line of what to check, for example:

```text
- GitLab CVE-2023-7028 (2023): the password reset accepted an array of emails and mailed the
  reset link to an unverified, attacker-supplied address as well. Check: every reset, invite,
  magic-link, email-change and setup flow sends only to the stored, verified address ...
```

The catalogs are in [`skills/breach-check/references/`](skills/breach-check/references/).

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

## Contributing

New incidents are welcome. Add one entry to the matching catalog in this form:

```text
- **Name (year):** the root cause in one line. Check: what to look for in code.
```

Mark details the vendor has not confirmed as reported, and link a public write-up in the pull
request. Keep entries short: the catalog is a checklist, not a history.

## Licence

MIT. See [LICENSE](LICENSE).
