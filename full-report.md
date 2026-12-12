# The test

Same model, same effort, same prompt, four setups:

- **claude.ai**: the normal web chat.
- **Bare call**: Claude Code with everything taken out (`claude -p`, a one-line system prompt, only web search and page fetch). `-p` costs the same per token but takes about 1.8-3× more of the 5-hour limit (anthropics/claude-code#97074, which my own usage figures fit).
- **Plain Claude Code**: out of the box, no CLAUDE.md, no plugins, no settings.
- **My Claude Code**: my everyday setup, instructions and all.

All four ran on Opus 5.5 at high effort. Each ran once, one after another. The prompt is an ordinary design request from my real work, word for word:

> I want to build a tool that turns a video into text an AI agent can work from instead of watching it: what's said, what's on screen, what happens and when. The videos can be anything: coding tutorials, screen recordings of an app, talks with slides, game footage, short clips with music and no speech, hours-long streams, my own recordings. Agents use the text to answer questions about the video, follow its steps, or study how something in it was made.
>
> It runs on my machine: Linux under WSL, an RTX 3060 with 12 GB, 16 CPU threads, 16 GB RAM. It can call paid AI models, but cost matters because it will run on a lot of videos. Something else fetches the video file; this tool starts from the file and whatever captions come with it.
>
> Design it. Everything else I build on videos will sit on top of this, so I want the design you'd stand behind, not a first idea. Extensively reason about this.

This was the best case for Claude Code: a fresh session, empty context, one clear question. In real work the question comes mid-session with 100–200k tokens already in context, and the results are worse there.

## What each one did

| | Time | Web searches | Reply length |
|---|---|---|---|
| claude.ai | 8.5 min | 8 (+4 pages read) | 8,000 words |
| Bare call | 6.1 min | 7 (+4 pages read) | 4,000 words |
| My Claude Code | 5.3 min | 4 | 3,500 words |
| Plain Claude Code | 3.5 min | 0 | 3,500 words |

## How it was judged

The four replies were stripped of anything naming their setup and labelled A–D. No judge knew which was which.

1. **Idea count.** Each judge listed every distinct design idea found anywhere across the four replies. Then it marked each reply on each idea: missing, mentioned, or worked out in depth. Three judges did this separately: Claude Opus 5.5, Claude Sonnet 5.5 (free claude.ai) and ChatGPT.
2. **Head-to-head.** Every pair of replies was compared twice, once in each order: which design is better, which is more advanced, which is more thorough.
3. **Fact check.** Each design's key claims were checked on the web.

## Results

All three judges ranked them in the same order, both for the more ambitious design and for the better one:

1. **claude.ai**, far ahead;
2. **the bare call**;
3. and 4. **the two Claude Code setups.** Mine gave the smallest design. Plain gave the weakest: the judges found it contradicting itself, and its running cost (~$0.90 per hour of video) is 5–10× the others'.

**Ideas worked out in depth.** Each judge's own list held about 100 ideas in total (Opus 104, Sonnet 108, ChatGPT 62). This counts how many of them each reply worked out properly, not just mentioned:

| | Opus judge | Sonnet judge | ChatGPT judge |
|---|---|---|---|
| claude.ai | 74 | 87 | 49 |
| Bare call | 46 | 55 | 52 |
| My Claude Code | 35 | 42 | 38 |
| Plain Claude Code | 29 | 43 | 41 |

**Head-to-head:** claude.ai won all 6 of its comparisons, on all three questions, in both orders. The bare call and my Claude Code split their pair. Plain Claude Code won no comparison on "better".

**Fact check:** claude.ai and my Claude Code each had one wrong fact. The bare call and plain had none. No design depended on a wrong fact.

**What stands out:**
- claude.ai worked out about twice as many ideas as either Claude Code setup, from the same model on the same prompt.
- The bare call beat both full Claude Code setups. It's the same model inside the same Claude Code program, with only Claude Code's own instructions and tools removed.

## Evidence

[repo link](https://github.com/Adrian333Dev/claude-code-reasoning-test): the prompt, all four replies unedited, the claude.ai chat link, each judge's full output, the run logs showing model and effort.