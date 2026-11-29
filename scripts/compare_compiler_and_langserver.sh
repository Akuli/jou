#!/bin/bash

set -e

make joulsp


joufile="$1"
#body="$(cat "$joufile" | jq --arg size $(cat "$joufile" | wc -c) -Rs '{foo: ., size: $size | tonumber}')"
#(printf "Content-Length: $(wc -c $joufile)\r\n\r\n" && cat $joufile) | ./joulsp
#echo "$body"

function add_headers() {
    local s="$(cat)"
    printf "Content-Length: %s\r\n\r\n%s" $(printf "%s" "$s" | wc -c) "$s"
}

(
    echo '
    {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
            "processId": null,
            "rootUri": null,
            "capabilities": {}
        }
    }
    ' | add_headers

    cat "$joufile" | jq --arg uri "file://$(pwd)/$joufile" --arg size $(cat "$joufile" | wc -c) -Rs '
    {
        "jsonrpc": "2.0",
        "method": "textDocument/didOpen",
        "params": {
            "textDocument": {
                "uri": $uri
            }
        }
    }
    ' | tee /dev/stderr | add_headers
) | ./joulsp --record=lsp_test_data/bad_didOpen_crash.bin
