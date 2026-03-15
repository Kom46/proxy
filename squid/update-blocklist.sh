#!/bin/sh
curl -fsSL https://antifilter.download/list/domains.lst \
  -o /etc/squid/blocklist-domains.txt || true
