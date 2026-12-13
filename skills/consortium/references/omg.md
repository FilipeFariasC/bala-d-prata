# OMG

## Scope

The Object Management Group publishes modeling and enterprise integration
specifications, including:

- UML for software and system modeling.
- SysML for systems engineering.
- BPMN for business process models.
- DDS for data-centric publish/subscribe systems.
- CORBA and IIOP for distributed object interoperability.
- MOF, XMI, and OCL for metamodels, model exchange, and constraints.

Use OMG specifications for model semantics and interoperability, not as a
replacement for executable design or test evidence.

## Authoritative sources

- OMG specifications: <https://www.omg.org/spec/>
- OMG standards information: <https://www.omg.org/>
- Formal specification documents are published under dated `formal/` URLs.

Use the formal specification version and its normative profiles. Working
drafts, beta versions, and presentations are secondary.

## Publication and status model

OMG work progresses through requests and drafts toward formal specifications.
Specifications can be revised, amended, or adopted by ISO/IEC as international
standards. Conformance can be partial: implementers may support a subset that
must be declared explicitly.

Check:

- exact specification name and version;
- formal versus beta status;
- amendments and corrigenda;
- profiles or conformance points;
- ISO/IEC adoption where contractually relevant.

## Version and citation rules

Cite:

```text
OMG <title> v<version>, <clause>, <date>, URL, retrieval date.
```

For model exchange, include XMI version and mapping rules. For BPMN, record the
supported conformance subclass and element subset. For DDS, record QoS policies,
transport bindings, and profiles actually supported.

## Common mistakes

- Treating diagrams as normative models without element semantics.
- Assuming all tools implement the same UML or BPMN subset.
- Confusing a modeling notation with an executable protocol.
- Treating XMI output from different tools as automatically interchangeable.
- Claiming DDS conformance without QoS and transport interoperability tests.
- Assuming CORBA concepts map directly to modern object models or APIs.

## Cross-body relationships

- ISO/IEC can adopt OMG specifications as international standards.
- W3C XML and XML Schema support XMI and other XML-based encodings.
- IETF transport and security protocols can carry OMG-defined interactions.
- OASIS enterprise vocabularies can represent processes modeled with BPMN.
- Design patterns provide implementation structure; OMG models describe system
  structure and behavior.

## Related skills

- `design-patterns` — turning modeled responsibilities into maintainable code.
- `documentation` — diagrams, ADRs, and model documentation.
- `rpc` — distributed contract and messaging boundaries.
- `design-patterns` integration and enterprise pattern references.
- `testing` — model-validation and tool-interoperability evidence.
