# ICANN

## Scope

ICANN coordinates the unique identifier systems of the Internet, especially:

- DNS root coordination and root-zone management arrangements.
- Generic top-level domain policy and registry/registrar operations.
- Registered-domain naming rules and reserved names.
- Internationalized domain name policy and guidelines.
- Domain registration data policy and access.
- New gTLD and aftercare policies relevant to software systems.

ICANN policy affects names, delegations, and registration operations. It does
not define HTTP, SMTP, DNS wire protocol behavior, or application semantics.

## Authoritative sources

- ICANN: <https://www.icann.org/>
- ICANN resources and policies: <https://www.icann.org/resources/pages/>
- ICANN IDN guidance: search the ICANN resource pages for current IDN guidelines.
- Root-zone information: <https://www.iana.org/domains/root>

Use ICANN policy documents, resolutions, and contractual program documents
where they apply. Do not substitute registrar marketing pages for policy.

## Publication and status model

ICANN outputs include consensus policies, temporary specifications, board
resolutions, registry agreements, registrar contractual obligations, and
implementation guidance. Documents can be proposed, adopted, effective,
superseded, or rescinded.

Check:

- exact policy or resolution identifier;
- effective date and transition period;
- applicability to the relevant TLD and registry/registrar;
- current version and superseding documents;
- relationship to IETF protocol specifications.

## Version and citation rules

Cite:

```text
ICANN <policy/resolution title>, <identifier>, effective date, section, URL,
retrieval date.
```

For domain-name rules, distinguish:

- DNS protocol constraints from IETF;
- identifier assignment from IANA;
- registration and delegation policy from ICANN;
- registry or registrar implementation details.

## Common mistakes

- Treating ICANN policy as an IETF protocol requirement.
- Assuming every TLD applies identical registration rules.
- Assuming a registered domain is DNS-resolvable or configured for email.
- Treating domain ownership or RDAP data as proof of content or sender
  authorization.
- Assuming IDN registration approval guarantees browser or mail-client support.
- Treating legacy WHOIS output as a complete or lawful data source.
- Confusing the domain in an email address with the envelope sender used for
  SPF.

## Cross-body relationships

- IETF defines DNS, IDNA, and RDAP protocol behavior.
- IANA performs root-zone management and maintains protocol registries.
- Unicode supplies IDNA character and normalization rules.
- WHATWG URL and HTML define browser processing of domains and IDs.
- W3C and WHATWG do not define domain registration policy.
- Email authentication and BIMI depend on DNS data but do not derive sender
  authority from ICANN registration alone.

## Related skills

- `network` — DNS topology, resolution, and operational troubleshooting.
- `bimi` — BIMI DNS records, domain alignment, and rollout.
- `identity-auth-architect` — domain-bound identities and certificate names.
- `web-backend` — canonical hosts, redirects, and multi-tenant domains.
- `devsecops` — least-privilege domain and certificate operations.
