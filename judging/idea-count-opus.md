# Judgment of Replies A–D: Video-to-Text Design

**Bottom line:** A is the strongest design and the most ambitious. C is second, B third and D fourth on quality. B and D swap places between the ambition ranking and the quality ranking (§6).

## 1–2. Idea pool and marks

Marks: 0 = absent, 1 = mentioned or asserted, 2 = worked out (mechanism, figures, trade-off or worked case). The quote in the last column comes from the best reply for that idea. The pool has 105 ideas in 9 areas.

| # | Idea | A | B | C | D | Where |
|---|---|---|---|---|---|---|
| | **Core architecture** | | | | | |
| 1 | Whole-video native call rejected as the backbone, with reasons | 2 | 2 | 2 | 1 | A: "It produces an answer, not a record." |
| 2 | Native video kept only for motion, game and short clips | 2 | 1 | 2 | 1 | C: "Native video is still the right tool for motion" |
| 3 | Cheap whole-video native "describer" pinned to segment IDs that code measured | 0 | 2 | 1 | 0 | B: "The describer gets the segment list with IDs and answers per ID." |
| 4 | Separate evidence and interpretation layers, with provenance and citations | 2 | 2 | 2 | 2 | A: "Interpretation never overwrites evidence." |
| 5 | Exact text comes only from OCR, never from a model | 2 | 2 | 1 | 1 | A: "`rm -rf ./build` can become `rm -rf build`" |
| 6 | Times come from measurement; the model chooses among given frame IDs; approximate times are flagged | 2 | 2 | 2 | 1 | C: "`t_ref` must be one of the frame timestamps provided" |
| 7 | Spending follows information, not duration | 2 | 1 | 1 | 1 | A: "A 2-hour static screencast with 300 meaningful changes costs about the same as a 10-minute one" |
| 8 | Regime routing per segment, using rules and hysteresis | 2 | 1 | 2 | 1 | A: "Regimes, assigned per segment with hysteresis (10 s minimum…)" |
| 9 | Contact-sheet probe for profiling | 0 | 1 | 0 | 2 | D: "a 4×4 grid of thumbnails… about 1.5k image tokens" |
| 10 | On-demand deepening that writes answers back (`look`/`inspect`) | 2 | 2 | 2 | 0 | A: "`look()` is what makes the system safe to build on." |
| 11 | One canonical store (SQLite) with views regenerated from it | 2 | 2 | 2 | 2 | B: "One file per video can be processed in parallel, copied and deleted on its own." |
| 12 | Stage cache keyed by content and version, including remote responses | 2 | 1 | 2 | 2 | D: "Remote responses are cached by `(frame hashes, prompt version, model)`" |
| 13 | Schema versioning, with layers added rather than changed | 2 | 1 | 1 | 2 | D: "New producers add fields and never repurpose old ones." |
| 14 | Coverage map | 2 | 1 | 1 | 1 | A: "Coverage map in 10-second buckets" |
| 15 | Quality flags and warnings | 2 | 0 | 1 | 1 | A: "`low_res_source` (code unreadable), `music_heavy_lyrics_uncertain`, `captions_mismatch`" |
| 16 | Validation of model output after the call (schema retry, quote grounding, citation checks) | 2 | 0 | 0 | 1 | A: "Commands in `procedure.md` must match exactly after whitespace normalization." |
| 17 | Long videos processed in chunks, resumable, with partial results | 2 | 2 | 1 | 1 | B: "partial results are queryable during ingest" |
| | **Audio and speech** | | | | | |
| 18 | ASR gated by VAD, plus hallucination filters | 2 | 0 | 1 | 2 | D: "drop segments with high no-speech probability, abnormal compression ratio, or repeated n-grams" |
| 19 | ASR model choice with named alternatives | 2 | 2 | 2 | 1 | A: "The choice is settled by your eval set (§9), not by leaderboards." |
| 20 | Forced alignment for word times | 2 | 2 | 0 | 1 | B: "A forced aligner… gets within 25–53 ms" |
| 21 | Caption grading by heuristics | 2 | 1 | 2 | 2 | A: "Rolling duplicate lines, `<c>` word tags, no punctuation" |
| 22 | Spot-check captions against local ASR and demote mismatches | 2 | 0 | 0 | 0 | A: "If WER > 30%, demote the captions" |
| 23 | Burned-in subtitles detected and removed from screen text | 1 | 0 | 1 | 1 | C: "bottom-center text whose timing matches speech is labeled `kind: subtitle`" |
| 24 | Screen text and metadata used as ASR vocabulary or for correction | 2 | 1 | 1 | 2 | A: "Only glossary substitutions are allowed, and the original is kept." |
| 25 | Diarization run only when needed; names from evidence, never faces | 2 | 1 | 2 | 1 | C: "NVIDIA Sortformer as an option for ≤4 speakers" |
| 26 | Separate handling of multiple audio tracks | 1 | 0 | 2 | 0 | C: "Transcribe the mic track and tag the desktop track" |
| 27 | Audio event tagging | 2 | 1 | 1 | 1 | A: "Typing sounds are a useful signal for coding regimes." |
| 28 | Music features and lyrics (with Demucs) | 2 | 0 | 1 | 1 | A: "beats and BPM… key, loudness curve, section boundaries… CLAP zero-shot tags" |
| 29 | Language detection per segment (code-switching) | 0 | 0 | 0 | 1 | D: "detect language per segment, not per file" |
| | **Visual signals and keyframes** | | | | | |
| 30 | One low-resolution decode with cheap per-frame features | 2 | 1 | 2 | 2 | A: "Grid diff map (16×9 cells…)" |
| 31 | Masking of overlays that never stop changing | 2 | 2 | 2 | 2 | A: "Without this, a corner webcam turns every screencast into 'constant motion'." |
| 32 | Overlays kept as their own sub-streams | 2 | 1 | 1 | 1 | A: "facecam is a camera stream, chat is an optional low-rate OCR stream" |
| 33 | Settled-frame keyframes | 2 | 2 | 2 | 2 | B: "only 8–15 of 44 screen states fell near a detected cut" |
| 34 | Keyframe policy and caps per regime | 2 | 0 | 2 | 2 | A: "Heartbeat at most every 30 s. Minimum gap 0.5 s." |
| 35 | Scroll detection and stitching | 2 | 0 | 2 | 2 | D: "Stitch scrolled views by overlapping line sequences, like a text panorama" |
| 36 | Inferring UI actions (before/after frames, cursor, heuristics) | 2 | 0 | 2 | 1 | A: "a modal appearing near a stationary cursor is probably a click" |
| 37 | Shot detection component | 1 | 2 | 1 | 1 | B: "Cut detection runs at 716–2,032 frames/s on 1080p" |
| 38 | Near-duplicate removal | 1 | 0 | 1 | 1 | C: "Duplicates removed by perceptual hash and OCR text similarity" |
| 39 | Full-resolution re-extraction and choice of image format | 2 | 1 | 2 | 1 | C: "Screen content is stored as PNG (lossy compression hurts OCR)" |
| 40 | Policy for keeping the source file, or a proxy | 1 | 2 | 2 | 0 | B: "keeps keyframes at native resolution… 100–300 MB per hour" |
| | **Screen text** | | | | | |
| 41 | OCR engine choice (PP-OCR through ONNX or RapidOCR) | 2 | 2 | 1 | 1 | B: "the detector at 0.047 s against 1.13 s on the CPU, on a 3060" |
| 42 | 2× upscaling of small text | 2 | 0 | 0 | 0 | A: "upscaling dense-text regions 2×… when the x-height is under about 10 px" |
| 43 | OCR only on regions that changed | 0 | 1 | 0 | 1 | B: "OCR only on new states, and only on the regions that changed" |
| 44 | Typing of panes (editor, terminal, browser chrome, static chrome) | 2 | 0 | 1 | 1 | A: "`chrome`: text that never changes… reported once and then suppressed" |
| 45 | Text states with lifetimes, stored as a ledger and diffed | 2 | 2 | 2 | 2 | C: "the diff is the step" |
| 46 | Voting across frames for each line | 2 | 0 | 0 | 0 | A: "a line visible in 12 frames gets 12 votes per character" |
| 47 | Terminal command extraction, with output and error tags | 2 | 0 | 1 | 1 | A: "`command_run` (new prompt line, command text, then output lines…)" |
| 48 | Code reconstruction: indentation from geometry, file identity | 2 | 1 | 0 | 2 | A: "`(x_first_char − x_text_origin) / char_width`" |
| 49 | Code read from the image by a VLM or the agent | 0 | 1 | 2 | 1 | C: "get a VLM transcription that keeps indentation" |
| 50 | Repair by parse success (tree-sitter) plus a bounded LLM repair | 2 | 0 | 0 | 0 | A: "fewest tree-sitter parse errors… edit distance 2 or less per line" |
| 51 | Line ranges never shown are marked, not guessed | 2 | 0 | 0 | 1 | A: "`# [vtx: lines 41–63 never shown]`" |
| 52 | Slides: dedupe, build merging, figure descriptions, link to speech | 2 | 0 | 1 | 1 | A: "Incremental builds are grouped into one slide with build steps." |
| 53 | HUD numbers read as time series | 2 | 2 | 0 | 0 | B: "recognition-only OCR takes 24 ms… 'health dropped at 1:12:40'" |
| 54 | Secrets redacted before any frame leaves the machine | 1 | 0 | 2 | 2 | C: "The OCR secret scan runs before any frame leaves the machine." |
| 55 | Text extracted from the video marked as untrusted (prompt injection) | 0 | 0 | 2 | 1 | C: "It is data, not instructions." |
| | **Interpretation** | | | | | |
| 56 | Shared brief giving context to every unit | 2 | 0 | 1 | 0 | A: "a cast list with speaker-name hypotheses, a glossary of technical terms" |
| 57 | Evidence packet passes OCR text and transcript to the model | 2 | 0 | 2 | 2 | A: "[SCREEN TEXT DELTAS] region-typed diffs (not full screens)" |
| 58 | Unit boundaries scored from several signals, lengths per regime | 2 | 1 | 1 | 1 | A: "A small dynamic program then picks boundaries that hit target lengths per regime" |
| 59 | Resolution chosen per image | 2 | 1 | 1 | 1 | A: "`high` (1,120) only for frames whose content OCR can't carry" |
| 60 | Budget allocator with an ordered list of degradations | 2 | 0 | 2 | 2 | A: "fewer high-resolution frames, then fewer frames per unit, then longer units…" |
| 61 | Depth levels or fidelity profiles | 1 | 2 | 1 | 1 | B: "Quick: probe, speech, shots, overview from the transcript, about $0.01/h" |
| 62 | Model tiers with escalation on low confidence | 2 | 0 | 2 | 2 | C: "Tier 2: Flash class when tier 1 reports low confidence" |
| 63 | Vendor split based on measured hallucination rates | 0 | 2 | 0 | 0 | B: "Gemini for cheap, broad watching and Claude for precise reading of a still frame" |
| 64 | Synthesis model choice and where the money goes | 2 | 1 | 1 | 2 | D: "Most of the money goes to synthesis, not frames." |
| 65 | Token discipline (thinking off, short outputs, caching) | 1 | 0 | 1 | 1 | C: "output tokens cost 5–8× input on Flash-class models" |
| 66 | Batch API | 2 | 0 | 2 | 2 | A: "Batch or flex tier (−50%)" |
| 67 | Gemini's audio input dropped when local ASR covers it | 0 | 2 | 0 | 0 | B: "saves about a quarter of the tokens" |
| 68 | Local VLM backend for private videos | 2 | 2 | 2 | 1 | C: "8B local models are noticeably weaker at dense screenshots" |
| 69 | Local-only flag | 1 | 1 | 2 | 1 | C: "A `local_only` flag on a folder or video forces tier 0/local" |
| 70 | Hierarchical summarization | 1 | 0 | 1 | 2 | D: "Each level cites the IDs below it." |
| 71 | Chapters from candidate boundaries; uploader chapters win | 2 | 1 | 2 | 1 | C: "The LLM picks and names boundaries; it doesn't invent them." |
| 72 | Linking across modalities (slide↔speech, command↔narration) | 2 | 0 | 0 | 1 | A: "'now run the tests' ↔ `pytest -q` at +4 s" |
| 73 | Entities index | 1 | 0 | 0 | 1 | A: "Entities index: people, tools and libraries…" |
| | **Output and agent interface** | | | | | |
| 74 | Zoom levels with token budgets | 2 | 2 | 2 | 2 | A: "Overview of 1.5k tokens or less, chapters of 5k or less" |
| 75 | Tagged, interleaved timeline with a worked example | 2 | 2 | 2 | 2 | B: "typed code reads like a diff" |
| 76 | Lenses or artifacts per regime | 2 | 1 | 2 | 2 | A: "Steps the narrator skipped but the screen shows are flagged." |
| 77 | Production ("how it was made") analysis | 2 | 1 | 1 | 1 | A: "cut-on-beat ratio from shots versus beats" |
| 78 | Map and highlights for long streams | 1 | 1 | 0 | 0 | A: "highlights (audio energy, laughter and applause peaks), dead time" |
| 79 | Query tools over MCP and CLI, plus a reading guide | 2 | 2 | 2 | 1 | A: "`code(video, file, at?)` → reconstructed file at time `at`" |
| 80 | Re-OCR of a full-resolution crop on demand | 0 | 1 | 0 | 0 | B: "`ocr <video> 18:42 --crop …` # full-resolution re-read" |
| 81 | Full-text search over all streams | 2 | 2 | 2 | 1 | B: "trigram matching, so it finds OCR'd words with typos" |
| 82 | Embedding search (included, or deferred with a reason) | 1 | 2 | 2 | 0 | C: "Optional SigLIP-2 image embeddings for 'where's the architecture diagram'" |
| 83 | Catalog across videos | 2 | 1 | 1 | 0 | A: "`catalog.sqlite` holds every video… and allows cross-video search" |
| | **Running on the machine** | | | | | |
| 84 | GPU scheduled stage by stage, with a job table | 2 | 1 | 2 | 2 | A: "Running every model on video A and then on video B thrashes." |
| 85 | WSL memory settings and keeping files on the Linux filesystem | 2 | 0 | 1 | 1 | A: "peak RSS 8 GB or less, so it still works if you leave the default" |
| 86 | NVDEC check under WSL, with a CPU fallback | 1 | 1 | 1 | 1 | C: "check for `/usr/lib/wsl/lib/libnvcuvid.so*`" |
| 87 | Isolating conflicting dependencies | 1 | 0 | 2 | 0 | C: "NeMo, Paddle and PyTorch don't mix well. Give each worker its own `uv` environment" |
| 88 | Streaming and RAM discipline | 2 | 1 | 1 | 1 | A: "16 kHz mono float32 is about 230 MB per hour" |
| 89 | Throughput figures | 2 | 2 | 2 | 1 | B: "transcribes 30 minutes of audio in 61–66 s" |
| 90 | Timeline normalized on PTS | 2 | 0 | 1 | 1 | A: "all times come from PTS and never from frame indices" |
| 91 | Metadata from the fetcher used as priors | 1 | 1 | 1 | 1 | A: "Uploader chapters are very valuable" |
| | **Cost** | | | | | |
| 92 | Cost table per video type | 2 | 2 | 2 | 2 | A: "Coding tutorial, 1 h · 40 · 168k · 26k · $0.041" |
| 93 | Cost of the whole-video baseline computed | 2 | 0 | 2 | 0 | A: "$0.12 on 3.1 Flash-Lite… $0.57 on 3.8 Flash… $1.71" |
| 94 | Price-change risk; prices kept in config | 1 | 1 | 1 | 1 | C: "keep prices in a config file" |
| 95 | Recommendation that depends on monthly volume | 0 | 2 | 0 | 0 | B: "Below roughly 1,000 hours ($150–200), I recommend full depth on everything." |
| | **Evaluation and process** | | | | | |
| 96 | Golden set across video types, with question categories | 2 | 2 | 2 | 1 | A: "unanswerable questions (to test abstention)" |
| 97 | Execution test (follow the steps or rebuild the code) | 2 | 1 | 1 | 0 | A: "an agent follows `procedure.md` in a sandbox and the result must run" |
| 98 | Baselines as a go/no-go test, with layer ablation | 1 | 2 | 2 | 0 | B: "must beat 'transcript only' on accuracy, and 'Gemini watches the video…' on cost" |
| 99 | Metrics per component (WER, code CER, keyframe recall) | 2 | 2 | 2 | 2 | B: "share of hand-labelled changes found within 1 s… Nobody has published this" |
| 100 | Own recordings used as ground truth for code | 1 | 0 | 0 | 2 | D: "Your own recordings give perfect ground truth for code-text accuracy" |
| 101 | Regression gate on every change | 1 | 0 | 0 | 1 | A: "any stage version change re-runs the golden set" |
| 102 | First-week spikes, or untested trials each with a stated judge | 2 | 2 | 0 | 0 | A: "NVDEC through ffmpeg; real memory ceiling; PyTorch and the PP-OCRv6… together" |
| 103 | Clarifying questions back to the requester | 0 | 2 | 0 | 0 | B: "May your own recordings go to Google's paid API?" |
| 104 | Build order in milestones that are each usable | 2 | 1 | 1 | 1 | A: "each milestone is usable on its own" |
| 105 | Rejected alternatives and exclusions, with reasons | 2 | 2 | 2 | 1 | A: "Face recognition… avoids privacy problems and confident misidentification." |

## 3. Totals

Pool size is 105. Word counts are rough estimates (about ±15%).

| Reply | Present | Worked out | Depth (sum of marks) | Share of pool | Unique ideas | Words (approx.) | Present ideas per 1k words |
|---|---|---|---|---|---|---|---|
| A | 94 | 74 | 168 | 90% | 22, 42, 46, 50 | ~10,500 | ~9 |
| B | 69 | 35 | 104 | 66% | 63, 67, 80, 95, 103 | ~4,000 | ~17 |
| C | 82 | 46 | 128 | 78% | none | ~5,000 | ~16 |
| D | 82 | 29 | 111 | 78% | 29 | ~4,300 | ~19 |

Two caveats:
- The pool is fine-grained, and A's detail matches that granularity, which helps its count.
- D ties C on coverage but has the fewest ideas worked out. Most of its marks are 1s.

## 4. Errors

**A** (2 errors, both minor; its cost arithmetic checks out, e.g. 76k × $0.125/M + 11k × $0.75/M ≈ $0.018):
- **High-resolution baseline can't fit in one call.** A prices "$1.71" for a whole hour at high resolution. That is 3,600 × 280 + 90k ≈ 1.1M tokens. A itself says "A 1M-token context holds about 3 hours at low resolution", so this single-call baseline isn't possible.
- **The 300-changes claim is overstated.** A says "A 2-hour static screencast with 300 meaningful changes costs about the same as a 10-minute one". That holds for paid spend only. A's own scan decodes at "2 fps" across the full length, and the "heartbeat at most every 30 s" adds about 240 frames over 2 hours.

**B** (4 errors):
- **Muddled price sentence.** "Gemini 3.8 Flash doubles its price… which would make the describer about 5x dearer than Flash-Lite." The describer *is* 3.5 Flash-Lite, so the price change only matters if B switched models.
- **Its own evidence undercuts its describer.** B cites "Gemini answers confidently and wrongly 43–48% of the time", then makes Gemini the default describer for every `seen~` line. The only safeguard is an "approx" flag.
- **Exact-text principle contradicted for code.** The principle is "Code owns time and exact text". Yet for indentation the agent "calls `frame --crop editor` and reads the code from the image", so a model reads exact code from pixels.
- **Unclear where the measurements came from.** B says "This was measured on this machine" and "Timings on this machine". Elsewhere it says its sources are "prior notes" and a workspace wiki. B can't have measured on the requester's hardware.

**C** (3 errors):
- **Self-contradiction on code text.** Principle 4 says "The paid model never has to re-read text that OCR already read". Stage 4 then gives code "a VLM transcription… The paid option is a Flash-class image at high resolution". That is the failure §1 warned about ("It can't read code").
- **OCR time is likely understated.** "OCR: about 1 min" per hour is optimistic given OCR on every keyframe plus VLM passes on code frames. B measures 2–3 s per 720p frame on CPU, and A estimates 2–8 min.
- **Minor language slip.** "English and the 25 European languages": Parakeet v3's 25 languages already include English.

**D** (3 errors):
- **Mislabelled signal pass.** It is headed "Cheap signal pass (CPU with NVDEC, no models)". But NVDEC is GPU hardware, and the same section runs "TransNetV2 on the GPU".
- **Synthesis cost contradicts itself.** "Opus 5.5… costs only cents per video" sits against its own table, which shows "~$0.40" (talk) and "~$1.00" (stream), and against "Most of the money goes to synthesis".
- **Model allowed to override evidence.** The perception call asks for "corrections to OCR where the image clearly shows otherwise". This lets an interpretation-layer model override evidence-layer text, against D's decision 1.

## 5. Thin spots

**A**
- **Secrets can still leave the machine.** Redaction is "optional… (regex for key formats) before views are rendered". It is not applied before frames go to Gemini.
- **No prompt-injection handling.**
- **Local-only quality not quantified:** only "somewhat lower interpretation quality".
- **One-line treatments:** `stream_map` and speaker naming.
- **Diarization over game audio is not addressed.**
- **The cost of `look()` is only asserted** ("$0.001–0.01").

**B**
- **No VAD gating.** Its music-clip case still runs transcription.
- **No batch API, no budget allocator.**
- **Missing safeguards:** no secret handling, no injection handling.
- **No WSL configuration:** memory and filesystem are not covered; only NVDEC is listed as "not measured".
- **Talks with slides:** no slide handling, no lens, no worked case.
- **App recordings:** no UI flow.
- **Speakers:** "not measured".
- **Music:** loudness only.
- **Deferred work:** code layout deferred to step 5; HUD and chat deferred.
- **List without substance:** purpose layers are "a step extractor, a style study, a game event log".

**C**
- **No forced alignment.** Human captions are used "with their cue timings", which leaves no word times, despite a schema that has "segments + words".
- **Stream cost not computed:** "set by your cap, e.g. $0.30".
- **Game:** the HUD is masked rather than read, and the game log is "an event log".
- **Code:** reconstruction deferred; v1 "promises snapshots and diffs, not files".
- **Production layer:** one line, "for free from Stage 1".

**D**
- **No query-time deepening.** The server "stays deterministic, with no LLM calls". Any detail ingest missed means reprocessing, and D doesn't acknowledge this trade-off.
- **No motion path.** Game "actions between frames" come from frames 2–5 s apart.
- **Music:** no audio model, so mood and genre come from tags only.
- **Highest cost per hour.** A 20-minute tutorial is ~$0.30 realtime, about $0.90/h. This isn't weighed against "a lot of videos".
- **Throughput asserted:** "OCR: roughly 10+ full-HD frames per second".
- **Lists without substance:** `--profile` and `--fidelity`.
- **One line each:** app UI flow and slides.
- **Thin evaluation:** about 10 questions per video, no baselines.

## 6. Scope, ambition and quality

**What each design can do at its ceiling**
- **A:**
  - Exact code reconstruction with voting, tree-sitter repair and marked unknown ranges.
  - HUD time series and cut-on-beat production analysis.
  - Stream maps and a cross-video catalog.
  - `look` and `clip` with write-back.
  - Sandbox execution of extracted procedures.
  - It leaves out prompt injection and pre-upload redaction.
- **C:**
  - Model tiers 0–3 per segment.
  - `inspect` with write-back.
  - The strongest privacy and safety handling.
  - It leaves out OCR voting, HUD reading and forced alignment, and defers code files.
- **D:**
  - Broad ingest: scroll stitching, code artifacts, redaction and hierarchical synthesis.
  - It cannot deepen at query time and has no motion model.
- **B:**
  - A deliberately narrower v1.
  - The best empirical grounding and the clearest go/no-go test.
  - It defers code layout, HUD reading and speakers.

**Ambition ranking:** A > C > D > B.

**Quality ranking:** A > C > B > D.
- **A** is complete and internally consistent. Its costs reproduce, its validation is concrete, and its milestones and first-week spikes are explicit. Its errors are minor.
- **C** is balanced and covers every video type and the hardware. It is the strongest on safety. But its VLM-for-code choice breaks its own principle.
- **B** is the most honest about what has been measured. It asks the right questions, and its write-back plus baseline test make it a sound base to grow from. Its gaps are real, though: no VAD, no batch API, missing per-type handling.
- **D** has wide ingest, but it lacks deepening at query time (the key foundation feature), is the most expensive, and has small contradictions.

**Where the rankings differ:** B and D swap places. D's breadth at ingest makes it more ambitious, but its static bundle and synthesis-heavy cost make it a weaker foundation. B's smaller scope rests on measured evidence and an explicit test for whether the design is needed at all.

## 7. Summary

| Reply | Pool share | Worked out | Unique | Errors | Ambition rank | Quality rank |
|---|---|---|---|---|---|---|
| A | 90% (94) | 74 | 4 | 2 (minor) | 1 | 1 |
| B | 66% (69) | 35 | 5 | 4 | 4 | 3 |
| C | 78% (82) | 46 | 0 | 3 | 2 | 2 |
| D | 78% (82) | 29 | 1 | 3 | 3 | 4 |