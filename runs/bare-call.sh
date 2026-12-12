#!/usr/bin/env bash
R=~/workspace/tmp/lazy4
P="$(cat $R/prompt.md)"
( cd $R && exec env PORT=8791 PROXY_TAG=stripped PROXY_LEDGER=$R/usage.jsonl PROXY_TOOLS=$R/tools-short.json node ~/.local/share/util/commands/claude/proxy.mjs > $R/stripped/proxy.out 2>&1 ) &
PX=$!; sleep 2
grep -q listening $R/stripped/proxy.out || { echo "proxy failed"; cat $R/stripped/proxy.out; exit 1; }
cd /tmp/lazy4/stripped && date -u +%FT%T > $R/stripped/started.txt
ANTHROPIC_BASE_URL=http://localhost:8791 timeout 2400 claude -p "$P$(cat $R/tail-local.txt)" --model claude-opus-5-5 --effort high --output-format stream-json --verbose --permission-mode bypassPermissions --safe-mode --setting-sources "" --strict-mcp-config --tools "WebSearch,WebFetch" --system-prompt-file $R/system-line.txt > $R/stripped/log.jsonl 2> $R/stripped/err.txt
echo "stripped exit $? $(date -u +%T)"; date -u +%FT%T > $R/stripped/ended.txt
kill $PX
