# Unicode

## Scope

The Unicode Standard and its reports define text representation and behavior:

- Character encoding and code point semantics.
- Normalization forms.
- Bidirectional algorithm and text direction.
- Word, grapheme, sentence, and line segmentation.
- Collation and locale-sensitive sorting.
- Case mapping, properties, regular expressions, and security guidance.
- IDNA compatibility processing and emoji behavior.
- CLDR locale data used by internationalization libraries.

Text behavior is part of the contract when identifiers, search, sorting,
validation, or display depend on it.

## Authoritative sources

- Unicode versions: <https://www.unicode.org/versions/>
- Unicode Technical Reports: <https://www.unicode.org/reports/>
- Unicode Standard: <https://www.unicode.org/standard/standard.html>
- CLDR: <https://cldr.unicode.org/>
- ICU: <https://icu.unicode.org/>

Use the report number and revision corresponding to the declared Unicode
version. Do not rely on a language runtime's internal tables without recording
their source version.

## Publication and status model

The Unicode Standard is released in versions. UAX and UTS documents are revised
and carry version numbers; some are stable with formal stability policies,
others remain under active review. CLDR and ICU have independent release versions.

Check:

- Unicode version;
- UAX/UTS number and revision;
- applicable stability policy;
- CLDR/ICU version used by the runtime;
- platform or library overrides.

## Version and citation rules

Cite:

```text
Unicode Standard v<version> or UAX/UTS #<number> revision <version>,
<section>, retrieved <date>.
```

For application behavior, also record:

- runtime and library versions;
- ICU/CLDR version;
- locale identifiers;
- normalization and collation settings;
- exact test strings.

## Common mistakes

- Comparing strings without normalization when the domain requires canonical
  equivalence.
- Treating code point count as user-perceived character count.
- Assuming regex `.`, word boundaries, or case folding are language-neutral.
- Ignoring bidirectional text in logs, labels, and user interfaces.
- Assuming sort order is stable across CLDR versions and locales.
- Treating IDNA2003 and IDNA2008/UTS #46 behavior as identical.
- Validating identifiers with a platform's default case rules.
- Using Unicode property data from an unrecorded runtime version.

## Cross-body relationships

- Ecma-402 exposes Unicode/CLDR behavior through ECMAScript APIs.
- IETF IDNA specifications define protocol rules; UTS #46 provides compatibility
  processing for newer Unicode versions.
- ICANN sets IDN registration policy; Unicode defines character behavior.
- W3C internationalization guidance and WHATWG URL/HTML algorithms depend on
  Unicode normalization and encoding rules.
- POSIX locale behavior may lag current Unicode data.
- IANA language subtag registry supplies BCP 47 subtags used with CLDR locales.

## Related skills

- `web-frontend` — user-facing text, direction, and accessibility.
- `web-backend` — validation, storage, and search behavior.
- `shell` — locale-sensitive portable scripts.
- `testing` — regression strings and locale matrices.
- `identity-auth-architect` — identifier normalization and comparison.
