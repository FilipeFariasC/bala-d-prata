# IEEE

## Scope

IEEE standards used in software engineering include:

- **POSIX / IEEE 1003.1** — portable operating system and shell interfaces.
- **IEEE 754** — binary and decimal floating-point representation and behavior.
- **IEEE 802** — Ethernet, Wi-Fi, bridging, VLANs, and related network layers.
- **IEEE 1588** — precision time synchronization.
- Other IEEE standards for systems, software engineering, data, and testing.

Select the exact IEEE standard needed. "IEEE compliant" is not a meaningful
claim without a standard number and edition.

## Authoritative sources

- IEEE Standards Association: <https://standards.ieee.org/>
- IEEE Xplore standards and drafts: <https://ieeexplore.ieee.org/>
- IEEE 802 LAN/MAN standards: <https://standards.ieee.org/ieee/802/>
- POSIX information: <https://standards.ieee.org/ieee/1003.1/>

Use the published standard or an authorized freely available page. Treat
summaries, vendor documents, and copied tables as secondary sources.

## Publication and status model

IEEE documents can be published as standards, drafts, amendments, corrigenda,
or revisions. A standard may be reaffirmed, withdrawn, or superseded. ISO/IEC
may adopt an IEEE standard as an international standard with a separate
identifier, such as POSIX and ISO/IEC 9945.

Check:

- exact standard identifier, for example `IEEE Std 1003.1-2017`;
- edition or revision year;
- approved amendments and corrigenda;
- whether the document is active, withdrawn, or superseded;
- whether an identical ISO/IEC adoption is the contractually relevant text.

## Version and citation rules

Cite:

```text
IEEE Std <number>-<year>, <clause/section>, title, edition/amendment,
access date.
```

For POSIX, state the exact edition required by the project. Do not assume the
latest edition is deployed or that every platform implements every option.

For floating-point work, pin the IEEE 754 edition and the language/runtime
mapping; language specifications may adopt a subset or add their own rules.

## Common mistakes

- Saying "POSIX" without the edition and required option groups.
- Assuming a Bashism is POSIX shell behavior.
- Treating IEEE 802 as one protocol instead of a family with distinct parts.
- Ignoring amendments and corrigenda that change normative text.
- Assuming an IEEE standard mandates an application protocol or API design.
- Treating an ISO adoption as automatically available in the local runtime.

## Cross-body relationships

- POSIX text behavior interacts with Unicode locale, encoding, and character
  classification standards.
- IEEE 802 networks carry IETF IP, ICMP, DNS, and application protocols.
- ISO/IEC adoptions can be the contractual form of an IEEE standard.
- POSIX interfaces support the `shell` skill's portable script rules but do not
  define a specific shell product's extensions.

## Related skills

- `shell` — POSIX shell authoring and portable command-line behavior.
- `network` — network topology and protocol operation above the link layer.
- `java`, `golang` — language/runtime floating-point and concurrency behavior.
- `testing` — portable behavior and platform-matrix verification.
