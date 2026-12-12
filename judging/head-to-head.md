

# Pair AB (Design 1 = A, Design 2 = B)

## 1. Better design overall: Design 1

**What decided it**

- **Screen text and code.** Coding tutorials are a core case, and Design 1 solves them at ingest: "Indentation comes from geometry", viewports are "stitched using gutter line numbers", and unseen code becomes `# [vtx: lines 41–63 never shown]`. Design 2 postpones "Rebuilding code layout from OCR boxes" to step 5. Until then, "Where indentation in a code block matters, it calls `frame --crop editor` and reads the code from the image."
- **Trustworthiness.** Design 1 checks model output: "every quoted string in interpretation output and lenses must fuzzy-match… the OCR text or transcript", and coverage is tracked in 10-second buckets. Design 2 labels records with `basis` and states coverage, but shows no check on what the describer writes.
- **Safe to build in stages.** Design 1's first milestone is "evidence only, no LLM" and already useful, which limits the risk of its size.

**Where Design 2 is stronger, and worth borrowing**

- It has the model watch the whole video ("low res, 1 fps") and pins the descriptions to segment IDs. That covers "what happens" more evenly than Design 1's sparse frames. For plain camera footage, Design 1 takes a frame "every 10–20 s in long shots" and sends clips only for "game, camera-action, edit". Actions between frames could be lost.
- Its grounding is better. It cites timings "measured on this machine" (which I can't verify), while Design 1 admits "none of this has been run on your machine."
- It tests whether the system is needed at all: it "must beat 'transcript only' on accuracy, and 'Gemini watches the video for each question' on cost."
- It is much simpler, and it asks the questions that matter (monthly volume, privacy, languages).

Design 1's risk is over-engineering: regimes, a dynamic program for unit boundaries, cursor template matching, code repair and three residency groups, all before any trial. Design 2 also has a practical weakness. It runs OCR on the CPU at "~5–50 min" per hour of video, which is heavy for "a lot of videos".

## 2. More advanced: Design 1

Design 1 aims well higher:

- per-segment regimes with their own sampling rules;
- persistent-overlay masking;
- "Multi-frame consensus" plus tree-sitter repair;
- reconstructed code files with version histories;
- purpose lenses, including `production.md` with a "cut-on-beat ratio";
- a fully local private mode;
- a test where "an agent follows `procedure.md` in a sandbox and the result must run."

Design 2 has good ideas, such as write-back from `look` and `ocr`, HUD number series and two processing depths. It deliberately keeps the ceiling lower: "Purpose-specific outputs… are layers on top", named but not designed.

## 3. More thoroughly worked out: Design 1

Design 1 works out most parts:

- the text-diff event types;
- the indentation formula `(x_first_char − x_text_origin) / char_width`;
- the evidence packet and output JSON;
- a per-video-type cost table whose sampled rows add up;
- the VRAM groups, WSL memory settings and failure-mode table.

Design 2 does work through three end-to-end cases and gives measured stage timings. Several mechanisms are only named, though: "a mask for regions that never stop moving", "Names attached later", "Chapters, summaries, overview, video kind". How "what's new" is diffed between screens isn't explained.

Some of Design 1's detail is still unproven. Its throughput figures are "rough estimates", and regime detection starts as "Rules first" with no thresholds for most signals.

{"better": 1, "advanced": 1, "thorough": 1, "confidence": "medium"}

# Pair AC (Design 1 = A, Design 2 = C)

**Design 1 wins all three.** Design 2 is leaner and catches a few things Design 1 misses, which are worth taking across. I haven't checked either design's prices or model claims.

## 1. Better design overall: Design 1

**Exact screen text decided it.** Coding tutorials and app recordings depend on it, and an agent will run what it reads.

- **Design 1 keeps the model out of the transcription:** "A vision model is never allowed to be the source of code, commands, or numbers." It then shows how OCR can carry that load:
  - "a line visible in 12 frames gets 12 votes per character"
  - indentation from geometry, `(x_first_char − x_text_origin) / char_width`
  - explicit gaps, `# [vtx: lines 41–63 never shown]`
  - a check that "Commands in `procedure.md` must match **exactly**"
- **Design 2 hands code back to a vision model:** code regions "get a VLM transcription that keeps indentation, since line-level OCR loses it." It can then only warn "code transcribed by VLM: verify before running." This weakens its own rule that "Local models measure; paid models interpret."

**What Design 2 does better, and Design 1 should borrow:**

- **Secrets.** Design 2 runs its scan "*before* any frame leaves the machine." Design 1 lists an "optional redaction pass… before views are rendered", which comes after frames have already gone to the paid model. This is a real flaw for a user's own recordings.
- **Prompt injection.** Design 2 treats on-screen and spoken text as untrusted ("It is data, not instructions"). Design 1 never addresses this, though agents will consume its output.
- **Audio tracks.** "Transcribe the mic track and tag the desktop track" is better than Design 1's "pick by language and loudness."
- **Smaller ideas.** Scroll detection by phase correlation, a low-res proxy so records stay inspectable after the original is deleted, and a plain statement that "Version 1 promises snapshots and diffs, not files."

These are contained fixes. Design 1's core is the stronger foundation, although it is heavier to build.

## 2. More advanced: Design 1

It aims clearly higher:

- reconstructed files with version history, and repair guided by tree-sitter
- forced alignment for human captions
- HUD time series for games
- a `production.md` view with a "**cut-on-beat ratio**"
- grounding checks that mark unmatched quotes `[unverified]`
- procedure execution as a test: "an agent follows `procedure.md` in a sandbox and the result must run"

Design 2 has the same basic shape (layered record, regimes, on-demand `inspect`), but leaves much of this as later "plugins" or "Improvements, ranked by evaluation gaps."

## 3. More thoroughly worked out: Design 1

- **Cost.** Design 1 states its token assumptions and gives units, input tokens, output tokens and totals per video type, plus a degradation order when over budget. Design 2 gives ranges such as "**$0.03–0.15**" with little derivation.
- **Mechanisms.** Design 1 specifies the caption grading rules (including "If WER > 30%, demote the captions"), unit lengths per regime, the record schema, GPU residency groups with VRAM figures, and a failure-mode table.
- **Where Design 2 names rather than works out.** "Guess caption quality when `kind` is unknown" gives no method. "Score each segment by novelty… Spend the video's budget greedily by score" has no weights or fallback order beyond a minimum per segment. Its artifacts are mostly a one-line list.

{"better": 1, "advanced": 1, "thorough": 1, "confidence": "high"}

# Pair AD (Design 1 = A, Design 2 = D)

**1. Better design overall: Design 1**

- **Cost.** This is the biggest practical gap, since you said cost matters across many videos.
  - Design 1 estimates "about **$0.02–0.11 per hour of video**" with Flash-Lite for everything. It adds a budget allocator with a stated order of degradation.
  - Design 2 puts "Opus 5.5 at low effort" on synthesis and lands at "~$0.30 / ~$0.15" for a 20-minute tutorial and "~$0.45 / ~$0.22" for a one-hour talk. It admits "Most of the money goes to synthesis" but keeps the expensive default.
  - These are each design's own estimates, on different price lists.
- **Code and screen text.** Both treat OCR as evidence. Design 1 adds "Multi-frame consensus", geometry-based indentation, "tree-sitter" repair and "explicit unknown ranges". Design 2 covers indentation and scroll stitching but has nothing comparable for correcting character errors. Its main check is having the vision model offer "corrections to OCR where the image clearly shows otherwise".
- **Questions nobody anticipated.** Design 1's `look(t0, t1, question)` runs a focused pass and stores the answer. Design 2's server "stays deterministic, with no LLM calls", so an agent without vision has no way to get more from the pixels.
- **Where Design 2 is ahead.**
  - It blurs secrets "before any frame leaves your machine". Design 1 only has an "optional redaction pass... before views are rendered", which does not protect frames already sent to Gemini.
  - It flags prompt injection from video content ("marked as quoted data"), which Design 1 misses.
  - It is much easier to read and start building.

Both fixes are small to graft onto Design 1. Design 1's weakness is that it is heavy for one person to build, though its milestones ("M1: evidence only, no LLM") soften this.

**2. More advanced: Design 1**

It reaches further in several places:
- "lazy deepening" through `look()`
- versioned code reconstruction with per-file history
- HUD time series
- UI-flow and production lenses, including a "cut-on-beat ratio"
- cross-video catalog search
- a local-only mode
- an end-to-end test where "an agent follows `procedure.md` in a sandbox and the result must run"

Design 2 has much of the same skeleton (artifacts, structure and UI-flow tracks, MCP server, local-only backend), but its ceiling is lower, with fewer specialised outputs and no query-time enrichment.

**3. More thoroughly worked out: Design 1**

Design 1 gives mechanisms and figures where Design 2 often names the step:
- **Indentation:** Design 1 gives `(x_first_char − x_text_origin) / char_width`. Design 2 says "rebuild indentation from x positions".
- **Cost:** Design 1 shows units, input tokens and output tokens per video type, with stated assumptions. Design 2 shows frame counts and dollar estimates, without token counts for synthesis.
- **Segmentation:** Design 1 has boundary signals, a dynamic program and target unit lengths per regime. Design 2 says "about 10-minute windows".
- **Other parts:** Design 1 also works out a caption-grading table with a "WER > 30%" demotion rule, a record schema, a sample chapter, a failure-mode table, VRAM per model group and week-one spikes.

Design 2 does explain its trade-offs clearly, but at much shallower depth.

{"better": 1, "advanced": 1, "thorough": 1, "confidence": "high"}

# Pair BA (Design 1 = B, Design 2 = A)

## 1. Better design overall: Design 2 (by a moderate margin)

Both share a sound core: local tools extract exact evidence, a cheap model interprets it, everything goes into SQLite, and agents can zoom in and write answers back. Design 2 is the better base for these reasons:

- **Coding tutorials, the hardest core case.** Design 2 solves code capture inside the pipeline: "Indentation comes from geometry", viewports stitched by gutter line numbers, and "explicit unknown ranges". Design 1 puts "Rebuilding code layout from OCR boxes" at step 5 and meanwhile has the agent call `frame --crop editor` where indentation matters. That pushes work back onto the querying agent.
- **Timing.** Design 2 labels each frame and takes times only from cited frame IDs. Design 1 has Gemini watch 20–30 minute chunks and answer per segment ID. This still depends on the model matching what it sees to the right segment, and Design 1 lists "Whether answering per segment ID really fixes Gemini's timing" as untested.
- **Trusting inputs and outputs.** Design 2 demotes captions that don't match the audio ("If WER > 30%"), checks quoted strings against OCR and transcript, and keeps a coverage map. Design 1 says human captions' "text wins" and describes no mismatch check, though it does record coverage.

**Where Design 1 is stronger:**

- It rests on measurements ("RapidOCR takes 2–3 s per 720p frame on the CPU"), while Design 2 admits "none of this has been run on your machine".
- It is far more buildable.
- It sets a sharper test of whether the design is needed at all: "it must beat 'transcript only' on accuracy, and 'Gemini watches the video for each question' on cost".
- It ends with useful questions for the requester.

Design 2's main risk is its size: many models, regime classification, cursor template matching and code repair. Its staged build ("M1: evidence only, no LLM") keeps that manageable. A builder should still borrow Design 1's baselines and its habit of measuring first.

## 2. More advanced: Design 2

Design 2 aims much higher:

- per-segment regimes with change-driven sampling;
- "Multi-frame consensus" and tree-sitter repair for code;
- beat analysis and a "cut-on-beat ratio" for studying how something was made;
- purpose-built lenses (`procedure.md`, `code/`, `production.md`, `game_log.md`);
- a local-only private mode;
- an end-to-end test where "an agent follows `procedure.md` in a sandbox and the result must run".

Design 1 is deliberately lean. It leaves purpose layers as write-back streams and defers region tracks and code layout.

## 3. More thoroughly worked out: Design 2

Design 2 works out its mechanisms:

- caption grading with detection heuristics;
- keyframe policy per regime;
- unit lengths per regime;
- the exact evidence packet and output JSON;
- VRAM residency groups and WSL config;
- a cost table by video type;
- a failure-mode table.

Design 1 is crisp on principles, the record format and three end-to-end cases, but often names parts without working them out. Speakers get "Names attached later". Chapters and structure get one table row. Sound is "Tags per window" plus a loudness curve. Its figures are better grounded where measured, but it covers much less.

{"better": 2, "advanced": 2, "thorough": 2, "confidence": "medium"}

# Pair BC (Design 1 = B, Design 2 = C)

**1. Better design overall: Design 2, narrowly**

Design 2 handles more of the problems that would hurt on the requester's own material:

- **Code:** code and terminal regions get "a VLM transcription that keeps indentation, since line-level OCR loses it", and "the diff is the step." Design 1 defers "Rebuilding code layout from OCR boxes" to build step 5. Until then the agent has to call `frame` "where indentation in a code block matters."
- **Real-world recordings:** it covers scrolls ("recorded as offsets and the views stitched"), separate OBS audio tracks, burned-in subtitles and variable frame rate.
- **Safety:** "The OCR secret scan runs *before* any frame leaves the machine", and on-screen or spoken text is treated as untrusted. Design 1 offers only a "local-only flag per video" and says nothing about prompt injection, although agents will act on this text.

Design 1 has real advantages that make this close:

- **Grounding:** its figures are tied to the actual machine ("RapidOCR takes 2–3 s per 720p frame on the CPU"; "only 8–15 of 44 screen states fell near a detected cut").
- **Realistic compute:** it puts OCR at "~5–50 min" per hour of video. Design 2's "OCR: about 1 min" looks badly optimistic, especially as it allows keyframes as often as one every 2 s.
- **Simplicity:** one cheap describer watches everything, so less depends on tuning. Design 2's regime classifier, budget allocator and tiers are all places where content could be silently under-analysed.

A builder should start from Design 2 but take Design 1's measurements, its simpler first version and its stated pass/fail test.

**2. More advanced: Design 2**

It aims clearly higher:

- per-segment regime routing and a novelty-scored "budget allocator";
- tiered paid and local backends;
- per-regime artifacts ("per-file snapshots over time, a log of commands run", a slide deck, a UI flow, a "production layer");
- hybrid text and image search, an MCP server, and secret blurring.

Design 1 has good ideas, such as write-back, region tracks that turn a HUD into "a series of numbers", and describing by segment ID so that "Code owns the times." Its ceiling is narrower, and embeddings and local vision are held back "Only if the evaluation asks for them."

**3. More thoroughly worked out: Design 2, moderately**

Design 2 spells out more mechanisms. Examples include "stable for about 0.75–1 s", phase correlation to recognise scrolls, the regime table with signals and routes, keyframe limits per regime, the input and output of each interpretation call, per-content-type costs, and WSL memory settings.

Design 1 is stronger on figures and worked cases. It shows the cost arithmetic ("about 360k tokens, or $0.11"), walks through "Three cases end to end", gives a mock overview and timeline, and labels what is "Not yet measured." Several of Design 2's numbers are bare estimates. It still works out more of the parts.

{"better": 2, "advanced": 2, "thorough": 2, "confidence": "low"}

# Pair BD (Design 1 = B, Design 2 = D)

## 1. Better design overall: Design 1, by a moderate margin

**What decided it**

- **Cost, which the requester stressed.** Design 1 comes to "about $0.15–0.20 per hour of video" and offers a triage mode: "*Quick*: … about $0.01/h". Design 2's own table gives "~$0.30" for a 20-minute tutorial (about $0.90/h) and "~$0.45" for a one-hour talk. It admits "Most of the money goes to synthesis", because it runs Opus over every video up front. Escalation "might add $0.20–$1" more per tutorial.
- **Unknown future questions.** Design 1 says "The questions aren't known when a video is processed". It adds `look` and `ocr` tools whose "answers [are written] back as records". Design 2's server "stays deterministic, with no LLM calls", so precision is mostly fixed at ingest, apart from the agent opening saved frames.
- **Testing whether the design is justified.** Design 1 requires that it "beat 'transcript only' on accuracy, and 'Gemini watches the video for each question' on cost". Design 2 has a good eval but no baseline that could show the whole pipeline is unnecessary.
- **Grounding.** Design 1 ties choices to stated measurements ("RapidOCR takes 2–3 s per 720p frame on the CPU") and lists what is unmeasured, with a judge for each. Design 2's "OCR: roughly 10+ full-HD frames per second" and "on the order of 10 minutes" are labelled estimates with no basis given.
- **Motion and sound.** Design 1's describer watches and hears the video. Design 2 infers actions from "2–8 consecutive keyframes", and its music handling rests on tags and descriptors. Its capped 3-hour stream gets about 1,100 frames, roughly one per 10 seconds.

**Where Design 2 is clearly stronger, and worth grafting onto Design 1**

- **Secrets.** "Matching regions are blurred before any frame leaves your machine", plus `--local-only`. Design 1 sends whole videos to Google and only asks permission, with a per-video local-only flag.
- **Prompt injection.** Extracted content "is marked as quoted data". Design 1 has nothing on this.
- **Code.** Design 2 rebuilds indentation and stitches scrolled views now. Design 1 defers "Rebuilding code layout from OCR boxes" to step 5, a real gap for coding tutorials.

## 2. More advanced: Design 2

- It reconstructs things, not just records them: "code files as they appear over time", "like a text panorama", `commands.sh`, `slides.md` and `steps.json`.
- It adapts sampling to footage type ("The method depends on the regime").
- It adds cross-modal correction ("'use effect' becomes `useEffect`"), structure and UI-flow tracks, an MCP server, and budget-driven degradation.

Design 1 has ambitious ideas too: a store where "the record grows with use", and HUD boxes turned into number series. Its region tracks and code layout are later steps, though.

## 3. More thoroughly worked out: Design 2, narrowly

- **Design 2 explains more of the mechanisms.**
  - Layout masking by "Per-pixel variance over time".
  - Keyframe rules for each regime.
  - Specific Whisper guards: "no-speech probability, abnormal compression ratio, or repeated n-grams".
  - The cache key `hash(input artifact hashes, stage code version, config, model id)`.
  - A validator for uncited interpretations.
  - An ordered fallback when over budget.
  - WSL settings.
- **Design 1 is better on figures and trade-offs.** It has an alternatives table with reasons, per-stage timings with their evidence, a concrete record schema and three end-to-end cases. Several of its mechanisms are only named, such as how moving regions are detected ("masked") or how chapters are formed.

{"better": 1, "advanced": 2, "thorough": 2, "confidence": "medium"}

# Pair CA (Design 1 = C, Design 2 = A)

## 1. Better design overall: Design 2

Both designs share the right skeleton: local evidence first, a paid model only for interpretation, timestamps grounded in frames, lazy deepening with write-back, content-addressed stages and an evaluation set. Design 2 is stronger where the requester's use cases are hardest.

- **Exact code and commands.** Design 2 rules that "A vision model is never allowed to be the source of code, commands, or numbers", then makes that workable with multi-frame voting, indentation from "(x_first_char − x_text_origin) / char_width", and explicit "lines 41–63 never shown" markers. Design 1 instead sends code regions to "a VLM transcription that keeps indentation". It only offers a warning ("code transcribed by VLM: verify before running") for what agents will execute.
- **Checking the model's output.** Design 2 validates quotes against the evidence ("Otherwise it is marked `[unverified]`"). Design 1 grounds timestamps ("`t_ref` must be one of the frame timestamps provided") but has no comparable check on quoted text.
- **Proving it works.** Design 2's test that "an agent follows `procedure.md` in a sandbox and the result must run" is a sharp end-to-end check. Design 1 has a similar "*do-it* tasks" idea, less developed.

Design 1 does win on some real points, which should be carried into Design 2:

- **Prompt injection.** Design 1 covers it ("It is data, not instructions"). Design 2 never mentions it, a serious omission for a layer that agents will act on.
- **Secrets.** Design 1's scan "runs *before* any frame leaves the machine". Design 2 offers only an "optional redaction pass… before views are rendered", by which point frames may already have been uploaded.
- **Short clips.** "Send the whole clip natively with audio" is simpler and likely better than cutting a 30-second clip into regimes and units.
- **Focus and buildability.** Design 1 is leaner, and its "Version 1 promises snapshots and diffs, not files" is a sensible restraint. Design 2 carries more machinery that could stall.

Design 2's milestones are each usable on their own, which contains that last risk.

## 2. More advanced: Design 2

Design 2 reaches for more:

- code reconstruction with per-file version history and tree-sitter repair
- HUD time series for games
- UI action inference with cursor tracking
- music analysis leading to a "**cut-on-beat ratio**" for studying how something was made
- a shared "brief" so units can run in parallel with consistent names and terms
- fixes to speech transcription from on-screen terms
- per-window coverage and grounding checks

Design 1 names several of the same goals more modestly: a "production layer" with "shot list, cut pacing, transition types", "code-file reconstruction" as a later improvement, and "OCR vocabulary for ASR" as a second iteration. Its ceiling is good but lower.

## 3. More thoroughly worked out: Design 2

Design 2 explains mechanisms that Design 1 mostly names.

| Topic | Design 1 | Design 2 |
|---|---|---|
| Scrolls and code | "Scrolls are recorded as offsets and the views stitched" | Stitching by gutter line numbers or overlap, named text events, consensus and repair limits |
| Segmentation | Merge regime windows; a segment is the unit | Boundary signals, a dynamic program and target lengths per regime |
| Captions | Manual is primary, auto is a cross-check | Grades, detection heuristics, "WER > 30%, demote" |
| Cost | A table of ranges such as "$0.05–0.20" | Token counts per video type, stated assumptions, a comparison with native upload, an order of degradation when over budget |
| GPU and memory | One model at a time, two scheduling modes | Residency groups with VRAM figures, a RAM target, throughput by step |

Design 2 also adds a failure-mode table and week-one spikes. Some of its specific model claims and figures are unverified, as are some of Design 1's, but Design 2 labels its local timings as estimates and plans to measure them.

{"better": 2, "advanced": 2, "thorough": 2, "confidence": "medium"}

# Pair CB (Design 1 = C, Design 2 = B)

**1. Better design to build on: Design 2, narrowly**

The two share a skeleton: local tools measure speech, text and timing, paid models interpret, records are timestamped, and agents can zoom in later with results written back. Design 2 is the safer base.

- **Simpler where failure is likely.** Design 2 runs one cheap pass over everything and says "Both picture detectors run on every video… without a per-video 'kind' switch." Design 1 depends on five regimes chosen by "a few readable rules, using hysteresis", plus a budget allocator and tiers. A misclassified stretch gets the wrong extraction; `static_screen` gets "little or no VLM use".
- **Better grounded for this machine.** Design 2 reports measurements such as "RapidOCR takes 2–3 s per 720p frame on the CPU" and "only 8–15 of 44 screen states fell near a detected cut". It also lists what is "Not yet measured". I can't verify these. Design 1's "OCR: about 1 min" per hour of video looks very optimistic, even allowing for a GPU, and it feeds the "10–30 minutes" total.
- **Clearer test of whether to build it.** Design 2 says it "must beat 'transcript only' on accuracy, and 'Gemini watches the video for each question' on cost at equal accuracy".

Design 1 is ahead in places Design 2 should borrow from:

- **Secrets and injection.** It has a secret scan that "runs before any frame leaves the machine" and treats extracted content as "data, not instructions". Design 2 has neither, a real gap for personal recordings.
- **Speech on music.** "Only send VAD speech spans to ASR" guards against invented text. Design 2 says "Transcription only confirms the silence", which is risky with Whisper.
- **Code indentation.** Design 1 transcribes code with a VLM at ingest. Design 2 leaves it to a later `frame --crop` call.
- **WSL setup.** Design 1 covers the memory limit and keeping the library off `/mnt/c`.

**2. More advanced: Design 1**

It aims clearly higher:

- "Spend follows information, not duration", with a novelty-scored allocator.
- Scroll detection and stitching, and "before/after pairs" to infer actions.
- "Use screen text as vocabulary" for speech recognition.
- Code snapshots, slide decks, UI flows and a "production layer".
- Secret blurring, semantic and image search, and a local-model backend.

Design 2 defers much of this: "Region tracks" and "Rebuilding code layout" come later, and embeddings and local vision come "Only if the evaluation asks".

**3. More thoroughly worked out: Design 1**

It works out more of the mechanisms:

- Keyframe rules with numbers ("stable for about 0.75–1 s", limits per regime).
- How to mask constantly changing tiles.
- Prompts and output schema per regime, with `t_ref` restricted to supplied frame times.
- A cost table by video type, the stage cache key and GPU scheduling.

Design 2 is stronger on evidence and worked cases ("Three cases end to end", per-stage timings, scoring within "±3 s"). Several of its parts are only briefly stated, though, such as the structure pass and how chapters are formed. Design 1 also only names some things, such as the artifact plugins.

{"better": 2, "advanced": 1, "thorough": 1, "confidence": "low"}

# Pair CD (Design 1 = C, Design 2 = D)

**1. Better design overall: Design 1**

Both share the same core: local perception, evidence kept apart from interpretation, settle-frame keyframes, masking of facecam and chat regions, text diffs, a stage cache and an evaluation set. These decided it:

- **Motion footage.** Design 1 routes the `motion` regime to "short low-res clips → native video model", and sends short music clips whole to capture "motion and music-to-picture timing that keyframes miss". Design 2 mentions video-native input as "an optional backend for one stage" but never wires it in. Gameplay gets "shot boundaries plus frames at a base rate (for example 1 every 2–5 s)", which cannot show much of what happens between frames. It concedes that "High-motion footage is lossy by nature."
- **Going back for detail.** Design 1's `inspect(video, t0, t1, question)` samples a range densely and "**appends the answer as evidence**", with a coverage map saying where detail is thin. Design 2's server "stays deterministic, with no LLM calls", and `frame(t)` returns only the nearest keyframe already taken. A first-pass miss stays missed unless something is reprocessed.
- **Cost.** The requester runs many videos. Design 1 estimates "$0.05–0.20" per hour of coding tutorial. Design 2 estimates "~$0.30 / ~$0.15" per *20 minutes*, mostly because it uses Opus for synthesis ("Most of the money goes to synthesis"). These are each design's own figures; I did not verify either set of prices.
- **Baseline.** Design 1 prices the obvious alternative ("about $0.10 per hour"), says "cost is not why the pipeline exists", and makes beating it an evaluation target. Design 2 dismisses video-native input mostly with qualitative claims.

Design 2 is better in places worth borrowing:
- a validator that "rejects interpreted items that cite nothing"
- concrete Whisper guards (no-speech probability, compression ratio, repeated n-grams)
- ground truth for code text from "your own screen recordings of a repo you have"
- a cleaner privacy story

Design 1 has a real gap on privacy. It blurs OCR hits in frames, but its native clip path for motion and short videos has no stated redaction.

**2. More advanced: Design 1**

Its ceiling is higher because of on-demand re-analysis that accumulates in the record, hybrid text and image search across a whole library, native-video interpretation for motion, a novelty-scored "Budget allocator", and a "production layer" for how-was-this-made questions.

Design 2 has some clever pieces: "Cross-modal cleanup" with before and after recorded, scroll stitching "like a text panorama", indentation rebuilt from box positions, a contact-sheet profiler, and `steps.json`. These mostly sharpen a fixed, one-pass bundle.

**3. More thoroughly worked out: Design 1, narrowly**

Design 1 gives example evidence and event records, a regime → signal → route table, keyframe limits ("at least one every 30–60 s on screens"), per-stage compute times, VRAM footprints, scheduling for bulk and single-video runs, and rejected alternatives.

Design 2 is close. It is stronger on caption policy, hallucination filtering, validation, the order of budget degradation ("raise the deduplication threshold, then skip escalation"), and a cost table split by stage. It is thinner on how native motion would be handled and on VRAM and compute detail.

{"better": 1, "advanced": 1, "thorough": 1, "confidence": "medium"}

# Pair DA (Design 1 = D, Design 2 = A)

**Design 2 wins all three.** Design 1 is a sound, compact design with a few safety points that Design 2 should borrow.

## 1. Better overall: Design 2

- **Cost, which the requester flagged.** Design 1 sends synthesis to an expensive model ("**Model: Opus 5.5** at low effort") and concedes "Most of the money goes to synthesis." Its table gives ~$0.45 for a 60-minute talk and ~$0.30 for a 20-minute tutorial. Design 2 estimates "about **$0.02–0.16 per hour**" and adds a budget allocator. Both are estimates from different providers' prices that I haven't verified, but the gap matters across many videos.
- **Coding videos.** Design 1 says to "rebuild indentation from x positions" and "Stitch scrolled views." Design 2 also does these, and adds "Multi-frame consensus," tree-sitter repair limited to flagged lines, "explicit unknown ranges (`# [vtx: lines 41–63 never shown]`)," and a check that commands in `procedure.md` "must match **exactly**."
- **Questions nobody anticipated.** Design 1's server "stays deterministic, with no LLM calls." An agent can only fetch a stored keyframe. Design 2's `look(t0, t1, question)` extracts denser frames or a clip and saves the answer, so lean ingest doesn't lose information.

**Where Design 1 is stronger, and worth taking into Design 2:**

- Secrets are "**blurred before any frame leaves your machine**." Design 2 only offers an "optional redaction pass… before views are rendered," which doesn't protect what goes to the cloud. This is a real gap for the user's own recordings.
- Design 1 marks video content as quoted data because a video can contain "ignore previous instructions." Design 2 never addresses this, although its agents are meant to run commands taken from videos.
- Design 1 is much easier to build. Design 2 carries a risk of over-building before anything proves useful, though its M1 ("evidence only, no LLM") limits that.

## 2. More advanced: Design 2

Design 2 reaches further in several places:

- on-demand deepening with `look()`
- reconstructed file version histories
- HUD time series
- `production.md` with a "**cut-on-beat ratio**"
- cross-video search through a library catalog
- short native clips for motion-heavy windows
- an end-to-end test where "an agent follows `procedure.md` in a sandbox and the result must run"

Design 1 has good ideas at a smaller scale, such as hierarchical synthesis, a "structure track" for how a video was made, and an MCP query layer.

## 3. More thoroughly worked out: Design 2

It specifies mechanisms where Design 1 often names them:

| Topic | Design 1 | Design 2 |
|---|---|---|
| Captions | "simple checks" for human, auto or translated | grading table, spot-check on random windows, demote if "WER > 30%" |
| Segmentation | "about 10-minute windows" | boundary signals, a dynamic program, target lengths per regime |
| Model calls | "2–8 consecutive keyframes… structured JSON" | evidence packet layout, output schema, prompt rules, frame budget allocator |
| GPU | load one model at a time | residency groups with approximate VRAM per model, a RAM target, `.wslconfig` |
| Evaluation | ~25 videos, metric list | ~40 videos, question categories including unanswerable ones, regression gate, week-one spikes |

Design 2 also shows token and cost figures per video type, which can be checked; the main per-unit rows I spot-checked are arithmetically consistent. Its weaknesses are some repetition between the opening summary and section 0, and many specific model and version claims that would need verification. Its own week-one tests cover only some of them.

{"better": 2, "advanced": 2, "thorough": 2, "confidence": "high"}

# Pair DB (Design 1 = D, Design 2 = B)

## 1. Better overall: Design 2, narrowly

- **The agent can go back to the video.** Design 2 offers `frame` ("exact frame from the source file"), `ocr` ("full-resolution re-read") and `look <video> 18:30-19:10 "which port…"`, with answers written back. Design 1 returns only "the nearest keyframe image", and its server is "deterministic, with no LLM calls". If keyframe selection misses something in Design 1, the agent has no listed way to recover it.
- **Cost fits "a lot of videos".** Design 2 estimates "$0.15–0.20 per hour of video", with a "Quick" depth at "$0.01/h". Design 1's own table gives "~$0.45" for a 60-minute talk, mostly from running Opus on every video ("Most of the money goes to synthesis").
- **It tests whether it should exist.** It must beat "'transcript only' on accuracy, and 'Gemini watches the video for each question' on cost". Design 1 has a good eval set but no baseline to beat.

Design 1 is better in places that should be carried over:

- **Grounded vision calls.** Each call gets keyframes "plus that window's OCR text states and transcript". Design 2's describer is only said to get "the segment list with IDs", and it watches at low resolution.
- **Safety.** Design 1 blurs secrets "before any frame leaves your machine" and marks video text as quoted data against injection. Design 2 covers neither, although it proposes sending your own recordings to Google.
- **Code recovery.** "Stitch scrolled views… like a text panorama" is in Design 1's second build step. Design 2 leaves "Rebuilding code layout from OCR boxes" to step 5.

Design 2's other risks are a second vendor, an untested fix for Gemini's timing, and slow CPU OCR ("~5–50 min").

## 2. More advanced: Design 2

Its ceiling is higher because the record "grows with use". Other layers ("a step extractor, a style study, a game event log") write into the same store, and search runs across videos (`<video|all>`).

Design 1 aims higher at what it produces during ingest: `artifacts/code/`, `commands.sh`, `steps.json`, a "UI-flow track", lyrics with Demucs, and cross-modal correction of the transcript. Those are substantial, but they are fixed at processing time.

## 3. More thoroughly worked out: Design 1, narrowly

Design 1 explains more of its mechanisms:

- keyframe rules for each footage type ("settle frame when a change stops… about 0.5–1 s");
- masking by "per-pixel variance over time";
- scroll detection by "phase correlation";
- Whisper hallucination guards;
- a policy for human, auto and translated captions;
- cache keys, a validator and WSL memory settings.

Design 2 is stronger on figures and cases. It reports measured timings ("RapidOCR takes 2–3 s per 720p frame"), shows its cost arithmetic, gives a record schema and a mock overview, and walks through three cases. Design 1's throughput figures are estimates ("Measure these on your corpus"). Several of Design 2's stages are little more than a table row or a deferred item, such as speakers, region tracks and code layout.

{"better": 2, "advanced": 2, "thorough": 1, "confidence": "medium"}

# Pair DC (Design 1 = D, Design 2 = C)

## 1. Better overall: Design 2

Both share a strong core: local speech recognition and OCR, change-based keyframes, text states with diffs, observed kept apart from inferred, cached stages and an evaluation set. Design 2 wins on three points that matter for this request.

- **Motion.** The request includes game footage, music clips and studying how things were made. Design 2 says native video is "the **right tool for motion**" and sends motion segments and short clips that way. Design 1 relies on keyframes for gameplay ("1 every 2–5 s") and concedes that "High-motion footage is lossy by nature". Events between frames can simply be lost.
- **Recovering from a thin first pass.** Design 2's `inspect(video, t0, t1, question)` samples a range densely and "**appends the answer as evidence**". Design 1's server "stays deterministic, with no LLM calls". An agent can fetch the nearest existing keyframe, but cannot get anything that was never sampled.
- **Cost.** Design 1 puts Opus on synthesis and admits "Most of the money goes to synthesis", at about $0.30 for a 20-minute tutorial and $1.30 for a 3-hour stream (batch halves these). Design 2 estimates "$0.05–0.20" per tutorial hour and lets you cap the stream. For "a lot of videos" this matters. These rest on each design's quoted prices, which I haven't verified.

Design 1 has things worth borrowing:

- a validator that "rejects interpreted items that cite nothing"
- specific Whisper guards ("abnormal compression ratio, or repeated n-grams")
- forced alignment of human captions
- cross-modal correction ("use effect" becomes `useEffect`)
- using your own repos as ground truth for code accuracy

## 2. More advanced: Design 2

It aims higher:

- on-demand deepening with write-back
- native-video routing
- a "Budget allocator. Score each segment by novelty"
- library-wide hybrid text search with optional image embeddings
- a coverage map so agents dig deeper "instead of concluding 'it isn't in the video.'"

Design 1's query layer is "SQLite full-text search" within a bundle, plus range and frame lookups. Its ambitions in code reconstruction ("like a text panorama") and cited interpretation are good, but Design 2 covers scroll stitching and code artifacts too, though later and more cautiously ("Version 1 promises snapshots and diffs, not files").

## 3. More thoroughly worked out: Design 2, narrowly

Design 2 works out more of its choices:

- a regime table mapping signals to extraction routes
- evidence and event JSON examples
- keyframe limits per regime
- baseline token arithmetic ("an hour is roughly 340k tokens")
- local compute time broken down by component
- evaluation baselines tied to the specific open decisions
- "What I rejected, and why"

It also catches cases Design 1 misses, such as separate OBS audio tracks and Python dependency conflicts between NeMo, Paddle and PyTorch.

Design 1 is close, and deeper in places: caption classification ("rolling duplicate lines and missing punctuation mean auto"), rebuilding code indentation "from x positions of the text boxes", and a cost table with keyframe counts.

{"better": 2, "advanced": 2, "thorough": 2, "confidence": "medium"}