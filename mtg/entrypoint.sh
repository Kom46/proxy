#!/bin/sh
set -e

SECRET="${MTPROTO_SECRET:?MTPROTO_SECRET is required}"

ARGS="run $SECRET --bind 0.0.0.0:3443"

if [ -n "$MTPROTO_TAG" ]; then
    echo "[mtg] Sponsored channel tag: $MTPROTO_TAG"
    ARGS="$ARGS --telegram-proxy-tag $MTPROTO_TAG"
fi

exec /usr/local/bin/mtg $ARGS
