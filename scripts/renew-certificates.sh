#!/bin/bash

set -euo pipefail
umask 077

PROJECT="/home/labadmin/secure-homelab"
CERT_DIR="$PROJECT/certificates"
CA_CONTAINER="homelab-step-ca"
PROXY_CONTAINER="homelab-reverse-proxy"

cd "$PROJECT"

echo "[$(date -Is)] Checking certificate expiration"

if [[ "${1:-}" != "--force" ]]; then
    if openssl x509 -in "$CERT_DIR/wildcard.crt" \
        -noout -checkend 172800; then
        echo "Certificate is valid for more than 48 hours."
        exit 0
    fi
fi

echo "Starting certificate renewal"

docker exec "$CA_CONTAINER" step ca renew \
    --force \
    --ca-url https://localhost:9000 \
    --root /home/step/certs/root_ca.crt \
    /home/step/certs/wildcard-new.crt \
    /home/step/secrets/wildcard-new.key

TMP=$(mktemp -d "$CERT_DIR/.renew.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

docker cp \
    "$CA_CONTAINER:/home/step/certs/wildcard-new.crt" \
    "$TMP/wildcard.crt"

openssl verify \
    -CAfile "$CERT_DIR/root_ca.crt" \
    -untrusted "$CERT_DIR/intermediate_ca.crt" \
    "$TMP/wildcard.crt"

if [ "$(grep -c 'BEGIN CERTIFICATE' "$TMP/wildcard.crt")" -eq 1 ]; then
    cat "$TMP/wildcard.crt" \
        "$CERT_DIR/intermediate_ca.crt" \
        > "$TMP/fullchain.crt"
else
    cp "$TMP/wildcard.crt" "$TMP/fullchain.crt"
fi

cp "$CERT_DIR/wildcard.crt" "$TMP/old-wildcard.crt"
cp "$CERT_DIR/fullchain.crt" "$TMP/old-fullchain.crt"

install -m 644 "$TMP/wildcard.crt" "$CERT_DIR/wildcard.crt"
install -m 644 "$TMP/fullchain.crt" "$CERT_DIR/fullchain.crt"

if ! docker exec "$PROXY_CONTAINER" nginx -t ||
   ! docker exec "$PROXY_CONTAINER" nginx -s reload; then
    install -m 644 "$TMP/old-wildcard.crt" "$CERT_DIR/wildcard.crt"
    install -m 644 "$TMP/old-fullchain.crt" "$CERT_DIR/fullchain.crt"
    echo "Deployment failed. Previous certificates restored."
    exit 1
fi

openssl x509 -in "$CERT_DIR/wildcard.crt" \
    -noout -serial -dates

echo "[$(date -Is)] Certificate renewal successful"
