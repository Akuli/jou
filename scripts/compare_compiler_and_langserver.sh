#!/bin/bash

set -e -o pipefail

cd "$(dirname "$0")/.."

if [ $# -gt 2 ] || [[ "$1" =~ ^- ]]; then
    echo "Usage: $0 [FILTER]"
    exit 2
fi
filter="$1"

rm -rf tmp/compiler_vs_langserver
mkdir -p tmp/compiler_vs_langserver
make jou joulsp

function add_headers() {
    local s="$(cat)"
    printf "Content-Length: %s\r\n\r\n%s" $(printf "%s" "$s" | wc -c) "$s"
}

oks=0
fails=0
skips=0

for joufile in \
    tests/syntax_error/*.jou \
    tests/should_succeed/*.jou \
; do
    if (! [[ "$joufile" == *"$filter"* ]]) || echo "$joufile" | grep -Fxqf joulsp_known_bad.txt; then
        ((++skips))
        continue
    fi

    echo "Checking $joufile"

    (./jou --check "$joufile" || true) >/dev/null 2>tmp/compiler_vs_langserver/compiler.txt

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
                    "uri": $uri,
                    "languageId": "jou",
                    "version": 1,
                    "text": .
                }
            }
        }
        ' | add_headers
    ) \
        | (./joulsp 2> >(grep -v "jou langserver error: stdin was closed" >&2) || true) \
        | grep '"method":"textDocument/publishDiagnostics"' \
        | jq -r --arg joufile "$joufile" '.params.diagnostics[] | "compiler error in file \"\($joufile)\", line \(.range.start.line + 1): \(.message)"' \
        > tmp/compiler_vs_langserver/langserver.txt

    if diff -u --color=always tmp/compiler_vs_langserver/{compiler,langserver}.txt; then
        ((++oks))
    else
        echo ""
        echo "$joufile" >> tmp/compiler_vs_langserver/fails.txt
        ((++fails))
    fi
done

echo ""
echo ""

echo -n "$oks ok"
if [ $fails != 0 ]; then
    echo -n ", $fails failed"
fi
if [ $skips != 0 ]; then
    echo -n ", $skips skipped"
fi
echo ""

[ $fails == 0 ] || exit 1
