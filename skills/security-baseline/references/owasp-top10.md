# OWASP Top 10 lists: web (2025), API (2023), LLM (2025)

Use these as a coverage map: every category is a heading in the report, answered by the
detailed checks in the other catalogs. The Top 10 lists are awareness documents, not standards
to pass. A category counts as covered only by the checks actually run for it; say which, and
mark the category UNVERIFIED when none were run.

## OWASP Top 10:2025 (web applications)

- **A01 Broken Access Control:** object, function and tenant-level checks on every request; SSRF now sits here. See `owasp-asvs.md` V8.
- **A02 Security Misconfiguration:** defaults, debug, headers, exposed admin surfaces, cloud storage and database exposure. See `web-behaviour.md`.
- **A03 Software Supply Chain Failures:** dependencies, build tools, CI actions, packages and their maintainers, provenance. See MVSP 2.6 and 3.5.
- **A04 Cryptographic Failures:** weak algorithms, keys in code, missing encryption at rest and in transit, disabled certificate checks.
- **A05 Injection:** SQL, NoSQL, OS command, template, LDAP, XSS. See ASVS V1.
- **A06 Insecure Design:** missing threat modelling, business-logic flaws, abuse cases not designed for.
- **A07 Authentication Failures:** credential stuffing, weak passwords, MFA gaps, session handling. See `nist-800-63b.md`.
- **A08 Software or Data Integrity Failures:** unsigned updates, unsafe deserialisation, untrusted CI artefacts.
- **A09 Security Logging and Alerting Failures:** missing security events, no alerting, logs open to tampering or full of secrets.
- **A10 Mishandling of Exceptional Conditions:** errors that fail open, leak details, or leave state half-changed.

## OWASP API Security Top 10 (2023)

- **API1 Broken Object Level Authorization:** records by id without an ownership check.
- **API2 Broken Authentication:** weak token handling, no rate limits on credentials.
- **API3 Broken Object Property Level Authorization:** mass assignment and over-exposed fields in responses.
- **API4 Unrestricted Resource Consumption:** no size, rate or cost limits (exports, AI calls, uploads, pagination).
- **API5 Broken Function Level Authorization:** admin endpoints reachable by ordinary users.
- **API6 Unrestricted Access to Sensitive Business Flows:** automation of sign-up, purchase, invite or voting flows.
- **API7 Server Side Request Forgery:** user-supplied URLs fetched by the server.
- **API8 Security Misconfiguration:** CORS, verbose errors, missing TLS, default settings.
- **API9 Improper Inventory Management:** old API versions, debug and staging endpoints still exposed.
- **API10 Unsafe Consumption of APIs:** trusting data from third-party APIs without validation, redirects followed blindly.

## OWASP Top 10 for LLM Applications (2025)

- **LLM01 Prompt Injection:** untrusted text (documents, web pages, emails) steering the model.
- **LLM02 Sensitive Information Disclosure:** the model revealing data the user may not see.
- **LLM03 Supply Chain:** models, adapters, datasets and model servers from untrusted sources.
- **LLM04 Data and Model Poisoning:** tampered training or retrieval data.
- **LLM05 Improper Output Handling:** model output rendered as HTML, run as code or used in queries without checks.
- **LLM06 Excessive Agency:** tools and permissions beyond what the feature needs; no human confirmation for writes.
- **LLM07 System Prompt Leakage:** secrets or rules in the system prompt that the model can be talked into revealing.
- **LLM08 Vector and Embedding Weaknesses:** retrieval that mixes tenants or users, poisoned embeddings.
- **LLM09 Misinformation:** output presented as fact without verification.
- **LLM10 Unbounded Consumption:** no limits on tokens, requests or cost per user.
