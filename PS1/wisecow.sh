#!/usr/bin/env bash
# Adapted from nyrahul/wisecow (Apache-2.0).
# Replaced the shared FIFO with socat and corrected HTTP responses.
set -euo pipefail
export PATH="$PATH:/usr/games"
export LC_ALL=C

if [[ "${1:-}" == "--request" ]]; then
    read -r -t 5 method path version || exit 0
    while IFS= read -r -t 5 header; do
        [[ "$header" == $'\r' || -z "$header" ]] && break
    done

    if [[ "$method" != GET && "$method" != HEAD ]]; then
        status="405 Method Not Allowed"
        body="Method not allowed"
    elif wisdom=$(fortune | cowsay | sed 's/\&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'); then
        status="200 OK"
        body="<pre>$wisdom</pre>"
    else
        status="500 Internal Server Error"
        body="Wisecow unavailable"
    fi

    printf 'HTTP/1.1 %s\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: %d\r\nConnection: close\r\n' "$status" "${#body}"
    [[ "$status" != "405 Method Not Allowed" ]] || printf 'Allow: GET, HEAD\r\n'
    printf '\r\n'
    [[ "$method" == HEAD ]] || printf '%s' "$body"
    exit 0
fi

echo "Wisecow listening on port 4499"
exec socat -T 10 "TCP-LISTEN:4499,bind=${BIND_ADDRESS:-0.0.0.0},reuseaddr,fork" "EXEC:$(realpath "$0") --request"
