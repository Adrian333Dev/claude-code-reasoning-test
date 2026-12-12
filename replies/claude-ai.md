I'll design this as a full architecture document. First I'm checking current model options and API prices, since cost is one of the main constraints.

The current numbers are in. Next I'm working out a cost model so the per-hour figures in the design come from calculation, not estimates.

The cost model is done. Now I'm writing the design document.

I've written the design as `video-to-text-design.md`. It covers decisions and the alternatives I rejected, each pipeline stage, the output format with example views, the agent tools, how it runs on your machine, a cost model, an evaluation plan, failure modes, build order, and what to test in the first week.

**The decision behind everything else:** sending the whole video to a cloud model is cheap now, so the case against it is accuracy, not cost.
- Gemini 3 charges 70 tokens per video frame at low resolution and 280 at high, plus 25 tokens per second of audio. By my calculation an hour costs about $0.12 on Flash-Lite.
- But Google's own guidance says high resolution is needed only for reading dense text or small details. Even at that setting, 1080p code in a 12-pixel font isn't reliable.
- One call also gives you a summary rather than a full record, with rough timestamps, and every new question pays for the video again.

So the design has two layers:
- **Evidence, all local:** speech-to-text, on-screen text recognition (OCR), change detection and audio tags. This is exact, dense and free.
- **Interpretation, from a cheap paid model:** it describes events and must cite the evidence frames. Its timestamps come only from those frames, and it is never the source of code or commands.

**What makes it hold up as a foundation:**
- **Spending follows content, not length.** Each segment of a video is labeled screen, slides, camera, game, edit or static. Frames are taken only when the screen has settled after a change. A webcam corner or chat pane is masked so it doesn't count as constant motion.
- **Screen text is handled carefully, which is what coding videos depend on.** Each text line is voted on across every frame it appears in. Indentation is worked out from position on screen, because OCR drops leading spaces. Unclear code is resolved by checking which reading actually parses. Lines that were never shown are marked as missing, not guessed.
- **One stored record, many generated views.** The record lives in SQLite with saved keyframes. Markdown views are built from it at fixed token budgets: overview, chapters, timeline, and job-specific views such as steps, code, slides, UI flow, game log and production notes.
- **Agents can ask for more detail later.** A `look(t0, t1, question)` tool runs a focused pass on a time window and saves the answer into the record. Processing can therefore stay light.
- **Model choice is left to testing.** Every model sits behind a swappable interface, and a test set picks between them. The hardest check: an agent follows the generated tutorial steps in a sandbox, and the result has to actually run.

**Cost:** about $0.02–0.16 per hour of video depending on type, using Gemini Flash-Lite in batch mode plus Flash for summarizing. These are calculations from assumed token counts, not measurements.
- Gemini 3.8 Flash's price goes up on 1 January: standard pricing of $1.5 / $7.5 per 1M tokens input / output will apply. The cost model already uses those prices.
- For speech, I picked Qwen3-ASR-1.7B as the default, which supports language identification and ASR for 52 languages and dialects. Its timing model only covers up to 5 minutes of speech in 11 languages, so the design splits audio at pauses and has a fallback for other languages.

**Not yet tested:** none of this has been run on your machine. The local speed figures (roughly 10–20 minutes of processing per hour of video) are estimates. The first-week tests at the end of the document check them, along with GPU video decoding (NVDEC) under WSL and OCR on your own code frames, before anything is built on top.

The next step is the first milestone: local-only processing plus the test set of about 40 videos with question sets, so every later model choice is based on measurements rather than guesses.

## Report (Seperate file I downloaded)

# vtx: turning videos into text that agents can work from

**Design document, v1, 12 Dec 2026**
Target machine: WSL2 on Windows, RTX 3060 12 GB, 16 threads, 16 GB RAM. Paid models are allowed but should be used sparingly.

---

## 0. The design on one page

**What it produces.** For each video, vtx writes a **time-indexed record** with three kinds of entries:

- what was **said** (speech, with speakers and word timings),
- what was **shown** (exact on-screen text, slides, code, UI states, shots),
- what **happened** (actions and events).

Every entry has a time range, a source, and a confidence. Each entry is marked as heard, seen, or inferred, and points back to the frames and audio that support it. From this record vtx renders **markdown views at several zoom levels**: an overview, chapters, a full timeline, and lenses for specific jobs (procedure, code, slides, UI flow, game log, production notes). An **agent interface** lets an agent drop down to the pixels whenever the text is not enough.

**The nine decisions that shape everything else:**

1. **The whole video is not sent to a multimodal model.** One-shot cloud video understanding is cheap now, but it is the wrong *architecture*. It can't read small code. It summarizes when it should record. Its timestamps are approximate, and every later question pays for the video again. Cloud models are used as **interpreters over evidence that has already been selected**, and sometimes over short clips where motion matters.
2. **Evidence and interpretation are two separate layers.** Local, deterministic, cheap tools produce dense evidence: ASR, OCR, change detection, audio tags. Models produce sparse interpretation that has to *cite* that evidence. Interpretation never overwrites evidence.
3. **Compute is spent on information, not duration.** A triage pass classifies each *segment* into a regime (screen text, UI, slides, camera, game, edit/music, static). Sampling is then driven by change. A 2-hour static screencast with 300 meaningful changes costs about the same as a 10-minute one with 300 changes.
4. **Exact text comes from OCR, meaning comes from the VLM.** A vision model is never allowed to be the source of code, commands, or numbers. Multi-frame consensus and syntax checks make OCR text reliable.
5. **One record, many views.** The canonical store is SQLite plus keyframe images. Markdown views are generated from it, so they can be regenerated, budgeted for tokens, and changed without reprocessing.
6. **Ingest writes a good first draft and queries refine it.** An agent's `look(t0, t1, question)` runs a focused VLM pass on demand and writes the answer back as an annotation. The record gets denser where people actually ask questions.
7. **Captions are graded evidence, not ground truth.** Human-made captions replace ASR text but are force-aligned and spot-checked. Auto-captions are kept but not trusted.
8. **The GPU runs stage by stage across many videos.** One model group stays resident at a time, and a queue of videos goes through it before the next group loads. This is how the pipeline fits 12 GB VRAM and roughly 8–11 GB of usable WSL RAM.
9. **Everything is content-addressed and versioned.** Each stage output is keyed by (input hash, stage version, parameters). Upgrading the OCR model re-runs OCR and the stages after it, and nothing else.

**Cost (computed in §8):** about **$0.02–0.11 per hour of video** with Gemini 3.1 Flash-Lite in batch mode for everything, depending on content type. Using Gemini 3.8 Flash for synthesis raises that to about **$0.05–0.16 per hour**. Local work is free. A local-only privacy mode costs $0 and gives somewhat lower interpretation quality.

---

## 1. What the output has to do

The three agent jobs are **answer questions**, **follow steps**, and **study how something was made**. They lead to these requirements:

| # | Requirement | Why | Consequence for the design |
|---|---|---|---|
| R1 | **Faithful, with provenance.** Separate heard, seen, and inferred. Text that exists exactly in the video is reproduced exactly. | An agent following steps runs the commands it reads. One wrong character breaks the step. | OCR is the source of on-screen text. Every derived claim carries evidence IDs. Quotes are validated against evidence. |
| R2 | **Time-addressable.** Everything has `t0–t1` in real video time. | Questions are often "when…", and answers need citations. Agents should be able to jump around. | PTS-based timeline. VLM timestamps are snapped to cited frames, never taken from free text. |
| R3 | **Navigable at several zoom levels with a known token cost.** | A 4-hour stream can't be one blob, and agents work under context budgets. | Overview of 1.5k tokens or less, chapters of 5k or less, a full timeline, lenses, search. |
| R4 | **Can handle unanticipated questions.** | No ingest pass can anticipate every question, such as "what color was the error banner?" | Keyframes are stored. `frames()`, `look()` and `clip()` tools exist. A coverage map says where the record is thin. |
| R5 | **Predictable cost.** | It runs on many videos. | Per-video budget allocator, batch APIs, a free local layer, graceful degradation. |
| R6 | **Evolvable.** | Everything you build on videos sits on this. | Stable schema with versioning, provenance on every record, re-run only what changed. |
| R7 | **Honest about gaps.** | An agent that can't tell "nothing happened" apart from "we didn't look" will make things up. | Coverage map and quality flags are first-class output. |

What it is **not** trying to be: a summarizer. Summaries are one view of the record. The record itself is closer to a **court reporter's transcript plus an evidence locker**.

---

## 2. Key decisions, with the alternatives I rejected

### D1. Why not just send the video to Gemini?

This is the obvious baseline, and in late 2026 it is cheap. Gemini 3 bills video at 70 tokens per frame at low resolution and 280 at high, plus 25 tokens per second of audio, sampled at 1 fps by default. At 2027 list prices, a whole hour at low resolution costs about **$0.12** on 3.1 Flash-Lite and **$0.57** on 3.8 Flash. At high resolution on 3.8 Flash it costs **$1.71**. Gemini also has an "agentic" video mode that looks at the transcript first and loads frames on demand.

I still don't make it the architecture, for these reasons:

1. **It can't read code and dense screen text reliably.** Google's own guidance says high resolution is needed for text-heavy video, and even at 280 tokens per frame a 1080p IDE with a 12-pixel font is beyond reliable reading. Coding tutorials and app recordings are core use cases here.
2. **It produces an answer, not a record.** Ask for a complete account of an hour and you get a compressed narrative with omissions. A record should not depend on what the model thought was important.
3. **Timestamps are approximate** and drift on long inputs. Sampling at 1 fps also misses short UI states.
4. **Every question pays for the video again**, and answers can't be verified against stored evidence.
5. **Privacy.** "My own recordings" should be able to stay local.
6. **Length limits.** A 1M-token context holds about 3 hours at low resolution, and you have longer streams.

Native video input is still the **best tool for some windows**: motion-heavy action (gameplay, physical demos, sports-like footage) and music or sound that local taggers describe poorly. So it is used **per unit, on short low-resolution clips**, where it pays off. It is not used for the whole video.

### D2. Evidence and interpretation are separate layers

- **Evidence layer** (local, deterministic, dense): ASR words, captions, diarization, audio events, music features, shots, keyframes, OCR lines, text diffs, regions, HUD values. It is reproducible and costs nothing per run.
- **Interpretation layer** (model, sparse): events, actions, visual descriptions, chapters, procedures, entities. Every item has `evidence: [ids]`, `confidence`, and `source.model`.
- **Annotation layer** (query time and human): answers from `look()`, corrections, and notes. Same schema, with `origin: query|human`.

This split is what makes the system **trustworthy** (claims can be checked), **evolvable** (a better VLM re-runs interpretation only), and **cheap** (the expensive layer is small).

### D3. Spend by information: regimes and change-driven sampling

Fixed-rate sampling is the wrong default because the types of video differ so much:

- A coding screencast has long static stretches and bursts of typing.
- Gameplay is in constant motion.
- A talk changes once per slide.
- A music edit cuts every 1–2 seconds.

A cheap triage scan computes per-frame features and labels **segments**, not whole videos, with a regime. Streams switch between "just chatting", gameplay, and screen sharing. Each regime has its own keyframe policy and its own prompt addendum.

### D4. OCR for exact text, VLM for meaning

VLMs paraphrase and quietly "fix" text: `rm -rf ./build` can become `rm -rf build`. So:

- **OCR** (PP-OCRv6) is the only source of on-screen strings.
- **Multi-frame consensus**: a line visible in 12 frames gets 12 votes per character.
- **Syntax-aware repair for code**: when consensus is split, choose the candidate that parses (tree-sitter).
- **The VLM gets the OCR text as input** and is told to quote only from it. Validation rejects quotes that don't match the evidence.

### D5. One record, many views

The store is SQLite per video, plus a library catalog. Markdown files are **renders** with token budgets. Agents usually read the markdown, and tools query the store. A new view, such as a "security review" lens, is a new renderer and needs no reprocessing.

### D6. Ingest is a first draft, queries refine it

Ingest aims for *good coverage at modest density*. When an agent needs more, `look()` extracts denser frames or a clip for the window, runs a focused VLM call, returns the answer with evidence, and **stores it**. Cost follows demand: most of a 4-hour stream will never be asked about.

### D7. Captions are graded evidence

| Caption grade | How it's detected | Use |
|---|---|---|
| `human` (author-made, same language as the audio) | Fetcher metadata if available. Otherwise heuristics: sentence casing, punctuation, no rolling duplicates, cue lengths. | Use as the transcript text. Force-align for word times. Spot-check against local ASR on 3 to 5 random 60-second windows. If WER > 30%, demote the captions (they may be for a different cut). |
| `auto` (platform ASR) | Rolling duplicate lines, `<c>` word tags, no punctuation | Keep as secondary evidence and run local ASR. |
| `translated` | Language differs from the spoken language | Parallel track, `lang=xx`. |
| `burned_in` | OCR band near the bottom that changes in sync with speech | Treated as caption evidence and excluded from "screen text" so it isn't reported twice. |

### D8. Stage-major GPU scheduling

Models load in 10–30 seconds and VRAM is 12 GB. Running every model on video A and then on video B thrashes. Instead, **residency groups** (§7) process a batch of videos (for example 10 videos or 3 hours of content) before switching. CPU stages for the next batch overlap with GPU stages for the current one. Remote calls are asynchronous.

### D9. Content-addressed, versioned stages

`video_id = xxh3_128(file bytes)`. Each stage output is keyed by `(video_id, stage, stage_version, params_hash, upstream_keys)`. Re-running is idempotent, and crashes resume at the last completed stage, which matters for 4-hour files. Records carry `schema_version`, and migrations are code.

---

## 3. Pipeline overview

```
                    ┌──────────────────────────── query time ──────────────────────────┐
 video file ─┐      │  MCP / CLI: overview · read · search · frames · look · code · clip │
 captions ───┤      └───────────────▲──────────────────────────────────▲────────────────┘
 sidecar  ───┘                      │ reads                            │ writes annotations
      │                             │                                  │
      ▼                     ┌───────┴────────┐                         │
 S0 Probe & hash ──────────►│  store.sqlite  │◄────────────────────────┘
      │                     │  + frames/     │◄──── S9 render views (markdown) + index
      ├─► S1 Audio ────────►│  (evidence +   │◄──── S8 validate, coverage map
      │   VAD · ASR/align · │   interp. +    │◄──── S7 synthesis: brief, chapters, overview, lenses
      │   diarize · sounds ·│   annotations) │◄──── S6 interpretation per unit (VLM, batch)
      │   music             │                │◄──── S5 units (segmentation)
      └─► S2 Visual scan ──►│                │◄──── S4 screen text: OCR · regions · text tracks ·
          features · shots ·│                │          code · slides · terminal · HUD
          regimes ──► S3 keyframes (full res) ──┘
```

Stages S1 and S2 to S4 run in parallel tracks. S5 onwards needs both.

---

## 4. Stage by stage

### S0. Probe and hash

- `ffprobe`: container, streams (video, all audio tracks, subtitle tracks), duration, **start_time offset**, VFR detection, rotation, resolution, codec.
- **Timeline rule:** all times are seconds from the first video PTS, normalized. VFR is normal for screen recorders and streams, so all times come from PTS and never from frame indices.
- Hash with xxh3 (fast, about 3 GB/s or more; disk-bound).
- Inputs: the file, optional caption files, and an optional `sidecar.json` from your fetcher (title, description, uploader chapters, language, upload date). **Uploader chapters are very valuable** and are used as strong boundary priors.

### S1. Audio track

Decode to 16 kHz mono (one copy) and, if music is present, 44.1 kHz stereo segments on demand.

1. **VAD**: Silero VAD gives speech regions.
2. **Audio scene segmentation**: an AudioSet tagger (BEATs or PANNs CNN14) at a 1-second hop gives speech, music, singing, silence and roughly 500 sound classes. Merge these into regions: `speech`, `music`, `speech+music`, `sfx`, `silence`.
3. **Transcript:**
   - If captions are `human`: caption text, then **Qwen3-ForcedAligner-0.6B** for word times (11 languages, 5 minutes or less per chunk; chunk on silences). Fall back to a CTC aligner (MMS) for other languages.
   - Otherwise: **Qwen3-ASR-1.7B** (30 languages plus 22 Chinese dialects, language ID, Apache-2.0; on the Open ASR Leaderboard it is within about 0.1 WER points of the best open model, Nemotron 3.5 Transcribe, which at 30B parameters doesn't fit in 12 GB) on VAD regions only, then the aligner. Alternatives behind the same interface: **Parakeet-TDT-0.6B-v3** (25 European languages, native word timestamps, very fast) and **Whisper-large-v3-turbo** for languages neither covers. The choice is settled by your eval set (§9), not by leaderboards.
   - **Hallucination guards**: ASR runs only inside VAD speech. Drop segments with repetition loops or the known "thanks for watching" phrases over non-speech. In `speech+music` regions, separate vocals first with Demucs (htdemucs) and mark the output as `lyrics?` with lowered confidence.
4. **Diarization**: pyannote **community-1** (open, CC-BY-4.0) gives `SPEAKER_k` turns, assigned to words by overlap. Naming happens later (S7): self-introductions, names used in direct address, and on-screen lower-thirds are linked by an LLM pass and stored with confidence. **No face-based identification.**
5. **Music**: for each music region, beats and BPM (beat_this or librosa), key, loudness curve, section boundaries (novelty curve), and CLAP zero-shot tags for genre, mood and instruments. For "how was it made" and no-speech clips, the music region's audio is optionally sent to Gemini at the S6 stage. It's cheap: 3 minutes is 4.5k tokens.
6. **Sound events**: merged runs of salient classes (applause, laughter, keyboard typing, mouse clicks, gunshots, alarms, notification sounds) with times. Typing sounds are a useful signal for coding regimes.

Outputs: `words`, `utterances` (sentence-level, speaker), `captions`, `sound_events`, `music_segments`, `audio_regions`.

### S2. Visual scan and regimes

**Decode once at low resolution.** `ffmpeg` (NVDEC if it works under your WSL; see §13) is piped to raw grayscale and color thumbnails at about 480p, at **4 fps for videos under 30 minutes and 2 fps for longer ones**. Processing is streaming, with no frame retained beyond a ring buffer. Per sampled frame:

| Feature | Cost | Used for |
|---|---|---|
| Grid diff map (16×9 cells, mean abs diff against the previous sample) | trivial | where change happens: panes, cursor area, facecam |
| Global motion energy, perceptual hash | trivial | shot boundaries, static detection, dedupe |
| Color stats (flat-region ratio, palette size) | trivial | screen-versus-camera signal |
| Text density (PP-OCRv6 *tiny* detector, every 2 s) | small GPU | slides, code and UI versus natural images |
| SigLIP2 embedding (every 2 s) | small GPU | zero-shot regime prompts ("a code editor", "a terminal", "a presentation slide", "a video game", "a person talking to the camera", …), drift for long shots, search |
| Face presence (lightweight detector, every 2 s) | small | talking head, facecam |
| TransNetV2 shot boundaries (camera and edit content) | small GPU | shots |

**Persistent-overlay masking.** Before change detection, detect rectangles that change constantly while the rest is static. These are facecams in a screencast corner, stream chat panes, and animated logos. Mask them out of change detection and track them as **separate sub-streams** (facecam is a camera stream, chat is an optional low-rate OCR stream). Without this, a corner webcam turns every screencast into "constant motion".

**Regimes**, assigned per segment with hysteresis (10 s minimum, merge short islands):

| Regime | Typical signals |
|---|---|
| `screen_text` (editor, terminal, docs) | high text density, monospace line grid, sparse localized changes |
| `screen_ui` (apps, web) | flat regions, medium text, localized changes, cursor |
| `slides` | large-area change, then long stability, big fonts |
| `camera` (people, real world, vlog) | natural-image stats, faces, continuous low-to-medium motion |
| `game` | high continuous motion, stable HUD regions with changing digits |
| `edit` (music videos, montages, trailers) | shot length under 3 s, music present |
| `static` / `blank` | nothing changes |

Rules first; a small classifier trained on eval labels replaces them later. The regime decides keyframe policy, OCR depth, unit length and prompt addendum.

### S3. Keyframes at full resolution

The policy is chosen per regime. The key idea for screens is **settled frames**: take the frame where a change burst has *finished* and the image has been stable for at least 0.7 s. Frames taken mid-transition give garbage OCR and confusing VLM input.

| Regime | Keyframes |
|---|---|
| screen_text / screen_ui | settled frame after each change burst, plus the pre-change frame for significant changes. During long typing bursts, one frame every about 5 s for edit-history granularity. Heartbeat at most every 30 s. Minimum gap 0.5 s. |
| slides | settled frame after each slide change. Incremental builds are grouped into one slide with build steps. |
| camera | per shot: first settled frame and middle frame, plus one every 10–20 s in long shots, or sooner when embedding drift is large |
| game | full-resolution frame every about 10 s and on HUD jumps. A 1 fps low-resolution **clip** for the VLM (S6). |
| edit | one per shot. Shot durations are kept as data. |
| static | heartbeat every 60 s |

Extraction is **one ffmpeg pass** with a `select` expression over the chosen timestamps, not hundreds of seeks. Frames are saved as WebP (quality about 85), screens at native resolution and camera frames downscaled to 720p. A near-duplicate check (pHash plus SSIM on downscaled images) drops exact repeats.

Typical counts per hour: talk 60–150, coding 400–1,200, app recording 300–900, camera 150–400, game 360 plus a clip, edit is about the number of shots.

### S4. Screen text: the core of coding and app videos

This subsystem is what makes coding tutorials and app recordings truly useful, and it is the hardest part.

**4a. OCR.** PP-OCRv6 *medium* det+rec on keyframes (50 languages; available as ONNX/transformers engines, which avoids the PaddlePaddle runtime). Small text is handled by detecting line height and **upscaling dense-text regions 2× before recognition** when the x-height is under about 10 px. Output: lines with polygon, text, per-character confidence where available, and per-line confidence.

**4b. Regions (panes).** Line boxes are clustered into stable rectangles across consecutive frames and each region is typed:

- `editor`: gutter of line numbers, monospace x-grid, syntax-colored
- `terminal`: prompt patterns (`$ `, `# `, `❯`, `PS …>`, `>>>`), dark background
- `browser_chrome`: URL bar at the top, giving URL and title
- `slide`, `hud`, `subtitle_band`, `chat`, `ui`
- `chrome`: text that never changes (window titles, watermarks). It is reported once and then suppressed.

Ambiguous regions get a one-time local VLM classification (Qwen3-VL-4B), cached by region signature.

**4c. Text tracks.** Each region keeps a **text state** over time. Consecutive settled frames are diffed line by line with fuzzy sequence alignment on normalized text plus vertical position, and these events are emitted:

- `text_added`, `text_removed`, `text_edited`
- `scrolled` (a block shift of many lines; not reported as an edit)
- `file_switched` (tab title or breadcrumb changed)
- `url_changed`
- `command_run` (new prompt line, command text, then output lines until the next prompt; errors tagged by patterns: `Traceback`, `error:`, `ERR!`, non-zero exit hints)

**Multi-frame consensus.** A *logical line* (the same line identity across frames) gets votes from every frame it appears in, weighted by OCR confidence and frame sharpness. This removes most single-frame OCR errors.

**4d. Code reconstruction.**

- **File identity** comes from the tab title, breadcrumb or window title.
- **Viewports are stitched** using gutter line numbers (absolute positions) when they are visible, and by overlap alignment otherwise.
- **Indentation** comes from geometry: `(x_first_char − x_text_origin) / char_width`, because OCR drops leading spaces and Python depends on them.
- **Output** per file: a version timeline (snapshot at each settled edit), the final state, diffs between versions, and **explicit unknown ranges** (`# [vtx: lines 41–63 never shown]`). Gaps are never filled by guessing.
- **Repair:** where consensus is split, candidate strings are combined and the combination with the fewest tree-sitter parse errors is chosen. An optional LLM repair touches **only flagged lines** and is limited to edit distance 2 or less per line against the OCR consensus. Its edits are recorded as `repaired`.

**4e. Slides.** Unique slides are found by pHash plus OCR-text similarity, with builds merged. Structure (title, bullets, footer) comes from layout and font size. Figures, charts and diagrams get **one high-resolution VLM description per unique slide** in S6. Transcript spans are linked to the slide on screen.

**4f. HUD (games, dashboards, timers).** Stable regions with changing digits are OCR'd on crops at 1 fps from the scan stream, giving time series such as score, health, ammo, timer and price. Jumps become events.

**4g. UI actions.** Cheap heuristics come first: text appearing in an input field is typing; a modal appearing near a stationary cursor is probably a click; a URL change is navigation. The cursor is found by template matching for the common OS cursors. Actions the heuristics can't name are labeled in S6, with before and after frames, the change map and the cursor position.

### S5. Units

A **unit** is the granularity of interpretation calls and the building block of chapters. Candidate boundaries are scored from several signals: regime changes, shots or shot clusters, slide changes, file switches, silences over 1.5 s, uploader chapters, and **topic shifts** in the transcript (drops in embedding similarity, TextTiling-style). A small dynamic program then picks boundaries that hit target lengths per regime:

| Regime | Target unit length |
|---|---|
| screen_text / screen_ui | 60–180 s |
| slides | 1–3 slides (cap 4 min) |
| camera | 60–180 s, aligned to shots |
| game | 20–45 s |
| edit | about 30–60 s, aligned to music sections |
| static | merged up to 10 min |

### S6. Interpretation: the VLM pass

**Three passes, so the units can run in parallel:**

1. **Brief (text only, one call):** the full transcript (or a condensed version for very long videos), OCR highlights (slide titles, file names, URLs, commands), sidecar metadata and the regime map go in. Out come the topic, a cast list with speaker-name hypotheses, a glossary of technical terms, and the likely video genre. This is the shared context for every unit, so units don't need each other's output and can run in a batch.
2. **Units (parallel, batch API):** one call per unit (below).
3. **Synthesis (S7):** text only, over unit outputs.

**The evidence packet for one unit:**

```
[BRIEF] (about 300 tokens, shared, cacheable)
[UNIT] u042  00:12:03–00:13:41  regime=screen_text
[TRANSCRIPT] speaker-labelled sentences with times
[SCREEN TEXT DELTAS] region-typed diffs (not full screens), commands, URLs, file switches
[AUDIO] sound events, music segment summary
[FRAMES] each image immediately preceded by a label line:  F0231 @ 00:12:09.5  (region of interest: editor)
[CLIP] (game, camera-action, edit regimes only): 360p, 1–2 fps, low media resolution
```

**Frame budget allocator.** A budget per unit comes from the regime and the remaining video budget. Frames are chosen by maximum marginal information: change magnitude, embedding novelty, and *not already captured as OCR text*. Resolution is chosen **per image**: `low` (280 tokens) for context frames, and `high` (1,120) only for frames whose content OCR can't carry (diagrams, charts, UI without text, a game scene).

**Output** is constrained JSON (validated against a schema):

```json
{
  "events": [{"t0": "F0231", "t1": "F0233", "kind": "action|ui|state|gameplay|physical|edit|other",
              "summary": "...", "actors": ["Alice"], "evidence": ["F0231","F0233","T:00:12:05"],
              "confidence": 0.8}],
  "visual_state": "what the screen/scene shows that the transcript doesn't say",
  "entities": [{"name": "FastAPI", "type": "tool", "evidence": ["F0231"]}],
  "uncertain": ["what is shown in the right pane is too small to read"]
}
```

**Prompt rules:**

- Don't restate the transcript; record what is **seen** or what **happens**.
- Quote on-screen text only from the SCREEN TEXT block.
- Cite frame IDs for times. Free-text timestamps are ignored.
- Say "uncertain" rather than guess.
- Thinking is off or minimal; thinking tokens are billed as output.

**Model routing** (configuration, settled by evals):

| Role | Default | Escalation / alternatives |
|---|---|---|
| Units | Gemini **3.1 Flash-Lite**, batch/flex ($0.125 input / $0.75 output per 1M) | 2.5 Flash-Lite (cheaper, $0.05/$0.20 batch) if evals allow. Re-run low-confidence units on 3.8 Flash. |
| Brief, synthesis | Gemini **3.8 Flash**, batch ($0.75/$3.75 from 1 Jan 2027) | 3.1 Flash-Lite for low-tier runs |
| Private mode | **Qwen3-VL-8B-Instruct** 4-bit local (about 6 GB of weights) | Qwen3-VL-4B for triage and region typing |

**Fusion passes (cheap and high value):**

- **ASR correction from the screen:** terms in the OCR glossary fix transcript misspellings ("use effect" → `useEffect`, "cube control" → `kubectl`). Only glossary substitutions are allowed, and the original is kept.
- **Speaker naming** from lower-thirds, self-introductions and direct address.
- **Slide ↔ speech linking** and **command ↔ narration linking** ("now run the tests" ↔ `pytest -q` at +4 s).

### S7. Synthesis and lenses

- **Chapters:** units are grouped into chapters (boundaries snap to unit boundaries, and uploader chapters win when present). Each chapter gets a title and a 2–4 sentence summary.
- **Overview:** what the video is, who is in it, its purpose and structure, key outcomes, content tags, and **thin spots** (from coverage).
- **Entities index:** people, tools and libraries, products, files, URLs, commands, places and game items, each with the times they're mentioned or shown.
- **Lenses** are produced only for the regimes present:

| Lens | For | Contents |
|---|---|---|
| `procedure.md` | tutorials | prerequisites, versions seen on screen, ordered steps, each with exact commands and code (from S4, validated), expected result as shown, and time links. Steps the narrator skipped but the screen shows are flagged. |
| `code/` | coding | reconstructed files (final state) plus `*.history.md` |
| `slides.md` | talks | one section per slide: text, figure description, what was said, Q&A |
| `ui_flow.md` | app recordings | screens visited, actions, states, errors, and the path taken |
| `game_log.md` | games | event log, HUD time series summary, match or level outcomes |
| `production.md` | "how it was made" | shot list with durations, cutting rhythm (median shot length, **cut-on-beat ratio** from shots versus beats), transitions, text and graphic overlays, camera moves, color and grade notes, music structure, sound design. For screencasts: recording setup (resolution, zoom levels, facecam, editing cuts). |
| `stream_map.md` | long streams | segments by regime and topic, highlights (audio energy, laughter and applause peaks), dead time |

### S8. Validation and coverage

- **Schema validation.** On failure, retry once with the error shown to the model. If it fails again, store a degraded record and set a coverage flag.
- **Grounding checks:** every quoted string in interpretation output and lenses must fuzzy-match (similarity of 0.9 or more) the OCR text or transcript in its time window. Otherwise it is marked `[unverified]`. Commands in `procedure.md` must match **exactly** after whitespace normalization.
- **Time checks:** cited frames must be inside the unit, events must be monotonic, and times are snapped to evidence.
- **Coverage map** in 10-second buckets: ASR (yes/no, mean confidence), caption grade, visual sampling density, OCR (yes/no, confidence), VLM level (`none` / `frames-low` / `frames-high` / `clip`), and annotations. Rendered as a compact `coverage.md` and summarized in the overview as "thin spots".
- **Quality flags:** `low_res_source` (code unreadable), `music_heavy_lyrics_uncertain`, `captions_mismatch`, `diarization_unreliable` (more than 6 speakers or heavy overlap), `vfr`, `partial_file`.

### S9. Render and index

- Markdown views (§5) are generated with token budgets enforced. A chapter over 5k tokens is split.
- Per-video SQLite FTS5 over utterances, OCR lines, events and entities, with `sqlite-vec` embeddings for semantic search.
- The library catalog (`catalog.sqlite`) holds every video, its tags and overview embedding, and allows cross-video search.

---

## 5. The output contract

### Directory layout

```
library/
  catalog.sqlite                    # all videos: metadata, tags, overview embeddings, cross-video FTS
  videos/<video_id>/                # video_id = xxh3-128 of the file
    manifest.json                   # source, duration, streams, regimes, stage versions, cost, flags
    store.sqlite                    # canonical records (all layers)
    frames/F000231.webp             # keyframes referenced by records
    views/
      overview.md                   # ≤ 1.5k tokens, starts with a 5-line reading guide for agents
      chapters/03-adding-the-users-route.md   # ≤ 5k tokens each, interleaved timeline
      transcript.md                 # full, speaker-labelled, timestamped
      screen/slides.md  screen/terminal.md  screen/urls.md
      code/app/routes.py  code/app/routes.py.history.md
      lenses/procedure.md | ui_flow.md | production.md | game_log.md | stream_map.md
      entities.md
      coverage.md
    export/records.jsonl.zst        # portable dump of the store
```

### Record schema (common fields)

```
id, kind, t0, t1, layer (evidence|interpretation|annotation),
source {stage, model, model_version, stage_version, params_hash},
confidence, evidence [ids], payload {kind-specific}, schema_version
```

Kinds: `word, utterance, caption, audio_region, sound_event, music_segment, shot, frame, region, ocr_line, text_delta, command, url, slide, code_snapshot, hud_series, unit, event, chapter, entity, annotation, coverage`.

### What an agent reads: a chapter excerpt

Every view starts with the same legend: `SAY` = speech, `SEE` = on screen, `TEXT` = exact on-screen text (OCR), `DO` = action or event, `HEAR` = non-speech audio, `NOTE` = inferred (with confidence). `{F…}` = frame IDs you can fetch.

```markdown
## Ch 3 · Adding the /users route  [00:12:03–00:19:40]
The presenter adds a GET /users/{id} handler to app/routes.py, runs the tests (3 pass),
then adds a 404 case after a failing request.

[00:12:03] SAY  Alice: "Now let's add the route handler for users."
[00:12:05] SEE  VS Code · app/routes.py · lines 1–38 visible · terminal pane below  {F0229}
[00:12:09] DO   types lines 14–22 in app/routes.py (snapshot routes.py@00:12:41)  {F0231}
               TEXT ```python
               @app.get("/users/{user_id}")
               async def get_user(user_id: int):
                   user = await db.fetch_user(user_id)
                   return user
               ```
[00:12:44] DO   runs `pytest -q` → "3 passed in 0.41s"  {F0233}
[00:13:10] HEAR keyboard typing (00:13:10–00:13:52)
[00:14:02] DO   browser → http://localhost:8000/users/99 → JSON `null`  {F0240}
[00:14:05] NOTE (inferred, 0.7) The handler returns null for missing users, which motivates the 404 fix.
```

### Overview (shape)

```markdown
# FastAPI in 40 minutes: building a users API  (00:41:12)
Reading guide: ... | Tools: look(), frames(), code() ...
Type: coding tutorial (screen_text 78%, camera 12%, slides 10%) · Speakers: Alice (narrator)
Outcome: a FastAPI app with CRUD routes for users, SQLite via SQLModel, 9 tests passing.
Chapters:
  01 [00:00:00] Intro and setup (Python 3.12, `uv init`)
  02 [00:04:31] Models with SQLModel
  03 [00:12:03] Adding the /users route
  ...
Lenses: procedure.md (14 steps) · code/ (5 files, 2 partially shown) · slides.md (6)
Thin spots: 00:31:10–00:33:00 screen too small to read (low_res_source); 00:38:20 VLM skipped (budget)
```

---

## 6. The agent interface

The plain files work with any agent. An **MCP server** (`vtx serve`) adds tools for agents that support MCP:

| Tool | Returns |
|---|---|
| `list(query?, filters?)` | videos in the library, with overview snippets |
| `overview(video)` | overview.md |
| `read(video, t0, t1, detail="normal"\|"full")` | rendered timeline for any window (not only chapters) |
| `search(query, video?)` | hybrid FTS and vector hits across speech, screen text, events and entities, with times |
| `transcript(video, t0, t1)` | words or utterances |
| `screen_text(video, t, region?)` | exact OCR at the nearest settled frame |
| `code(video, file, at?)` | reconstructed file at time `at` (default: final), with unknown ranges |
| `frames(video, t \| t0..t1, n, res)` | images, for multimodal agents |
| `look(video, t0, t1, question, effort="low"\|"high")` | **lazy deepening**: extracts dense frames or a clip, runs a VLM with existing evidence plus the question, returns an answer with evidence, stores it as an annotation. Has a per-call budget cap. |
| `clip(video, t0, t1)` | path to an mp4 snippet, for agents that can watch video |

`look()` is what makes the system safe to build on. Ingest can stay lean because nothing is permanently lost. A typical `look()` call costs about $0.001–0.01.

---

## 7. Running on your machine

### WSL configuration

- **Memory:** WSL2 takes half of the Windows RAM by default, which is about 8 GB here. Set `%UserProfile%\.wslconfig`:
  ```ini
  [wsl2]
  memory=11GB
  swap=16GB
  processors=14
  ```
  Design target: **peak RSS 8 GB or less**, so it still works if you leave the default.
- **Files:** keep videos and the library on the WSL ext4 filesystem (`~/vtx`), **not** `/mnt/c`, because 9P I/O is several times slower.
- **CUDA:** use the Windows NVIDIA driver only, with no Linux driver inside WSL. Check that NVDEC works (`ffmpeg -hwaccel cuda -i x.mp4 -f null -`). If it doesn't, CPU decode across 16 threads is fine for most content (see the throughput section below).

### GPU residency groups (12 GB)

| Group | Models (approx. VRAM) | Runs for |
|---|---|---|
| G1 audio | Silero VAD (CPU), Qwen3-ASR-1.7B (about 4–5 GB), ForcedAligner-0.6B (about 1.5 GB), pyannote community-1 (about 1–2 GB), BEATs/PANNs (under 1 GB). About 8 GB together. | S1 |
| G2 vision-small | TransNetV2, SigLIP2-base, PP-OCRv6 tiny and medium, face detector. About 3–4 GB. | S2–S4 |
| G3 local VLM (optional) | Qwen3-VL-8B 4-bit, about 6 GB plus KV cache, alone | private mode, region typing, triage |

Demucs (2–3 GB) loads on demand inside G1, only for music-plus-vocals regions.

**Scheduler.** A job table in SQLite (no Airflow or Temporal is needed on one machine). The GPU worker serves one group at a time over a batch, for example `min(10 videos, 3 h of content)`. CPU workers decode and scan the *next* batch. The network worker submits and polls batch API jobs. Each stage checkpoints, so a crash during a 4-hour stream resumes mid-pipeline.

**RAM discipline.** No whole-video arrays. Audio is processed in 10–20 minute chunks with overlap (16 kHz mono float32 is about 230 MB per hour). Frames are streamed to disk. OCR is batched at about 16 frames.

### Rough throughput (to be measured in the spikes)

For one hour of 1080p30 on this machine, *rough estimates*:

| Step | Time |
|---|---|
| Scan decode | 3–6 min (CPU) |
| ASR and alignment | 1–3 min |
| Diarization | 1–3 min |
| Keyframe extraction | 1–2 min |
| OCR | 2–8 min (coding-heavy content is the upper end) |
| Embeddings and shots | 1–2 min |

That is about **10–20 minutes of local time per hour of video**, or about 70–140 hours of video per day if run continuously. The remote batch API adds latency (minutes to hours) but no local load. When you need results quickly, use the standard tier at twice the price. A 4-hour 60 fps stream is the worst case for decoding; NVDEC matters there.

---

## 8. Cost model

Assumptions:

- Gemini API paid tier.
- Images at 280 tokens (low) or 1,120 (high); video clip frames at 70; audio at 25 tokens per second.
- 1,200-token prompt per unit; thinking off.
- **2027 prices** for 3.8 Flash (its introductory price ends 31 Dec 2026).

| Video type | Units | Input tokens | Output tokens | Units (3.1 Flash-Lite, batch) | Total with Flash-Lite synthesis | Total with 3.8 Flash synthesis |
|---|---|---|---|---|---|---|
| Talk with slides, 1 h | 25 | 76k | 11k | $0.018 | **$0.024** | **$0.050** |
| Coding tutorial, 1 h | 40 | 168k | 26k | $0.041 | **$0.049** | **$0.086** |
| App screen recording, 1 h | 40 | 162k | 24k | $0.038 | **$0.046** | **$0.082** |
| Gameplay, 1 h (30 s clips) | 120 | 560k | 42k | $0.102 | **$0.112** | **$0.161** |
| Talking head / vlog, 1 h | 30 | 76k | 12k | $0.019 | **$0.025** | **$0.051** |
| Music clip, 3 min, no speech | 4 | 18k | 2k | $0.004 | **$0.006** | **$0.014** |

**Comparison (whole hour sent natively, standard tier):** 3.1 Flash-Lite low resolution $0.12 · 3.8 Flash low resolution $0.57 · 3.8 Flash high resolution $1.71. Each of these is paid again per question, and they still can't read the code.

**Cost levers in order of impact:**

1. Batch or flex tier (−50%).
2. Fewer high-resolution images: OCR carries the text, so most frames go at `low`.
3. Unit length.
4. Model tier (2.5 Flash-Lite roughly halves unit cost again, if evals allow).
5. Implicit prompt caching on the shared brief.

**Budget allocator.** `budget_per_hour` is set in config (default $0.20). If the plan exceeds it, the allocator degrades in this order: fewer high-resolution frames, then fewer frames per unit, then longer units, then clip frames dropped to images. **Coverage never drops silently**; everything is recorded in the coverage map.

---

## 9. How you'll know it works: the evaluation harness

Build this in the first milestone. It is how every later choice gets made, including which ASR, which VLM, frame budgets and unit lengths.

**Golden set:** about 40 videos across 8 types (coding, app recording, talk, game, music or edit, long stream, your own recordings, camera/vlog). For each video, 15–30 questions with answer keys and timestamps, in these categories:

- factual recall
- visual detail
- "when did…"
- procedural ("which exact command…")
- counting and state ("how many tabs were open…")
- "how was this made"
- **unanswerable** questions (to test abstention)

**Metrics:**

| Metric | Measured by |
|---|---|
| QA accuracy | a fixed agent reading only vtx output, with and without `look()` |
| Citation precision | cited time within ±5 s of the key |
| WER | on the subset with human captions |
| OCR CER on code | 50 hand-transcribed code frames, including indentation |
| Code reconstruction | exact-line match against the source repo, where the tutorial has one |
| Procedure execution | **an agent follows `procedure.md` in a sandbox and the result must run.** This is the strongest end-to-end test for "follow its steps". |
| Cost per hour, local minutes per hour | measured on the golden set |

**Reference ceiling:** a frontier model watching the full video at high resolution, answering the same questions. vtx should be close to it on QA, better on exact text and procedures, and an order of magnitude cheaper for repeated questions.

**Regression gate:** any stage version change re-runs the golden set. Results are stored per stage version.

---

## 10. Failure modes and mitigations

| Failure | Mitigation |
|---|---|
| ASR hallucinates on music or silence | VAD gating, phrase filter, Demucs for vocals, `lyrics?` flag |
| Captions belong to a different edit | spot-check WER against local ASR, then demote |
| Small fonts or heavy compression make code unreadable | 2× upscale of text regions, multi-frame consensus, `low_res_source` flag, `look(effort=high)` |
| OCR drops indentation | geometry-based indentation |
| Facecam, chat or animated overlays break change detection | persistent-overlay masking (S2) |
| Mid-transition frames | settled-frame rule |
| VLM invents or rewrites text | quotes validated against OCR, `[unverified]` |
| VLM timestamps drift | times come only from cited frame IDs |
| Inconsistent names across units | the shared brief gives a cast and glossary; reconciliation in synthesis |
| VFR, non-zero start time, rotation, multiple audio tracks | PTS-normalized timeline, all audio tracks probed (pick by language and loudness, keep the others listed) |
| Very long streams (4–10 h) | chunked stages, checkpoints, stream_map lens, lower scan fps, static merging |
| Vertical video, split screens | region analysis is orientation-agnostic; split-screen = multiple regions |
| Secrets on screen (API keys in tutorials) | optional redaction pass on OCR text and frames (regex for key formats) before views are rendered |
| Corrupt or partial files | ffprobe and decode errors become `partial_file` with the covered range |
| Model or API changes and price changes | models behind interfaces, versions in provenance, golden-set regression, prices in config |

---

## 11. What I deliberately left out

- **Face recognition and identity.** Speakers are named only from what is said or written. This avoids privacy problems and confident misidentification.
- **Translation.** It can be a later view; records stay in the source language.
- **Real-time or streaming ingest.** It's batch work, which keeps the scheduler simple.
- **Fine-tuning** anything before the eval harness shows a specific gap.
- **Vector DB servers and workflow engines.** SQLite with FTS5 and sqlite-vec, plus a SQLite job table, handle one machine and millions of records.
- **Storing copies of the video.** vtx keeps keyframes and the original path and hash. `clip()` cuts from the original, so the fetcher's storage policy applies.

---

## 12. Build order (each milestone is usable on its own)

1. **M1: evidence only, no LLM.** Probe, captions, ASR, diarization, scan, keyframes, OCR, `transcript.md`, a timeline view with TEXT and SAY lines, and frames. Plus the **golden set and harness v1**. Already useful to agents.
2. **M2: interpretation.** Units, brief, unit VLM calls (batch), chapters, overview, validation, coverage. Choose models with the harness.
3. **M3: agent interface.** MCP server with `read`, `search`, `frames` and `look` (annotations written back).
4. **M4: screen-text depth.** Regions, text tracks, terminal and commands, code reconstruction, slides, `procedure.md`, and the sandbox-execution test.
5. **M5: other regimes.** Game (clips, HUD), edit and music (`production.md`), long streams (`stream_map.md`), overlay masking.
6. **M6: library scale.** Catalog search, budget dashboards, stage-major batching tuned, local-only private mode.

---

## 13. Spikes to run in week one (assumptions to check)

1. **WSL:** NVDEC through ffmpeg; real memory ceiling; PyTorch and the PP-OCRv6 ONNX/transformers engine together in one environment.
2. **OCR on code:** 50 frames from your actual tutorials. CER at native resolution versus 2× upscale, and indentation recovery.
3. **ASR:** Qwen3-ASR-1.7B versus Parakeet-v3 versus Whisper-turbo on your own recordings and jargon-heavy tutorials. Check aligner behavior on chunks under 5 minutes.
4. **Unit interpretation:** 3.1 Flash-Lite versus 2.5 Flash-Lite versus 3.5 Flash-Lite versus local Qwen3-VL-8B on 50 units, scored by the QA harness.
5. **Clips in batch:** whether inline 30-second 360p clips work in the batch API, and how accurately the model refers to frame labels compared with clips.
6. **Throughput:** the time breakdown for one 1-hour video of each type. Replace the estimates in §7 with measurements.

---

## Sources

- Gemini API pricing (Flash, Flash-Lite, batch and flex tiers, 2027 price change): https://aistudio.google.com/docs/pricing
- Gemini media resolution token counts: https://ai.google.dev/gemini-api/docs/media-resolution
- Gemini video understanding (1 fps default, agentic mode, length limits): https://ai.google.dev/gemini-api/docs/video-understanding
- Qwen3-ASR technical report (languages, ForcedAligner): https://arxiv.org/abs/2601.21337
- Open ASR Leaderboard: https://huggingface.co/spaces/hf-audio/open_asr_leaderboard
- pyannote community-1: https://huggingface.co/pyannote/speaker-diarization-community-1
- PP-OCRv6 paper: https://arxiv.org/abs/2606.13108 · PaddleOCR: https://github.com/PaddlePaddle/PaddleOCR
- Qwen3-VL 4B/8B VRAM guidance: https://codersera.com/blog/qwen3-vl-4b-vs-qwen3-vl-8b-benchmarks-vram-guide/