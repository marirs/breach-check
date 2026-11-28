# Secrets, infrastructure, supply chain and CI

## Secrets and data at rest

- **Uber (2022), Toyota T-Connect (2022), Codecov (2021):** credentials sat in scripts, a public repository for years, or a Docker image. Check: git history (`git log -p -S`) for keys, tokens, private keys and passwords; config files in the repo hold placeholders only; real values come from the host or a secret store.
- **Secrets in front-end bundles (common in AI-built apps):** service-role database keys, AI provider keys and payment secret keys shipped in client JavaScript, often through `NEXT_PUBLIC_`/`VITE_` variables. Check: built bundles and environment prefixes; only publishable keys reach the browser; AI calls go through the server.
- **Committed signing seeds:** a value in the repo's config became the cookie or token signing key, so anyone with the repo could forge sessions. Check: what each key is derived from, that the app refuses an empty or default value at boot, and (by hash, never printed) that deployed hosts do not use the repo value.
- **Facebook (2019), Twitter (2018), GitHub (2018), Robinhood (2019):** passwords were written to logs in plain text. Check: request logging, error reports and audit rows never carry passwords, tokens, codes or API keys; keys never travel in URLs, where proxies and status fields record them.
- **LastPass (2022):** a developer's home machine was compromised and encrypted vault backups were taken; old accounts had weak key-derivation settings. Check: what backups contain, whether they are encrypted, their file modes, retention and who can read them; secrets in the database encrypted with a key kept outside it; KDF parameters for password-derived keys.
- **MongoDB ransom wave (2017), Elasticsearch leaks, DeepSeek ClickHouse (2025):** databases were reachable from the internet without auth. Check: database bind addresses, auth enabled, firewall rules, admin UIs not public.
- **Open S3 buckets (Accenture and Verizon, 2017) and Microsoft AI research SAS token (2023):** storage links or buckets granted far more than intended. Check: bucket policies, signed URL scope and expiry, public download gates.
- **Salesloft Drift (2025) and Heroku/Travis CI GitHub OAuth tokens (2022):** stored tokens for connected apps were stolen from the integration and used to pull customer data. Check: integration credentials encrypted at rest, never returned to the browser, redacted in logs and status fields, least-privilege scopes, rotation on staff change or incident.
- **Cloudflare (2023):** tokens exposed in the Okta breach were not rotated, and were used months later. Check: there is a rotation procedure for every stored credential and it was run after the last incident.
- **TLS verification turned off:** clients set "accept invalid certificates" to talk to self-signed appliances, so anyone on the path collected the credentials. Check: `danger_accept_invalid_certs`, `verify=False`, custom trust managers; allow self-signed only per integration, opt-in, with a pinned certificate.

## Licensing and release integrity

- **Forged licences (common in self-hosted products):** offline keys checked with a symmetric key compiled into the binary, or licence server answers not signed. Check: licences signed with an asymmetric key the product only verifies; server answers signed and the public key pinned.
- **SolarWinds SUNBURST (2020) and 3CX (2023):** the build system or a build input was tampered with and signed releases shipped malware. Check: who can change build machines and release buckets; deploy scripts verify the sha256 or signature in the build record before installing; every downloadable package is signed, and checksums are not stored only beside the files they protect.

## Dependencies

- **xz-utils CVE-2024-3094 (2024), event-stream (2018), ua-parser-js (2021), Shai-Hulud npm worm (2025), SAP npm packages (2026, reported):** a dependency or its maintainer account was compromised. Check: lockfiles committed and used (`--locked`, `npm ci`); git dependencies pinned to a commit; install scripts in the toolchain; `cargo audit`/`cargo deny` or `npm audit` in CI; tools like `npx <tool>` pinned to a version and run without the shell's secrets in the environment.
- **Slopsquatting (2024-2025 research):** AI assistants suggest package names that do not exist, and attackers register them. Check: every newly added dependency exists, is the intended project, has real history and maintainers, and is pinned.
- **Dependency confusion (Alex Birsan, 2021; PyTorch torchtriton, 2022):** a public package with an internal package's name won the resolver. Check: private names are scoped or registries are pinned per package.
- **Unpatched known flaws (Equifax 2017; SAP NetWeaver and Commerce Cloud 2025-2026):** a known CVE stayed unpatched, and attackers moved within days of the patch. Check: dependency versions against advisories; a patch process with a time target.

## CI and source hosting

- **CircleCI (2023), tj-actions/changed-files CVE-2025-30066 (2025):** a compromised CI vendor or action read or printed secrets. Check: third-party actions pinned by commit SHA; a `permissions:` block on every workflow; no `pull_request_target` with checkout of PR code; secrets never written to `GITHUB_ENV` or logs; self-hosted runners not used for fork PRs.
- **Dropbox (2022), SAP "Project Granite" (2026, reported):** phished or stolen GitHub credentials and tokens gave access to source, and reportedly to change it. Check: fine-grained tokens with expiry, branch protection with required review, signed commits or tags, SSO and MFA for the org, deploy keys read-only, tokens on build machines scoped to one repo.
