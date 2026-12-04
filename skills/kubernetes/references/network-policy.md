# Network Policy

## Default stance

Default deny ingress and egress in every application namespace; explicitly allow
required flows.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
spec:
  podSelector: {}
  policyTypes: ["Ingress", "Egress"]
```

## Allow rules

- Allow DNS egress to kube-dns/CoreDNS only as needed.
- Allow app-to-app flows by label selectors and ports.
- Allow egress to specific external CIDRs/FQDN policies if CNI supports.
- Restrict ingress from ingress controller namespace/pods only.

## Exposure

- TLS at ingress; WAF/rate limiting for public endpoints.
- Internal services use ClusterIP; avoid NodePort/LoadBalancer by default.
- Service mesh/mTLS for east-west encryption and identity when justified.
- Protect cloud metadata endpoints from pods where CNI/platform supports.
