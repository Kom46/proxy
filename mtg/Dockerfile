FROM 9seconds/mtg:2 AS mtg-bin
FROM alpine:3.19
COPY --from=mtg-bin /mtg /usr/local/bin/mtg
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
