# Routing

## Fundamentals

- Route selection uses most-specific prefix (longest prefix match), then platform-specific priority.
- Every route needs: destination, next hop/target, owner, purpose, failover.
- Avoid duplicate/overlapping routes with unclear intent.

## Static routing

Use for small/stable topologies. Risks: manual drift, slow failover, scaling pain.
Controls: IaC-managed, documented, tested after changes.

## BGP

Use for hybrid connectivity, dynamic failover, multi-homed edges.

Key design points:
- ASN plan (private/public as appropriate).
- eBGP/iBGP role explicit.
- Prefix filters on import/export; deny by default.
- Max-prefix limits.
- Attributes: local preference (outbound preference), AS-path prepending, MED (hint), communities.
- Timers/BFD for fast detection where supported.
- Graceful restart/maintenance policy understood.

Anti-patterns:
- accepting default/full routes without filters;
- no max-prefix;
- asymmetric paths untested;
- relying on MED across providers without agreement.

## OSPF

Use for on-prem/internal dynamic routing.

Key design points:
- Area design (backbone area 0, non-backbone areas).
- Link costs reflect capacity/intent.
- Summarization at boundaries.
- Stub/NSSA where appropriate.
- Passive interfaces on non-router segments.

## Troubleshooting

- Check route table effective routes.
- Verify next hop reachability/ARP/ND.
- Compare control plane (BGP/OSPF state) and data plane (actual forwarding).
- Look for asymmetric path and MTU blackhole.
- Capture on both sides.
