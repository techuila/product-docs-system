#!/usr/bin/env bash
# check-domain.sh — Check domain name availability.
#
# Usage:
#   check-domain.sh example.com [example.io brand.app ...]
#
# Strategy: query RDAP (https://rdap.org) first — a registered domain
# returns HTTP 200, an available one returns 404. If RDAP can't answer
# (no RDAP server for that TLD), fall back to `whois` text parsing.
#
# Output: one line per domain — "<domain>  AVAILABLE | REGISTERED | UNKNOWN"
# Exit code is always 0; read the printed status.

set -u

check_rdap() {
  local domain="$1"
  local code
  code=$(curl -s -m 8 -o /dev/null -w "%{http_code}" \
    -H "Accept: application/rdap+json" \
    "https://rdap.org/domain/${domain}" 2>/dev/null)
  case "$code" in
    404) echo "AVAILABLE" ;;
    200) echo "REGISTERED" ;;
    *)   echo "UNKNOWN" ;;
  esac
}

check_whois() {
  local domain="$1"
  local out
  out=$(whois "$domain" 2>/dev/null)
  if [ -z "$out" ]; then
    echo "UNKNOWN"
    return
  fi
  if echo "$out" | grep -qiE 'no match|not found|no data found|no entries found|status:[[:space:]]*free|domain not found'; then
    echo "AVAILABLE"
  elif echo "$out" | grep -qiE 'creation date|registrar:|registry expiry|domain name:'; then
    echo "REGISTERED"
  else
    echo "UNKNOWN"
  fi
}

if [ "$#" -eq 0 ]; then
  echo "usage: check-domain.sh <domain> [domain ...]" >&2
  exit 0
fi

for domain in "$@"; do
  domain=$(echo "$domain" | tr '[:upper:]' '[:lower:]' | sed -E 's#^https?://##; s#/.*$##')
  status=$(check_rdap "$domain")
  if [ "$status" = "UNKNOWN" ] && command -v whois >/dev/null 2>&1; then
    status=$(check_whois "$domain")
  fi
  printf '%-32s %s\n' "$domain" "$status"
done
