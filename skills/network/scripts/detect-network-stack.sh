#!/bin/sh
# Detect network architecture/IaC/config signals. Read-only; no network; no installs.
# Usage: detect-network-stack.sh [directory]

set -eu

usage() {
  echo "Usage: $0 [directory]" >&2
  exit 2
}

[ $# -le 1 ] || usage
root=${1:-.}
[ -d "$root" ] || { echo "Error: not a directory: $root" >&2; exit 2; }
cd "$root"

echo "== network stack =="

# IaC / ecosystems
[ -f package.json ] && echo "ecosystem: node"
[ -f go.mod ] && echo "ecosystem: go"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "ecosystem: python"
ls *.tf >/dev/null 2>&1 && echo "iac: terraform"
[ -d terraform ] && echo "iac: terraform-dir"
[ -d ansible ] && echo "iac: ansible-dir"
find . -maxdepth 3 \( -name 'playbook*.yml' -o -name 'playbook*.yaml' \) 2>/dev/null | head -n 1 | grep -q . && echo "iac: ansible" || true
[ -f Chart.yaml ] || [ -d charts ] && echo "iac: helm"
[ -d k8s ] || [ -d kubernetes ] || [ -d manifests ] && echo "iac: kubernetes-manifests"

# Cloud/network resources (text signals)
echo "== network resource signals =="
for pat in 'aws_vpc' 'aws_subnet' 'aws_route_table' 'aws_security_group' 'aws_nat_gateway' 'aws_internet_gateway' 'aws_lb' 'aws_alb' 'aws_vpn_' 'aws_dx_' 'aws_customer_gateway' 'aws_ec2_transit_gateway' 'azurerm_virtual_network' 'azurerm_subnet' 'azurerm_network_security_group' 'azurerm_route_table' 'azurerm_lb' 'azurerm_application_gateway' 'azurerm_firewall' 'azurerm_vpn_gateway' 'azurerm_express_route' 'google_compute_network' 'google_compute_subnetwork' 'google_compute_firewall' 'google_compute_router' 'google_compute_vpn' 'google_compute_interconnect' 'google_compute_forwarding_rule' 'digitalocean_vpc' 'digitalocean_firewall' 'digitalocean_loadbalancer' 'cloudflare_record' 'cloudflare_tunnel' 'cloudflare_load_balancer'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

# Nginx / proxies
echo "== nginx/proxy =="
find . -type f \( -name 'nginx.conf' -o -name '*.nginx' -o -name '*.conf' \) -not -path '*/node_modules/*' -not -path '*/.git/*' 2>/dev/null | grep -i nginx | head -n 20 || true
for pat in 'proxy_pass' 'upstream ' 'grpc_pass' 'limit_req' 'limit_conn' 'proxy_cache' 'ssl_certificate' 'server_name' 'listen 443' 'proxy_set_header X-Forwarded'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

# Routing / BGP / OSPF / VPN
echo "== routing/hybrid =="
for pat in 'bgp' 'BGP' 'ospf' 'OSPF' 'frr' 'bird' 'wireguard' 'ipsec' 'strongswan' 'openvpn' 'route-map' 'prefix-list' 'neighbor ' 'AS[0-9]'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

# DNS
echo "== dns =="
for pat in 'zone "' 'IN A ' 'IN CNAME' 'IN AAAA' 'dnssec' 'DNSSEC' 'route53' 'cloudflare_record' 'google_dns' 'azurerm_dns'; do
  count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

# Kubernetes network objects
echo "== kubernetes =="
for pat in 'kind: NetworkPolicy' 'kind: Ingress' 'kind: Gateway' 'calico' 'cilium' 'flannel'; do
  count=$(grep -RIn --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -- "$pat" . 2>/dev/null | wc -l | tr -d '[:space:]')
  if [ "$count" != "0" ]; then
    echo "signal: $pat=$count"
  fi
done

# CIDR / exposure
echo "== cidr/exposure =="
cidr_count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv '([0-9]{1,3}\.){3}[0-9]{1,3}/[0-9]{1,2}' . 2>/dev/null | wc -l | tr -d '[:space:]')
echo "cidr_ipv4_mentions: $cidr_count"
open_count=$(grep -RInE --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv '0\.0\.0\.0/0|::/0' . 2>/dev/null | wc -l | tr -d '[:space:]')
echo "open_cidr_mentions: $open_count"

echo "== files =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -E 'nginx|proxy_pass|aws_vpc|azurerm_virtual_network|google_compute_network|NetworkPolicy|bgp|ospf|wireguard|ipsec|dns' . 2>/dev/null | head -n 60 || echo "no obvious network files found"

echo "== tests/docs =="
grep -RIl --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=vendor --exclude-dir=.venv -E 'network|connectivity|dns|failover|nginx|firewall' test tests spec e2e docs 2>/dev/null | head -n 40 || echo "no network test/doc files found"

echo "== done =="
