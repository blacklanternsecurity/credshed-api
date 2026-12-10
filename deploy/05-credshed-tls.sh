#!/bin/sh
# Runs from the nginx image's /docker-entrypoint.d/ before nginx starts.
# If deploy/credshed.crt and deploy/credshed.key are not both present, generate a
# self-signed pair there (same paths nginx.conf reads). To use your own certificate,
# put it at those two paths; this script then leaves it alone.
set -eu

dir=/opt/credshed/deploy
crt="$dir/credshed.crt"
key="$dir/credshed.key"

if [ -s "$crt" ] && [ -s "$key" ]; then
    echo "$0: using the existing TLS pair in $dir"
    exit 0
fi

cn="${CREDSHED_TLS_CN:-$(hostname)}"
umask 077
openssl req -x509 -newkey rsa:3072 -sha256 -nodes -days 825 \
    -subj "/CN=$cn" -addext "subjectAltName=DNS:$cn" \
    -keyout "$key" -out "$crt" 2>/dev/null
chmod 644 "$crt"
echo "$0: generated a self-signed TLS pair for CN=$cn in $dir"
