#!/bin/bash
# Run as root in a throwaway container: names 127.0.0.1 sc0083.test in /etc/hosts and starts server.py on port 8083.
# Needs python3. Prints the server's PID.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
grep -q sc0083.test /etc/hosts || echo "127.0.0.1 sc0083.test" >> /etc/hosts
python3 "$here/server.py" 8083 >/dev/null 2>&1 < /dev/null &
pid=$!
for _ in $(seq 50); do if (exec 3<>/dev/tcp/127.0.0.1/8083) 2>/dev/null; then echo "$pid"; exit 0; fi; sleep 0.1; done
echo "server did not start" >&2; exit 1
