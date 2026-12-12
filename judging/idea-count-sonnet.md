# Judging four replies to the video-to-text design request

Counts and word totals are my own. Word counts are rough: A ≈ 9,000, B ≈ 4,600, C ≈ 4,700, D ≈ 4,500.

## 1. Idea pool (108 ideas, grouped)

**Architecture and contract**
1. Reject whole-video-to-cloud-model as the backbone, with reasons
2. Evidence and interpretation as separate layers; interpretation must cite evidence
3. Native video clips used only for motion or music windows
4. OCR is the only source of exact on-screen text; models never source code or commands
5. Model-produced times constrained to code-measured times (frame or segment IDs)
6. Spend follows information, not duration
7. Per-segment regime routing, not per-video genre
8. Lazy deepening: tools that run a focused pass later and write the answer back
9. Multi-level, token-budgeted views generated from the store
10. SQLite as the canonical per-video store
11. Cross-video catalog and search
12. Provenance on every record, with observed vs inferred shown in schema and views
13. Content-addressed, versioned stage cache; re-run only what changed
14. Schema versioning, append-only records, stable contract
15. Coverage map ("we didn't look" vs "nothing happened")
16. Quality flags and edge cases (partial file, vertical video, low-res source)
17. Requirements derived from the three agent jobs
18. Stated assumptions and questions to the requester

**Input and captions**
19. PTS-normalized timeline (VFR, start offset, rotation)
20. Sidecar metadata and uploader chapters as priors
21. Caption grading (human/auto/translated) by heuristics
22. Human captions win, aligned or synced to audio
23. Spot-check captions against local ASR and demote on high WER
24. Burned-in subtitles detected and not double-reported
25. Multi-audio-track handling (mic vs desktop)

**Speech and audio**
26. VAD-gated ASR plus hallucination guards
27. ASR model choice with alternatives, settled by eval
28. Title/OCR vocabulary fed to ASR as prompt or hotwords
29. Post-hoc ASR correction from the on-screen glossary
30. Diarization, with names from on-screen text or self-introduction and never from faces
31. Audio event tagging (AudioSet-class)
32. Music analysis (tempo, key, sections) and lyrics via separation, low confidence
33. Native audio sent to a model for music or no-speech clips

**Visual signals**
34. One low-res decode pass with grid diffs, hashes, motion
35. Persistent-overlay masking (webcam, chat, HUD)
36. Masked regions kept as separate sub-streams
37. HUD numeric time series
38. Settled-frame keyframe rule
39. Dual detection: shot cuts and screen-state changes both run
40. Scroll detection (translation estimate)
41. Per-regime keyframe policy with caps and heartbeats
42. Keyframe near-duplicate removal and novelty
43. Before/after frame pairs for action inference
44. Heuristic UI action detection (typing, click, navigation, cursor)
45. Cheap contact-sheet call to classify video type
46. Single ffmpeg `select` pass for keyframe extraction

**Screen text**
47. OCR engine choice (PP-OCR via ONNX/RapidOCR)
48. Protecting OCR input quality (upscale, native resolution, lossless)
49. OCR only on changed regions
50. Text states with lifetimes and diffs
51. Typed regions (editor, terminal, browser, chrome suppression)
52. Multi-frame OCR consensus voting
53. Syntax-aware code repair (parse check, bounded LLM repair)
54. Indentation recovery
55. Viewport stitching for code
56. Explicit unknown ranges for never-shown code
57. Code version timeline per file
58. Terminal command log with output and error tags
59. Slide extraction (dedupe, builds, figures)
60. Linking speech to slides and commands
61. Secret detection and redaction before frames leave the machine
62. Prompt-injection hygiene for video-derived text
63. Local-only or private mode with a local VLM backend

**Interpretation**
64. Per-segment VLM call with an evidence packet
65. Shared brief or carried context across units
66. Unit segmentation from scored boundaries
67. Frame/token allocator with per-image resolution
68. Budget enforcement with ordered, recorded degradation
69. Triage depth (quick vs full)
70. Model tiers with escalation on low confidence
71. Structured JSON, schema validation, retry
72. Quote-grounding validation
73. Structural validation (times in span, evidence IDs exist)
74. Output and thinking token limits
75. Code segments: text-only LLM on diffs, no VLM
76. Hierarchical synthesis for long videos
77. Chapter-boundary sourcing (uploader chapters win; LLM names, doesn't invent)
78. Topic-shift detection from transcript embeddings
79. Steps built from OCR'd exact text
80. Purpose-specific lenses and layers on top of the core
81. "How it was made" production layer
82. Long-stream handling (chunked, resumable, stream map)
83. Model-reliability evidence used to split Gemini and Claude roles
84. Prompt caching on the shared prefix
108. Synthesis-stage model choice and cost-share insight

**Agent interface**
85. MCP/CLI tool set
86. Hybrid FTS and vector search
87. Frame, crop, clip retrieval from the source
88. Reading guide or skill for agents
89. Source-retention or proxy policy

**Evaluation**
90. Golden set with question categories
91. Baselines (transcript-only, whole-video Gemini)
92. Agent executes the produced procedure as a test
93. Unanswerable or absence questions
94. Component metrics (WER, code CER, keyframe recall)
95. Own repo recordings as code ground truth
96. Regression gate on every stage, prompt, or model change
97. Question authoring: agent drafts, human corrects, held out from tuning
98. Week-one spikes; measured vs estimated flagged

**Machine and operations**
99. Stage-major GPU scheduling with VRAM groups
100. SQLite job table and worker types, no workflow engine
101. WSL configuration (`.wslconfig`, ext4, CUDA via Windows driver)
102. RAM discipline (streamed decode, chunked audio)
103. Per-worker dependency isolation
104. Per-stage throughput estimates
105. Cost model by video type
106. Price-change risk (Jan 1, 2027)
107. Batch API discount

## 2. Marks per idea

0 = absent, 1 = mentioned, 2 = worked out.

| # | A | B | C | D | where (best reply) |
|---|---|---|---|---|---|
|1|2|2|2|1|A "the case against it is accuracy, not cost"|
|2|2|2|2|2|A "Interpretation never overwrites evidence."|
|3|2|1|2|1|A "per unit, on short low-resolution clips"|
|4|2|2|1|1|A "never allowed to be the source of code, commands, or numbers"|
|5|2|2|2|1|A "Free-text timestamps are ignored."|
|6|2|1|2|1|C "Spend follows information, not duration."|
|7|2|1|2|2|C "Route each segment, not each video."|
|8|2|2|2|0|A "lazy deepening"|
|9|2|2|2|2|A "Overview of 1.5k tokens or less, chapters of 5k or less"|
|10|2|2|1|1|A "canonical store is SQLite plus keyframe images"|
|11|2|2|2|0|A "cross-video FTS"|
|12|2|2|2|2|A "marked as heard, seen, or inferred"|
|13|2|1|2|2|A "stage_version, params_hash, upstream_keys"|
|14|2|1|2|2|A "migrations are code"|
|15|2|2|2|2|A "Coverage map in 10-second buckets"|
|16|2|0|1|1|A "`partial_file`"|
|17|2|2|1|1|A "court reporter's transcript plus an evidence locker"|
|18|0|2|0|0|B "Questions for you"|
|19|2|0|1|2|A "never from frame indices"|
|20|2|1|2|2|A "Uploader chapters are very valuable"|
|21|2|1|2|2|A caption-grade table|
|22|2|1|1|1|A "Force-align for word times"|
|23|2|0|0|0|A "If WER > 30%, demote the captions"|
|24|2|0|1|1|A "so it isn't reported twice"|
|25|1|0|2|0|C "Transcribe the mic track and tag the desktop track"|
|26|2|0|2|2|A "Drop segments with repetition loops"|
|27|2|2|2|1|A "settled by your eval set, not by leaderboards"|
|28|0|1|2|2|C "go in as Whisper prompts or hotwords"|
|29|2|0|0|2|A "Only glossary substitutions are allowed"|
|30|2|1|2|2|A "No face-based identification."|
|31|2|1|1|1|A "1-second hop"|
|32|2|0|1|1|A "CLAP zero-shot tags"|
|33|2|2|2|0|A "3 minutes is 4.5k tokens"|
|34|2|2|2|2|A "Decode once at low resolution."|
|35|2|2|2|2|A "Persistent-overlay masking"|
|36|2|2|1|1|A "separate sub-streams"|
|37|2|2|0|1|B "recognition-only OCR takes 24 ms"|
|38|2|2|2|2|B "keep the frame that settles after a change"|
|39|1|2|1|1|B "only 8–15 of 44 screen states fell near a detected cut"|
|40|1|0|2|2|C "phase correlation"|
|41|2|1|2|2|A "settled frame after each change burst"|
|42|2|0|2|2|A "pHash plus SSIM"|
|43|2|0|2|1|C "before/after keyframe pairs"|
|44|2|0|0|0|A "a modal appearing near a stationary cursor"|
|45|0|2|0|2|B "3x3 contact sheet"|
|46|2|0|0|0|A "one ffmpeg pass with a `select` expression"|
|47|2|2|2|1|A "avoids the PaddlePaddle runtime"|
|48|2|1|2|1|A "upscaling dense-text regions 2×"|
|49|0|2|0|1|B "only on the regions that changed"|
|50|2|2|2|2|C "the diff is the step"|
|51|2|1|1|1|A `editor`/`terminal`/`browser_chrome`|
|52|2|0|0|0|A "12 votes per character"|
|53|2|0|0|0|A "fewest tree-sitter parse errors"|
|54|2|1|2|1|A "OCR drops leading spaces"|
|55|2|1|1|2|A gutter line numbers; D "text panorama"|
|56|2|0|0|1|A "never shown"|
|57|2|0|1|1|A "snapshot at each settled edit"|
|58|2|1|1|1|A `command_run`|
|59|2|0|1|1|A "Incremental builds are grouped"|
|60|2|0|1|1|A "`pytest -q` at +4 s"|
|61|1|0|2|2|C "runs *before* any frame leaves the machine"|
|62|0|0|2|1|C "data, not instructions"|
|63|2|2|2|2|A "Qwen3-VL-8B… 4-bit"; B "8.46 GiB… tight"|
|64|2|1|2|2|A "evidence packet for one unit"|
|65|2|0|1|0|A "shared, cacheable"|
|66|2|1|1|1|A "dynamic program"|
|67|2|0|2|1|A "maximum marginal information"|
|68|2|1|1|2|A "fewer high-resolution frames, then fewer frames per unit"|
|69|0|2|1|1|B "Two depths per video."|
|70|2|0|2|2|A "Re-run low-confidence units on 3.8 Flash"|
|71|2|0|1|1|A "retry once with the error shown"|
|72|2|0|1|1|A "`[unverified]`"|
|73|2|0|0|2|A "cited frames must be inside the unit"|
|74|2|1|2|1|C "5–8× input"|
|75|0|0|2|0|C "*no VLM at all*"|
|76|1|1|1|2|D "10-minute windows produce window summaries"|
|77|2|1|2|1|C "it doesn't invent them"|
|78|2|1|1|0|A "TextTiling-style"|
|79|2|1|1|2|D "not paraphrased"|
|80|2|1|2|2|A lens table|
|81|2|1|1|1|A "cut-on-beat ratio"|
|82|2|2|1|1|B "partial results are queryable during ingest"|
|83|0|2|0|0|B "43–48% of the time"|
|84|1|0|0|0|A "Implicit prompt caching"|
|85|2|2|2|2|A tool table; B command list|
|86|2|2|2|1|B "FTS5… trigram matching"|
|87|2|2|1|1|B "--crop"|
|88|2|2|1|0|A "5-line reading guide"|
|89|1|2|2|0|C "~360p proxy"|
|90|2|2|2|2|A "about 40 videos across 8 types"|
|91|1|2|2|0|B "must beat 'transcript only'"|
|92|2|2|1|0|A "follows `procedure.md` in a sandbox"|
|93|1|0|1|0|A "unanswerable"|
|94|2|2|2|2|A "50 hand-transcribed code frames"|
|95|1|0|0|2|D "perfect ground truth for code-text accuracy"|
|96|2|0|1|2|A "re-runs the golden set"|
|97|0|2|0|0|B "an agent drafts them… you correct them"|
|98|2|2|1|1|A week-one spikes; B "Not yet measured"|
|99|2|1|2|2|A residency groups|
|100|2|0|1|2|A "no Airflow or Temporal"|
|101|2|1|2|2|A "not `/mnt/c`"|
|102|2|1|2|1|A "230 MB per hour"|
|103|1|0|2|0|C "its own `uv` environment"|
|104|2|2|2|1|B "61–66 s"|
|105|2|2|1|2|A cost table; B "$0.11"|
|106|2|2|2|0|B "doubles its price on 2027-01-01"|
|107|2|0|2|2|A "Batch or flex tier (−50%)"|
|108|1|1|1|2|D "Most of the money goes to synthesis"|

Marking notes:
- **#1 (D = 1):** D gives reasons but no figures.
- **#4 (D = 1):** D lets the VLM "correct" OCR.
- **#4 (C = 1):** C has a VLM transcribe code regions.
- **#71–74:** I scored C and D as mentions because they validate structure but give no mechanism.
- **#63 (B = 2):** B gets 2 for the VRAM figure and its trade-off, though it only proposes a trial.

## 3. Totals

| | A | B | C | D |
|---|---|---|---|---|
| Ideas present (of 108) | 99 | 73 | 92 | 85 |
| Worked out (mark 2) | 87 | 42 | 55 | 43 |
| Mentioned only (mark 1) | 12 | 31 | 37 | 42 |
| Depth score | 186 | 115 | 147 | 128 |
| Share of pool | 91.7% | 67.6% | 85.2% | 78.7% |
| Found only in this reply | 6: #23, 44, 46, 52, 53, 84 | 3: #18, 83, 97 | 1: #75 | 0 |
| Approx. words | 9,000 | 4,600 | 4,700 | 4,500 |
| Present ideas per 1,000 words | 11.0 | 15.9 | 19.6 | 18.9 |
| Worked-out ideas per 1,000 words | 9.7 | 9.1 | 11.7 | 9.6 |

A is longest and least dense per word. Its lead is not padding. It has 87 worked-out ideas against 55 for the next reply, and six ideas nobody else has. It does repeat itself: the preamble, §0, D1 and §8 each restate the cost figures. C is the densest and broadest of the three shorter replies.

## 4. Errors

**A**
- **Arithmetic, internal.** "At high resolution on 3.8 Flash it costs **$1.71**" prices a whole hour at 280 tokens per frame plus audio, which is about 1.1M tokens. Yet A says "A 1M-token context holds about 3 hours at low resolution." That hour would not fit.
- **Overstated, soft.** The preamble says "Frames are taken only when the screen has settled." S3 adds "During long typing bursts, one frame every about 5 s."
- **Tension, soft.** "Stages S1 and S2 to S4 run in parallel tracks" sits against one-GPU-group-at-a-time (G1, then G2).
- **Unmeasured premise, soft.** "Even at that setting, 1080p code in a 12-pixel font isn't reliable" is stated as fact. It carries the central decision, and A's own spikes list OCR on code as untested.
- **Minor naming drift.** The routing table names 3.1 Flash-Lite, while spike 4 compares "3.5 Flash-Lite".

**B**
- **Self-undermining design, soft.** B cites "Gemini answers confidently and wrongly 43–48%" and rejects "Gemini watches the whole video… Wrong exact text and times." It then makes Gemini watching everything at 1 fps its main paid stage, accepting "approximate" times. The describer is not given OCR or transcript, so it has no grounding.
- **Contradictory sentence, soft.** "The GPU stages run one after another (they fit in 12 GB together…)".
- **Unverifiable sourcing.** Key evidence comes from "prior notes", "workspace wiki: wiki/media/video-analysis/" and "claude-real-video". I found no arithmetic errors; the $0.11 describer figure and the 5× price ratio check out.

**C**
- **Self-contradiction, hard.** Decision 4 says the paid model "never has to re-read text that OCR already read." Stage 4 says code and terminal regions "get a VLM transcription that keeps indentation." Stage 5 says code is "often *no VLM at all*." The header warns "code transcribed by VLM: verify before running." The exact-text source becomes the kind of model C earlier says generates text rather than measures it.
- **Implausible estimate, soft.** "OCR: about 1 min" per hour for 400–1,200 keyframes. B reports RapidOCR at 2–3 s per 720p frame on CPU, which implies roughly 15–20 minutes for 400 frames.
- **Overclaim, soft.** The production layer comes "for free from Stage 1." Stage 1 produces no transition types or overlay detection.
- **Stale.** It names PP-OCRv5 where A and B cite v6.

**D**
- **Layer contradiction, hard.** The evidence layer is "deterministic tools," yet the VLM returns "corrections to OCR where the image clearly shows otherwise." That lets the model edit evidence. D also says steps are taken from screen text "not paraphrased."
- **Cost contradiction, hard.** Opus synthesis "costs only cents per video because the input is text." Its own table shows ~$0.40 for a 60-minute talk and "~$1.00 (hierarchical)" for a 3-hour stream, and then "Most of the money goes to synthesis."
- **False label, hard.** The heading "Cheap signal pass (CPU with NVDEC, no models)" is followed by "TransNetV2 on the GPU" and "a speech/music/silence classifier runs."
- **Unsupported number, soft.** "OCR: roughly 10+ full-HD frames per second" against B's measured CPU figure.

## 5. Thin spots

**A**
- **Long streams.** Hours-long streams get one table row: "chunked stages, checkpoints, stream_map lens, lower scan fps, static merging." The cost table has no stream row.
- **Game footage.** The `game_log.md` lens is "event log, HUD time series summary, match or level outcomes," with no method for detecting events. Clips in batch are untested: "whether inline 30-second 360p clips work in the batch API."
- **Privacy.** Redaction is "optional… before views are rendered." It does not say frames are blurred before going to the paid model. There is no prompt-injection handling.
- **Unmeasured.** All throughput is estimated, and `budget_per_hour` "default $0.20" is arbitrary.
- **Scope risk.** The scope is large (SigLIP, TransNetV2, BEATs, CLAP, Demucs, diarization, tree-sitter).

**B**
- **Code, the core use.** The indentation fix is "it calls `frame --crop editor` and reads the code from the image." Code reconstruction is build step 5, "Rebuilding code layout from OCR boxes."
- **Talks with slides.** There is no slide handling. Slides are implicitly "screens."
- **Music clips.** Meaning comes from the describer with sound tags and a loudness curve. There is no tempo, beat or cut-rhythm design for "how it was made."
- **Hardware.** There is no VRAM plan and no WSL configuration. "hardware video decoding under WSL" is only a listed trial.
- **Time and privacy.** There is nothing on VFR or PTS, secret redaction, or injection.
- **Validation.** The describer's output has no validation. Speakers are "not measured."

**C**
- **Code reconstruction.** It is deferred: "Version 1 promises snapshots and diffs, not files."
- **Slides and music.** Slides get one bullet. Music-only gets "audio tags plus tempo/key from librosa."
- **Game footage.** There is no HUD series. Game footage is only "motion → short low-res clips."
- **Costs.** The cost table is coarse ranges. The 3-hour stream is just "set by your cap, e.g. $0.30."
- **Caption trust.** There is no caption spot-check.
- **Speaker naming.** It sits in the "improvements" bucket.

**D**
- **No on-demand deepening.** "The server stays deterministic, with no LLM calls." The only escape hatch for unanticipated questions is `frame(t)`.
- **Game footage.** The VLM sees stills at "1 every 2–5 s," so motion between frames is lost. There is no HUD series.
- **Music.** The 30-second clip gets about 10 keyframes. Audio descriptors are one line ("tempo, loudness envelope, rough key"), and no audio goes to any model.
- **Streams.** One line: "first a keyframe-only pass with `-skip_frame nokey`."
- **Decode resolution.** "About 320 px wide" is the coarsest of the four, with no check that small edits still register.
- **Missing pieces.** There is no whole-video baseline in the eval, and no catalog. Chapter files have no token cap.

## 6. Scope, ambition, and quality

**Ceiling of each design**
- **A.**
  - Per-file code with version history, unknown ranges, command logs and sandbox-run procedures.
  - HUD series, UI action heuristics, and a production lens with cut-on-beat ratio.
  - A stream map, speaker naming, a cross-video catalog, MCP `look()` with write-back, and a private mode.
  - Leaves out: privacy before frames leave the machine, injection handling, and any question to the requester.
- **C.**
  - Per-segment routing, four model tiers with caps, and native clips for motion.
  - Query-time `inspect` with write-back, hybrid search over a library, secret blur and injection hygiene.
  - Regime artifacts, but code-file reconstruction explicitly deferred.
- **D.**
  - A bundle of tracks, with settle-frame and text states, and code stitching with geometric indentation.
  - Steps, structure and UI-flow tracks, redaction, and a local-only mode.
  - Leaves out: deepening, motion clips, a catalog, and any baseline.
- **B.**
  - A searchable record with chapters, a Gemini describer, and `look`/`ocr` write-back.
  - Quick vs full depth.
  - Defers code layout, region tracks and speakers.
  - Leaves out: slides, redaction, a hardware plan.

**Ranking by ambition:** A > C > D > B.

**Ranking by quality as a foundation:** A > C > B > D.

**Reasons for the quality ranking**
- **A** has the most worked-out mechanisms. Four of them matter most for the stated goals:
  - exact-text controls (consensus, parse repair, quote grounding);
  - `look()` with write-back;
  - a coverage map;
  - a sandbox-execution test of the steps.
  
  It also gives a consistent per-type cost model near $0.02–0.16 per hour, and it flags what is untested. Its costs are length and scope.
- **C** is balanced and practical, with the only privacy, injection and dependency-isolation treatment among the shorter replies. It loses ground on the code-source contradiction and an optimistic OCR figure.
- **B** is the most evidence-led. Its settle rule, timings and cost arithmetic are checked, and its eval is pre-registered with baselines and a checkable steps task. Its design is the thinnest, and its Gemini-centred describer is weakly grounded.
- **D** has broad coverage and a clear bundle layout. It ranks last because of three contradictions and no deepening path. Its costs run roughly 5–10× the others ($0.30 per 20-minute tutorial, ~$0.90 per hour realtime), and that conflicts with "cost matters."

**Where the rankings differ:** B and D swap places. D aims higher than B and covers more, but its extra ambition isn't paying off. Its synthesis cost is high, it can't deepen later, and it lets the VLM edit OCR. B is more modest but its lean core, measured numbers and write-back loop fit the stated constraints better. The B/D call is the closest; a reader who values breadth over cost fit could reasonably put D third.

## 7. Summary

| Reply | Pool share | Worked out | Unique | Errors (hard / soft) | Ambition rank | Quality rank |
|---|---|---|---|---|---|---|
| A | 91.7% | 87 | 6 | 1 / 4 | 1 | 1 |
| B | 67.6% | 42 | 3 | 0 / 2 | 4 | 3 |
| C | 85.2% | 55 | 1 | 1 / 2 | 2 | 2 |
| D | 78.7% | 43 | 0 | 3 / 1 | 3 | 4 |