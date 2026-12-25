#!/usr/bin/env bash

if [[ $# -ne 1 || ! "$1" =~ ^https?:// ]]; then
    echo "Usage: $0 <http-or-https-url>"
    exit 2
fi

protocols="=http,https"
[[ "$1" != https://* ]] || protocols="=https"

if status=$(curl -sS -L --proto-redir "$protocols" --max-redirs 5 --max-time 10 -o /dev/null -w '%{http_code}' -- "$1"); then
    if [[ "$status" =~ ^2[0-9]{2}$ ]]; then
        echo "UP - HTTP $status"
        exit 0
    fi
    echo "DOWN - HTTP $status"
else
    echo "DOWN - Unable to reach the application"
fi
exit 1
