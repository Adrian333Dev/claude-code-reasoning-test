#!/usr/bin/env bash
R=~/workspace/tmp/lazy4
P="$(cat $R/prompt.md)"
C=(--model claude-opus-5-5 --effort high --output-format stream-json --verbose --permission-mode bypassPermissions)
proxy() { # port tag [tools-json]
  ( cd $R && PORT=$1 PROXY_TAG=$2 PROXY_LEDGER=$R/usage.jsonl ${3:+PROXY_TOOLS=$3} exec node ~/.local/share/util/commands/claude/proxy.mjs > $R/$2/proxy.out 2>&1 ) &
  PPID_=$!; sleep 2
}
# (b) stripped: one-line system prompt, web tools only, their descriptions cut to one line
proxy 8791 stripped $R/tools-short.json
( cd /tmp/lazy4/stripped && date -u +%FT%T > $R/stripped/started.txt && ANTHROPIC_BASE_URL=http://localhost:8791 timeout 2400 claude -p "$P$(cat $R/tail-local.txt)" "${C[@]}" --safe-mode --setting-sources "" --strict-mcp-config --tools "WebSearch,WebFetch" --system-prompt-file $R/system-line.txt > $R/stripped/log.jsonl 2> $R/stripped/err.txt; echo "stripped exit $? $(date -u +%T)"; date -u +%FT%T > $R/stripped/ended.txt )
kill $PPID_
# (c) plain Claude Code: its own prompt and tools, none of ours
proxy 8792 plain
( cd /tmp/lazy4/plain && date -u +%FT%T > $R/plain/started.txt && ANTHROPIC_BASE_URL=http://localhost:8792 ENABLE_TOOL_SEARCH=true env -u CLAUDE_CODE_PLUGIN_DIRS timeout 2400 claude -p "$P$(cat $R/tail-local.txt)" "${C[@]}" --safe-mode --setting-sources "" --strict-mcp-config > $R/plain/log.jsonl 2> $R/plain/err.txt; echo "plain exit $? $(date -u +%T)"; date -u +%FT%T > $R/plain/ended.txt )
kill $PPID_
# (d) ours: everything, from inside the workspace; the mod logs it into the usage ledger
( cd $R/ours && date -u +%FT%T > started.txt && timeout 2400 claude -p "$P$(cat $R/tail-ours.txt)" "${C[@]}" --disallowedTools "Read(~/workspace/projects/active/video-analysis/**)" "Read(~/workspace/sessions/video-analysis/**)" "Read(~/workspace/projects/active/flow/2026-12-11-lazy-agent-research/**)" > log.jsonl 2> err.txt; echo "ours exit $? $(date -u +%T)"; date -u +%FT%T > ended.txt )
echo ALL DONE $(date -u +%T)
