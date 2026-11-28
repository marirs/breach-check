# MVSP (Minimum Viable Secure Product)

MVSP is a vendor-neutral baseline for B2B software, written by security teams at Google,
Salesforce, Okta, Slack and others, published at https://mvsp.dev under CC0. It has 25 controls
in four groups; this file follows the current release on that site. Each entry summarises the
control and the checks worth running, as screening guidance: read the control text on the site
before claiming it is met, and report a control as checked only for the parts actually checked.

Controls marked *process* are about the company, not the code. Report them as PROCESS with their
state: "policy documented" when a policy or runbook is in view, "evidence it operates" only when
records show the process ran (a dated report, a log, training records), and otherwise "ask the
owner".

## 1. Business controls

- **1.1 External vulnerability reports** *(process + code)*: a published vulnerability disclosure policy that sets the testing scope and gives legal safe harbour and contact details, plus documented procedures to triage and fix reports, replies within a reasonable time, and fixes in line with 3.4. Check: `/.well-known/security.txt` (RFC 9116) or a `SECURITY.md` is evidence of a security contact only. Neither file shows that a policy with scope and safe harbour exists or that reports are handled: report the contact as found, and the policy and its operation as PROCESS unless the policy text (for example the page a `Policy:` line in `security.txt` links to) is in view.
- **1.2 Customer testing** *(process)*: customers or their delegates may test the product on request, on a production-like environment that holds no production data.
- **1.3 Self-assessment** *(process)*: an MVSP self-assessment against the latest release, at least yearly.
- **1.4 External testing** *(process)*: a penetration test by an outside firm at least yearly.
- **1.5 Training** *(process)*: role-specific security training.
- **1.6 Compliance** *(process)*: the standards and laws that apply (for example PCI DSS, ISO 27001, SOC 2, data localisation).
- **1.7 Incident handling** *(process)*: affected parties are notified of breaches of sensitive data within 72 hours of discovery.
- **1.8 Data handling** *(process)*: storage media holding unencrypted production data are sanitised (NIST SP 800-88 or equivalent).

## 2. Application design controls

- **2.1 Single Sign-On**: SSO through modern, maintained standard protocols (SAML, OIDC) for all customers at no extra cost. Check: SSO exists in every edition and plan; it binds to issuer and subject (see breach-check's nOAuth entry).
- **2.2 HTTPS-only**: HTTP redirects to HTTPS; TLS configuration scanned; `Strict-Transport-Security` with a long max-age; authentication cookies `Secure`.
- **2.3 Security Headers**: a minimally permissive CSP; framing controls (`frame-ancestors` or `X-Frame-Options`); caching disabled for sensitive pages and APIs. See `web-behaviour.md`.
- **2.4 Password policy** (when passwords exist beside SSO): no character-set limits; maximum length of at least 64; no secret questions as the only reset; email verification of a password change; the current password needed to change it; salted memory-hard or CPU-hard hashing (Argon2id, scrypt, bcrypt); lockout or brute-force protection; no default passwords.
- **2.5 Security libraries**: modern frameworks that escape output and sanitise input by default. Check: template autoescape, parameterised queries, no hand-rolled crypto.
- **2.6 Dependency Patching**: dependencies maintained; security updates rated medium or higher patched on a schedule; anything in CISA's Known Exploited Vulnerabilities list first. Check: lockfiles, an audit tool in CI, update cadence in git history.
- **2.7 Logging**: authentication events, create/read/update/delete on users and objects, security setting changes, and the vendor's own access to customer data are logged with user id, IP, timestamp, action and object, kept at least 30 days.
- **2.8 Encryption**: sensitive data encrypted in transit and at rest, including online storage and backups.

## 3. Application implementation controls

- **3.1 List of data**: a maintained list of the sensitive data types the product processes.
- **3.2 Data flow diagram**: an up-to-date diagram of how sensitive data flows and where it is stored.
- **3.3 Vulnerability prevention**: developer guidance against authorisation bypass, insecure sessions, injection (including prompt injection), XSS, CSRF and unsafe handling of untrusted data. Check the code for each class; breach-check covers them in depth.
- **3.4 Time to fix vulnerabilities**: material vulnerabilities patched within 90 days of discovery, actively exploited ones first, with a bulletin when customers must act.
- **3.5 Build and release process**: version control and a consistent build that produces provenance (SLSA Build Level 1); no credentials in source code.

## 4. Operational controls

- **4.1 Physical access** *(process)*: layered physical controls for facilities holding customer data.
- **4.2 Logical access**: access to sensitive data limited to those with a need; stale accounts and grants removed; regular access reviews; MFA for remote access to customer data or production. Check: admin and support roles in the code, MFA enforcement for platform admins, how production access is granted.
- **4.3 Sub-processors** *(process + code)*: a list of third parties with customer-data access, assessed yearly. Check the code for every outbound service that receives customer data (email, AI, analytics, storage).
- **4.4 Backup and Disaster recovery**: backups in a different location; recovery plans tested at least yearly. Check: backup scripts, where they write, retention, encryption, a documented restore test.
