FROM ubuntu/squid:latest

RUN apt-get update && apt-get install -y --no-install-recommends \
    apache2-utils \
    curl \
  && rm -rf /var/lib/apt/lists/*

COPY squid.conf /etc/squid/squid.conf
COPY update-blocklist.sh /usr/local/bin/update-blocklist.sh
RUN chmod +x /usr/local/bin/update-blocklist.sh

# Create empty blocklist so squid starts even if download fails
RUN touch /etc/squid/blocklist-domains.txt

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
