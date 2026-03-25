#!/bin/sh
# Run fail2ban-regex against fixture logs and assert expected match counts.
# Usage (inside container): sh /tests/run.sh
# Usage (via compose):       docker compose run --rm fail2ban sh /tests/run.sh
set -e

PASS=0
FAIL=0
FILTER_DIR=/etc/fail2ban/filter.d
TESTS_DIR="$(cd "$(dirname "$0")" && pwd)"

# check <description> <filter-name> <logfile> <expected-matched>
check() {
    desc="$1"
    filter="$FILTER_DIR/$2.conf"
    logfile="$TESTS_DIR/$3"
    expected="$4"

    output=$(fail2ban-regex "$logfile" "$filter" 2>&1)
    matched=$(echo "$output" | awk '/^Lines:/{print $4}')

    if [ "$matched" = "$expected" ]; then
        printf 'PASS  %s  (%s matched)\n' "$desc" "$matched"
        PASS=$((PASS + 1))
    else
        printf 'FAIL  %s  (expected %s, got %s)\n' "$desc" "$expected" "$matched"
        echo "--- fail2ban-regex output ---"
        echo "$output"
        echo "-----------------------------"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== fail2ban filter tests ==="
echo ""

check "squid-auth: matches 407 lines"          squid-auth squid-auth.log 3
check "wireguard:  matches invalid initiations" wireguard  wireguard.log  4

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
