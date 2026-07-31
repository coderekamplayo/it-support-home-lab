#!/usr/bin/env bash
#
# network-diagnostics.sh
# Linux network diagnostics for Tier 1/2 IT support home-lab triage.
#
# Checks:
#   1. Active IPv4 interface addresses (ip addr)
#   2. ICMP reachability to public DNS (ping 8.8.8.8)
#   3. DNS name resolution (nslookup google.com)
#

set -u

PASS_COUNT=0
FAIL_COUNT=0

print_header() {
  echo ""
  echo "============================================================"
  echo "  Linux Network Diagnostics"
  echo "  Host     : $(hostname)"
  echo "  Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
  echo "============================================================"
}

print_section() {
  echo ""
  echo "------------------------------------------------------------"
  echo "  $1"
  echo "------------------------------------------------------------"
}

mark_pass() {
  echo "[PASS] $1"
  PASS_COUNT=$((PASS_COUNT + 1))
}

mark_fail() {
  echo "[FAIL] $1"
  FAIL_COUNT=$((FAIL_COUNT + 1))
}

# ---------------------------------------------------------------------------
# 1. Active IPv4 network interface addresses
# ---------------------------------------------------------------------------
check_ipv4_addresses() {
  print_section "Active IPv4 Interface Addresses"

  if ! command -v ip >/dev/null 2>&1; then
    mark_fail "'ip' command not found. Install iproute2."
    return
  fi

  # List non-loopback IPv4 addresses with interface names
  local ipv4_output
  ipv4_output=$(ip -4 addr show scope global 2>/dev/null | awk '
    /^[0-9]+:/ { iface=$2; sub(/:$/, "", iface) }
    /inet / { print "  Interface: " iface "  Address: " $2 }
  ')

  if [[ -z "${ipv4_output}" ]]; then
    echo "No global IPv4 addresses found. Full ip addr output:"
    ip addr
    mark_fail "No active global IPv4 addresses detected."
  else
    echo "Active IPv4 addresses:"
    echo "${ipv4_output}"
    mark_pass "IPv4 interface addresses retrieved via 'ip addr'."
  fi
}

# ---------------------------------------------------------------------------
# 2. ICMP gateway / public DNS connectivity
# ---------------------------------------------------------------------------
check_icmp_connectivity() {
  print_section "ICMP Connectivity (8.8.8.8)"

  if ! command -v ping >/dev/null 2>&1; then
    mark_fail "'ping' command not found."
    return
  fi

  if ping -c 2 8.8.8.8 >/tmp/netdiag-ping.out 2>&1; then
    cat /tmp/netdiag-ping.out
    mark_pass "ICMP reachability to 8.8.8.8 succeeded."
  else
    cat /tmp/netdiag-ping.out
    mark_fail "ICMP reachability to 8.8.8.8 failed."
  fi

  rm -f /tmp/netdiag-ping.out
}

# ---------------------------------------------------------------------------
# 3. DNS name resolution audit
# ---------------------------------------------------------------------------
check_dns_resolution() {
  print_section "DNS Name Resolution (google.com)"

  if ! command -v nslookup >/dev/null 2>&1; then
    mark_fail "'nslookup' command not found. Install dnsutils (or bind-utils)."
    return
  fi

  if nslookup google.com >/tmp/netdiag-dns.out 2>&1; then
    cat /tmp/netdiag-dns.out
    # Confirm an Address line exists beyond the server section
    if grep -Eqi '^Address:[[:space:]]*[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' /tmp/netdiag-dns.out \
       || grep -Eqi 'Name:[[:space:]]*google\.com' /tmp/netdiag-dns.out; then
      mark_pass "DNS resolution for google.com succeeded."
    else
      mark_fail "nslookup returned output but no clear A-record result for google.com."
    fi
  else
    cat /tmp/netdiag-dns.out
    mark_fail "DNS resolution for google.com failed."
  fi

  rm -f /tmp/netdiag-dns.out
}

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
print_summary() {
  print_section "Report Summary"
  echo "  Passed : ${PASS_COUNT}"
  echo "  Failed : ${FAIL_COUNT}"
  echo ""

  if [[ "${FAIL_COUNT}" -eq 0 ]]; then
    echo "Overall status: HEALTHY"
    echo "============================================================"
    return 0
  else
    echo "Overall status: ATTENTION REQUIRED"
    echo "============================================================"
    return 1
  fi
}

main() {
  print_header
  check_ipv4_addresses
  check_icmp_connectivity
  check_dns_resolution
  print_summary
}

main
exit $?
