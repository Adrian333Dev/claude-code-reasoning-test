# Design: turning a video into an evidence bundle an AI agent can read

## Summary

The tool turns a video into an **evidence bundle**: one directory per video. Every observation in it is tied to a time span, and these layers are kept apart:

1. **Evidence**: what was said, what text was on screen, which frames, which sounds. These come from deterministic tools that run locally.
2. **Interpretation**: descriptions, actions, chapters and procedures written by a model. Each of these must point to the evidence it rests on.

On top of that sits a readable document with several levels of detail, so an agent can read a short overview first and then open exactly the time range it needs. Keyframe images are kept, so an agent that can see images can check a claim against the frame.

The way the work is split, in one line: **local GPU and CPU handle perception, cheap remote models look at pixels, and a strong model only reads text.** Frames are chosen when the picture changes, not at a fixed rate. Every stage is cached by content, so a better model later means re-running one layer, not the whole video.

Seven decisions carry most of the weight. The rest of this answer is detail and rationale.

1. **Keep evidence and interpretation separate, and make interpretation cite evidence.** Downstream agents will treat the text as true, so they need to know what was observed and what was inferred. When something better comes along, you can redo the interpretation without redoing perception.
2. **Time is the primary key.** Everything is an interval on one normalized timeline, so any question can be narrowed to "what happened between t0 and t1."
3. **Pick frames by visual change, adjusted to the kind of footage.** Fixed-rate sampling wastes money on static screencasts and misses things in game footage. Most of the cost-versus-fidelity tradeoff is decided here.
4. **Local perception, remote cognition.** The RTX 3060 runs speech recognition, OCR, voice detection, shot detection and audio tagging, which are deterministic and free. Paid models only see a small set of chosen frames plus text.
5. **Multi-level output.** A roughly 500-token card, a chapter outline, a full timeline split by chapter, and raw JSONL tracks. An agent never has to load 150k tokens to answer a question about one minute.
6. **Content-addressed, resumable stages, scheduled stage by stage on the GPU.** Load each model once and run a queue of videos through it. Never re-run work whose inputs haven't changed.
7. **A built-in eval set from day one.** This is the base of everything else you build, so "did this change make bundles better or worse?" needs an automatic answer.

---

## 1. Why not just send the video to a video-native model?

That's the obvious first idea. Some providers accept video directly at about 1 frame per second plus audio. I'd keep it as an optional backend for one stage, but it shouldn't be the backbone:

- **Timestamps aren't reliable.** Models summarizing a long video drift and make up times. Your agents need to say "at 12:03 they changed line 14" and be right.
- **1 fps at reduced resolution loses code.** The text a coding tutorial is about gets blurred away. Small fonts need full-resolution crops.
- **Cost grows with length, not content.** A 3-hour stream with 2 hours of static screen costs as much as 3 hours of action.
- **You can't check it or reuse parts of it.** One opaque answer: no evidence to cite, no partial re-runs, and you depend on one vendor.
- **Hours-long input** exceeds context limits or gets badly downsampled.

---

## 2. What the bundle looks like

```
bundles/<sha256-prefix>/
  manifest.json          # source info, tracks present, coverage, quality flags, models+versions, cost, schema_version
  video.md               # L0 card + L1 chapter outline + links to timeline parts
  timeline/
    01_00-00-00_intro.md # L2: full interleaved timeline, one file per chapter (grep-friendly)
    02_00-04-12_setup.md
  tracks/                # L3: raw, lossless-ish, machine-readable
    speech.jsonl         # utterances with word timings, speaker, origin, confidence
    captions.source.vtt  # original captions, untouched
    shots.jsonl
    segments.jsonl       # regime + layout regions per segment
    keyframes.jsonl      # t, path, why selected, phash, region changed
    screen_text.jsonl    # text states (code/slide/ui/hud/chat/subtitle), with diffs
    audio_events.jsonl
    visual.jsonl         # VLM descriptions/actions (interpretation, cites keyframes)
    events.jsonl         # synthesized "what happens" (interpretation, cites evidence ids)
    chapters.json, steps.json, entities.json
  artifacts/             # reconstructed things: code files as they appear over time, slide deck text, command list
    code/src_app.ts@00-12-40.ts
    slides.md
    commands.sh
  frames/                # keyframes, WebP, named by ms: f_000732400.webp
```

### Levels of detail

- **L0 card** (about 500 tokens): what this is, how long, which languages, who speaks, the type of footage, a 3-sentence summary, and quality warnings ("no speech; 01:10:00–01:25:00 blurry, OCR unreliable").
- **L1 outline** (2–5k tokens): chapters with time ranges and short summaries, plus extracted steps for tutorials.
- **L2 timeline**: one line per observation. Each line starts with a timestamp and a fixed tag, so `grep` works:

```
[00:12:31] SAY(Speaker A): "so now we wire up the router"
[00:12:33] SCREEN: VS Code, file src/app.ts, terminal open below  {kf:f_000753000}
[00:12:35-00:12:58] ACTION: types lines 3–9 in src/app.ts  {ev:ts_0412→ts_0413}
[00:12:58] TEXT(code, src/app.ts L1-12):
    ```ts
    import { Router } from "express";
    ...
    ```
[00:13:02] AUDIO: keyboard typing; background music stops
[00:13:10] SAY(Speaker A): "…and run it" 
[00:13:12] TEXT(terminal): $ npm run dev → "listening on :3000"
```

- **L3**: JSONL tracks with IDs, confidence and origin, for exact quotes, word timings and tooling.

### Querying

A thin CLI and MCP server over the bundle gives agents a few calls: `overview`, `range(t0,t1)`, `search(q)` (SQLite full-text search over all tracks), `frame(t)` (returns the nearest keyframe image), and `text_at(t)` (the screen-text state at that moment). The server stays deterministic, with no LLM calls. Agents bring their own reasoning.

### Origin and trust

Every item carries `origin` (`caption_human | caption_auto | asr | ocr | vlm | llm | detector`), `model@version`, `conf`, and for interpreted items, `evidence: [ids]`. A validator rejects interpreted items that cite nothing or cite times outside their span. Everything extracted from the video (on-screen text, speech) is marked as quoted data, because a video can contain "ignore previous instructions" and your agents will read it.

---

## 3. Pipeline

```
ingest → signals → profile → keyframes ─┬→ OCR/text-states ─┐
   │                                     └→ VLM perception ──┤
   └→ audio: VAD → ASR/caption-align → diarize; audio tags ──┴→ fusion/cleanup → synthesis → render+validate
```

### 3.0 Ingest

- Run `ffprobe` and compute a sha256, which becomes the bundle ID and cache root. Normalize the timeline: container `start_time` offsets, variable frame rate, and rotation. Get this wrong and every timestamp is off.
- Pull audio out once as 16 kHz mono FLAC.
- **Captions:** parse sidecar VTT, SRT, TTML, YouTube json3 and ASS, plus embedded subtitle streams. Label each source *human*, *auto* or *translated* using simple checks: rolling duplicate lines and missing punctuation mean auto; a language different from the audio means translated. Remove the rolling duplicates YouTube auto-captions produce.
- **Optional `meta.json` from your fetcher:** title, description, author chapters, tags. It's free context: author chapters seed the outline, and title and description words feed the speech recognizer's vocabulary hints.

### 3.1 Cheap signal pass (CPU with NVDEC, no models)

Decode at low resolution (about 320 px wide, 4 fps; for very long streams, first a keyframe-only pass with `-skip_frame nokey`). Per sample compute:

- frame difference and the *bounding box of what changed*
- perceptual hash
- motion magnitude
- a text-likeness score from edge density
- scrolling, detected as a pure vertical shift via phase correlation

Shot boundaries come from TransNetV2 on the GPU, or PySceneDetect on the CPU.

**Layout analysis** is easy to overlook. Per-pixel variance over time finds regions that stay put or keep changing: a webcam box, a chat column, a game HUD, a clock, a blinking cursor. These get **masked out of change detection**. Without masking, a webcam overlay or scrolling chat triggers a keyframe every second and wrecks change-based sampling on streams. The regions are kept and labeled, so the webcam region is treated as a talking head and the chat region becomes an optional low-priority track.

Audio: Silero VAD finds speech regions; loudness is measured; a speech/music/silence classifier runs.

### 3.2 Profiling (auto-detect footage type, with a user override)

Each segment gets a *regime*: `static_screen`, `typing/editing`, `slides`, `talking_head`, `camera_footage`, `gameplay/high_motion`, or `music/visualizer`. Rules from the signals do most of the work. Add one cheap vision call on a **contact sheet**: a 4×4 grid of thumbnails sampled across the video, about 1.5k image tokens, for a few hundredths of a cent. It labels the overall type and spots things rules can't, such as "IDE", "game: strategy", "slides with presenter inset". Mixed videos are normal: a talk can switch between slides, a live demo and Q&A. That's why the regime is per segment.

### 3.3 Keyframe selection (where cost and fidelity are decided)

The method depends on the regime:

- **Screen, slides, UI:** take a **settle frame** when a change stops (the region diff stays near zero for about 0.5–1 s). This avoids half-drawn transitions and half-typed lines. During long continuous typing, also take a frame every 5–10 s. Scrolling is recorded as such, so text can be stitched later.
- **Motion and gameplay:** take shot boundaries plus frames at a base rate (for example 1 every 2–5 s). Deduplicate by image-embedding similarity (SigLIP) and raise the rate where novelty spikes (new scene, big HUD change, audio event).
- **Talking head:** sample sparsely. One frame per shot is usually enough.
- **Budget:** a per-minute cap and a per-video cap. When over the cap, drop the least novel frames first.

Keyframes are re-extracted from the source at **full resolution** with accurate seeking. Every frame records *why* it was picked, which is useful for debugging and evals.

### 3.4 Speech (local GPU)

- **Default model:** faster-whisper `large-v3-turbo` (int8/fp16, a few GB of VRAM, many times faster than real time on a 3060) with word timestamps, restricted to VAD speech regions. NVIDIA Parakeet/Canary-class models are worth testing if most of your material is English: they're very fast and have good timestamps. Let your eval set decide.
- **Hallucination guards** (Whisper invents "thanks for watching" over music and silence): only transcribe VAD speech; drop segments with high no-speech probability, abnormal compression ratio, or repeated n-grams; and mark speech over music as low confidence.
- **Vocabulary hints:** pass words from the title, description and early OCR (function names, product names) as the initial prompt or hotwords. This makes a large difference on technical videos.
- **Caption policy:**
  - Human captions are treated as the text. Speech recognition is only used to align them for word timing (forced alignment).
  - Auto captions are replaced by your own recognition, but kept as a cross-check.
  - Translated captions are kept as a separate track.
- **Diarization:** pyannote, run only when there's enough speech. Real names are attached only from evidence: on-screen name banners, self-introductions, metadata. Never from faces.
- **Code-switching:** detect language per segment, not per file.

### 3.5 Screen text (local GPU)

- **OCR:** PaddleOCR (PP-OCR v5-class; Surya and docTR are alternatives) on full-resolution keyframes, or on crops of the changed region. Never on downscaled frames.
- **Text states, not per-frame dumps.** Group OCR lines by layout region and follow them over time. Each state is `{region, kind, lines, t0, t1, diff_from_prev}`. That's how "what was typed" becomes a diff and stays out of the timeline as a hundred near-identical OCR blocks.
- **Code:** detect monospace regions; rebuild indentation from x positions of the text boxes; take the file name from the tab or title bar. **Stitch scrolled views** by overlapping line sequences, like a text panorama, to recover more of a file than any one frame shows. Output goes to `artifacts/code/`.
- **Burned-in subtitles:** bottom-of-frame text that matches the transcript is labeled `subtitle` and not repeated as screen text.
- **Leaked secrets:** regexes in the style of gitleaks (API keys, tokens, `.env` lines) run on OCR output. Matching regions are **blurred before any frame leaves your machine** and redacted in the bundle. Your own recordings will contain secrets eventually. A strict `--local-only` mode skips all remote calls.

### 3.6 Audio understanding (local)

- **Event tags** on non-speech audio (PANNs or BEATs class): music, applause, laughter, typing, gunfire, UI sounds.
- **Music descriptors:** tempo, loudness envelope, rough key, speech-over-music flags.
- **Lyrics** only when singing is detected, optionally after Demucs vocal separation, always labeled low confidence.

This is what makes "short clip with music, no speech" produce something useful instead of an empty transcript.

### 3.7 Visual perception (remote vision model, cheap tier)

**One call per segment, not per frame.** Each call gets 2–8 consecutive keyframes plus that window's OCR text states and transcript, and asks for structured JSON:

- scene and on-screen elements
- **actions between frames** (what changed and what the person did)
- corrections to OCR where the image clearly shows otherwise
- entities

Sequences give you *events*; single frames only give you descriptions. The OCR and transcript ground the model ("don't transcribe text that isn't in the OCR unless clearly legible; mark uncertainty").

- **Default model: Claude Haiku 5.5** at low effort, through the Batch API in bulk mode.
- **Escalate** to a stronger model (Sonnet 5.5) only on triggers: text-dense code or slide frames with low OCR confidence, or where the vision output and OCR disagree. Send crops at native resolution.
- **Local alternative:** a 4-bit Qwen-VL-class 7–8B model fits in 12 GB VRAM, but on your hardware it's slow and squeezes system RAM. Keep it as the `--local-only` backend, not the default.

### 3.8 Fusion and synthesis (remote, text only)

1. **Cross-modal cleanup:** fix recognition errors using on-screen terms (e.g. "use effect" becomes `useEffect` when it's on screen) and align speech with the slide or file shown. Every change is recorded with before and after.
2. **Events, chapters, steps, entities:** a text-only model over the merged timeline. Built **hierarchically** for long videos:
   - about 10-minute windows produce window summaries and events
   - those produce chapters
   - chapters produce the L0 card

   Each level cites the IDs below it. For tutorials, `steps.json` is the "follow along" product: ordered steps with exact commands and code taken from screen-text states, not paraphrased.
3. **"How it was made"** gets a structure track: the shot list with durations and cut rhythm, transitions, text overlays, B-roll, and music cues against the edit. App recordings get a UI-flow track: screens visited and the actions between them.
4. **Model:** Opus 5.5 at low effort. It's the quality-critical step but costs only cents per video because the input is text. Sonnet 5.5 is a config switch; let the eval decide.

### 3.9 Render and validate

- Render the markdown levels.
- Build the SQLite full-text index.
- Validate: timestamps within duration, evidence IDs exist, no uncited interpretation, frame files exist.
- Write a **coverage report** to the manifest: fraction of the video with visual samples, speech-recognition confidence by region, stages skipped or downgraded and why (for example "budget cap: sampling reduced in 00:40–01:30").

An agent that knows where the bundle is weak can say "unclear" instead of making something up.

---

## 4. Running it on your machine

- **GPU scheduling, stage by stage:** 12 GB can't comfortably hold the recognizer, OCR, shot detector and a local vision model together. A single GPU worker loads one model, runs every queued video through it, then moves to the next model. That's more efficient than a full pipeline per video, and it avoids VRAM thrashing.
- **Three worker types**, coordinated by a small SQLite job table rather than Celery or Airflow:
  - the GPU worker
  - a CPU pool (decode, signals, layout, audio features) using about 12 of your 16 threads
  - an async API worker with rate limits, concurrency, retries, and a **Batch API** path (50% cheaper) for bulk runs
- **Caching:** each stage's output key is `hash(input artifact hashes, stage code version, config, model id)`. Remote responses are cached by `(frame hashes, prompt version, model)`. Changing the synthesis prompt re-runs synthesis only.
- **Memory:** stream frames and never hold a whole video. Low-resolution signals are a few MB per hour.
- **WSL specifics:**
  - Check `.wslconfig`: WSL2 usually gets only about half of Windows RAM by default. Set `memory=12GB` and add swap.
  - Keep videos and bundles on the Linux filesystem (`~/`), not `/mnt/c`, which is many times slower.
  - CUDA in WSL works through the Windows driver. NVDEC decoding needs an ffmpeg build with CUDA, or use torchcodec. CPU decoding at low resolution is an acceptable fallback.
- **Rough throughput on your hardware:**
  - 1 hour of speech: about 1–3 min with turbo, plus a few minutes for diarization
  - OCR: roughly 10+ full-HD frames per second
  - the signals pass: minutes per hour of 1080p

  So local work for an hour of video is on the order of 10 minutes, and the remote calls mostly run in parallel. Measure these on your corpus; they're estimates.

---

## 5. Cost

Prices: Haiku 5.5 is $0.10 / $0.50 per million input / output tokens, Sonnet 5.5 $2 / $10, Opus 5.5 $4 / $20. The Batch API halves these. Check current prices before relying on the numbers below. An image is roughly 1–1.6k tokens at about 1 megapixel.

| Video | Keyframes | Perception (Haiku) | Synthesis (Opus, low effort) | Total, realtime / batch |
|---|---|---|---|---|
| 20-min coding tutorial | ~150 in ~40 calls | ~$0.05 | ~$0.25 | **~$0.30 / ~$0.15** |
| 60-min slide talk | ~80 (one per slide) | ~$0.03 | ~$0.40 | **~$0.45 / ~$0.22** |
| 3-hour gameplay stream | ~1,100 (capped) | ~$0.30 | ~$1.00 (hierarchical) | **~$1.30 / ~$0.65** |
| 30-s music clip | ~10 | <$0.01 | ~$0.02 | **~$0.03** |

Escalating to stronger vision models on code-heavy segments might add $0.20–$1 to a tutorial. Two controls keep spending in check:

- **Budget enforcement:** before any remote stage, estimate tokens from the frame count. If the estimate is over `--budget`, raise the deduplication threshold, then skip escalation, then skip optional interpretation. Every degradation is recorded in the manifest.
- **Profiles:** `--fidelity cheap|standard|high` and `--profile auto|screencast|slides|gameplay|music|talk`.

Most of the money goes to synthesis, not frames. If cost becomes a problem, that's the first place to compare models with the eval.

---

## 6. Known limits (stated so the design can account for them)

- **Very short visuals** (a flash of text shorter than the sampling interval) can be missed. Change-triggered sampling catches most on screens. High-motion footage is lossy by nature, and the coverage report says so.
- **Code is only as complete as what was shown.** Stitching helps, but a file never fully scrolled into view stays partial, and artifacts are labeled with the line ranges actually seen.
- **People are described, not identified.** Names come only from explicit evidence.
- **Vision descriptions are interpretation.** Grounding prompts, evidence citations, OCR cross-checks and confidence fields reduce hallucination; they don't remove it. That's why frames stay in the bundle.

---

## 7. Evaluation (part of the first build, not later)

- **Golden set:** about 25 videos covering every kind you listed, including your own screen recordings of a repo you have. **Your own recordings give perfect ground truth for code-text accuracy**, because you have the actual files.
- **Metrics:**
  - word error rate (where human captions exist)
  - character error rate on code against the real source
  - recall of slides and steps
  - event timestamp error
  - **agent question-answering accuracy:** a fixed set of about 10 questions per video, answered by an agent using only the bundle and graded automatically
  - cost per video and wall time
- **Run it on every change** to models, thresholds or prompts. Per-stage model choices (Haiku vs Sonnet for perception, Opus vs Sonnet for synthesis) come from this, not from intuition.

---

## 8. Stack and interfaces

- **Python**, since the ML ecosystem is there: ffmpeg/PyAV/torchcodec, faster-whisper, pyannote, PaddleOCR, TransNetV2, Silero, SigLIP, and the official Anthropic SDK for remote calls. Model choice is configured per stage behind a small provider interface, so a stage can switch backends without the rest changing.
- **CLI:** `vidtext process <file> [--captions x.vtt] [--meta meta.json] [--profile auto] [--fidelity standard] [--budget 0.50] [--mode batch|realtime|local-only]`.
- **Query:** `vidtext query <bundle> overview|range|search|frame|text_at`, plus the same operations exposed as an MCP server for agents.
- **Stability:** `schema_version` in every file. New producers add fields and never repurpose old ones. Old bundles are upgraded by re-running only the stages whose version changed.

---

## 9. Build order

1. **End-to-end skeleton (usable):** ingest, captions, VAD and speech recognition, shot plus diff keyframes, OCR, per-segment Haiku perception, simple synthesis, renderer and validator, **the eval harness**, and the cache.
2. **Fidelity:** layout masking, settle detection, text states with diffs and scroll stitching, cross-modal cleanup, diarization, hierarchical chapters and steps, secret redaction.
3. **Scale and breadth:** Batch API mode, stage-by-stage GPU scheduler for queues, audio events and music, structure and UI-flow tracks, MCP server, local-only vision backend.

After step 1 you already have something agents can use, and every later step can be measured against the eval.
