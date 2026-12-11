# SOAP envelopes and faults

## SOAP 1.1 vs 1.2

| Aspect | SOAP 1.1 | SOAP 1.2 |
|---|---|---|
| Envelope namespace | `http://schemas.xmlsoap.org/soap/envelope/` | `http://www.w3.org/2003/05/soap-envelope` |
| Content-Type | `text/xml` | `application/soap+xml` |
| Action | `SOAPAction` header | `action` parameter or WS-Addressing `Action` |
| Header target | `actor` | `role` |
| mustUnderstand value | `1` / `0` | `true` / `false` |
| Fault | `faultcode`, `faultstring`, `faultactor`, `detail` | `Code`, `Reason`, `Node`, `Role`, `Detail` |
| Fault codes | `VersionMismatch`, `MustUnderstand`, `Client`, `Server` | adds `DataEncodingUnknown`; uses `Sender`/`Receiver` |

Pick one version per endpoint. Reject mismatched envelope namespaces instead of
trying to normalize messages.

## Envelope anatomy

```xml
<env:Envelope xmlns:env="http://www.w3.org/2003/05/soap-envelope"
              xmlns:ord="urn:example:orders:v2">
  <env:Header>
    <wsa:Action xmlns:wsa="http://www.w3.org/2005/08/addressing">
      urn:GetOrder
    </wsa:Action>
  </env:Header>
  <env:Body>
    <ord:getOrderRequest>
      <ord:orderId>ord_123</ord:orderId>
    </ord:getOrderRequest>
  </env:Body>
</env:Envelope>
```

Rules:

- `Envelope` is the root; `Header` is optional; `Body` is required.
- Header blocks are metadata: security, addressing, correlation, routing.
- A `mustUnderstand` header must be processed or the message must fail with a
  `MustUnderstand` fault.
- `actor`/`role` may target a header to an intermediary; `ultimateReceiver` is
  the final endpoint.
- Validate the body element against the WSDL/XSD contract before dispatch.
- Keep prefixes local; namespace URIs define identity.

## WS-Addressing

- Use `Action` to identify the operation and `To`/`ReplyTo`/`FaultTo` for
  routing where the profile requires it.
- Validate endpoint references; do not follow arbitrary returned addresses
  (SSRF risk).
- Bind addressing headers to endpoint policy; reject unexpected required
  headers.

## Encoding and style

- Prefer document/literal wrapped body elements.
- Avoid `rpc/encoded` and section 5 encoding in new integrations.
- Do not infer types from `xsi:type` outside the schema contract; validate it.
- Preserve whitespace where the schema says it is significant; normalize only
  when the contract permits.

## MTOM/XOP

- Use MTOM for binary attachments; avoid large base64 text in the body.
- XOP references must resolve to included attachments; reject dangling or
  unreferenced attachments.
- Limit attachment count/size/total message size and scan for malware.
- Store attachments outside the webroot with generated names.

## Faults

SOAP 1.1:

```xml
<soap:Fault>
  <faultcode>soap:Client</faultcode>
  <faultstring>Invalid order id</faultstring>
  <faultactor>urn:example:orders</faultactor>
  <detail>
    <ord:ValidationFault xmlns:ord="urn:example:orders:v2">
      <ord:field>orderId</ord:field>
    </ord:ValidationFault>
  </detail>
</soap:Fault>
```

SOAP 1.2:

```xml
<env:Fault>
  <env:Code>
    <env:Value>env:Sender</env:Value>
    <env:Subcode>
      <env:Value>ord:InvalidOrderId</env:Value>
    </env:Subcode>
  </env:Code>
  <env:Reason>
    <env:Text xml:lang="en">Invalid order id</env:Text>
  </env:Reason>
  <env:Detail>
    <ord:ValidationFault xmlns:ord="urn:example:orders:v2"/>
  </env:Detail>
</env:Fault>
```

Guidelines:

- Define application faults and subcodes in XSD.
- Map authn, authz, validation, not-found, conflict, and backend failure
  consistently across operations.
- Include stable, safe detail elements; omit secrets, stack traces, SQL,
  internal hosts, and certificate material.
- Log a correlation id internally; include it in the fault only if policy
  allows.
- Document the HTTP status mapping, commonly `500` for faults and sometimes
  `400` for sender faults at gateways.

## Review checklist

- [ ] SOAP version and content type consistent with the endpoint contract.
- [ ] Envelope namespace correct; header targets and mustUnderstand handled.
- [ ] Action/WS-Addressing validated; returned addresses never blindly followed.
- [ ] Bodies validated against schema before dispatch.
- [ ] Faults typed, stable, safe, and documented.
- [ ] MTOM attachment limits and scanning enforced.
