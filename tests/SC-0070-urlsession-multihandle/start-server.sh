#!/bin/bash
# Run as root in a throwaway container: makes a certificate, adds it to the system store and starts server.py on
# 127.0.0.1:8443. Needs openssl, python3, ca-certificates and curl or bash's /dev/tcp. Prints the server's PID.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; d=$(mktemp -d)
openssl req -x509 -newkey rsa:2048 -nodes -days 2 -keyout "$d/key.pem" -out "$d/cert.pem" -subj /CN=localhost \
  -addext "subjectAltName=IP:127.0.0.1,DNS:localhost" 2>/dev/null
cp "$d/cert.pem" /usr/local/share/ca-certificates/sc0070.crt
update-ca-certificates >/dev/null 2>&1
python3 "$here/server.py" 8443 "$d/cert.pem" "$d/key.pem" >/dev/null 2>&1 < /dev/null &
pid=$!
for _ in $(seq 50); do if (exec 3<>/dev/tcp/127.0.0.1/8443) 2>/dev/null; then echo "$pid"; exit 0; fi; sleep 0.1; done
echo "server did not start" >&2; exit 1
