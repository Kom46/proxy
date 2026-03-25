FROM alpine:3.19

RUN apk add --no-cache fail2ban iptables ip6tables && \
    mkdir -p /var/run/fail2ban /var/lib/fail2ban

COPY jail.local /etc/fail2ban/jail.local
COPY filter.d/  /etc/fail2ban/filter.d/
COPY tests/     /tests/

CMD ["fail2ban-server", "-f", "-x", "--logtarget", "STDOUT", "start"]
