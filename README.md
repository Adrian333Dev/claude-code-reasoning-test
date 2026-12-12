# Claude Code vs claude.ai on the same design prompt

Same model (Opus 5.5), same effort (high), same prompt, four setups. Every file from the test is here: the replies, the run logs, and the blind judging.

## Result

| Rank | Setup | Ideas worked out in depth (Opus / Sonnet / ChatGPT judge) | Head-to-head wins on "better" |
|---|---|---|---|
| 1 | claude.ai | 74 / 87 / 49 | 6 of 6 |
| 2 | Bare call | 46 / 55 / 52 | 3 of 6 |
| 3–4 | My Claude Code | 35 / 42 / 38 | 3 of 6 |
| 3–4 | Plain Claude Code | 29 / 43 / 41 | 0 of 6 |

All three judges ranked the setups in this order. Their full reasoning is in `judging/`.

## The four setups

| Setup | What it is | Reply |
|---|---|---|
| claude.ai | The normal web chat | [`replies/claude-ai.md`](replies/claude-ai.md) chat link: https://claude.ai/share/e45ec2af-90cb-4498-b805-8c5afee8fb13 |
| Bare call | Claude Code with its own instructions taken out: `claude -p`, a one-line system prompt, only web search and page fetch | [`replies/bare-call.md`](replies/bare-call.md) |
| Plain Claude Code | Out of the box: no CLAUDE.md, plugins or settings | [`replies/plain-claude-code.md`](replies/plain-claude-code.md) |
| My Claude Code | My everyday setup, instructions and all | [`replies/my-claude-code.md`](replies/my-claude-code.md) |

The prompt, word for word: [`prompt.md`](prompt.md). The local runs added one line at the end: "Put your full answer in your final reply." My Claude Code's run also got a line telling it not to open my earlier work on this topic. It was also blocked from reading those folders.

Each setup ran once, one after another, in a fresh session.

## How it was judged

The replies were stripped of anything naming their setup and labelled A–D. No judge knew which was which.

1. **Idea count.** Each judge listed every distinct design idea found anywhere across the four replies. Then it marked each reply on each idea: missing, mentioned, or worked out in depth. Three judges did this separately: Claude Opus 5.5, Claude Sonnet 5.5 (free claude.ai) and ChatGPT.
2. **Head-to-head.** Every pair of replies was compared twice, once in each order: which design is better, which is more advanced, which is more thorough.
3. **Fact check.** Each design's key claims were checked on the web.

## Files

```text
prompt.md                       the prompt
replies/                        the four replies, unedited
full-report.md
runs/
  claude-ai-chat-record.json    the claude.ai chat's full record (model, thinking, searches)
  bare-call.sh                  the command for the bare call
  plain-and-my-claude-code.sh   the commands for both Claude Code runs (its first part, a bare call
                                that failed to start, was rerun by bare-call.sh)
  bare-call-system-prompt.txt   the bare call's one-line system prompt
  bare-call-tools.json          the bare call's two tools, with shortened descriptions
  prompt-ending*.txt            the line each local run got after the prompt
  log-*.jsonl                   every step of each local run: searches, file reads, tokens, time, the reply
judging/
  tasks/                        what each judge was asked
  blind-replies/                the replies as the judges saw them; key.txt says which letter is which
  idea-count-opus.md            the Opus judgement
  idea-count-sonnet.md          the Sonnet judgement
  idea-count-chatgpt.md         the ChatGPT judgement
  head-to-head.md               all 12 pair comparisons
  fact-check.md                 the fact check
```

## Notes on the local runs

- The bare call and plain Claude Code ran through a small local proxy that recorded token usage. It passed requests unchanged, except for the bare call's tool descriptions, which it shortened to one line each.
- `ENABLE_TOOL_SEARCH=true` on plain Claude Code keeps Claude Code's normal tool loading, which it turns off behind a proxy.
- Home paths in the logs are shortened to `~`.