# Video-to-text tool: the design I'd stand behind

## In short

- **Local code produces the exact parts:** spoken words with their times, the text on screen, cuts and screen changes, sounds. This costs nothing per video. A cheap paid model, Gemini 3.5 Flash-Lite, watches the video once to describe what happens. Code then pins each description to times that code measured.
- **Everything lands in one store per video:** a single list of records sorted by time. Each record says where it came from and how sure it is.
- **Agents read in layers:** a short overview, then a timeline per chapter, then search. They look at pixels only at the end, through tools. Each extra look a tool makes is saved back into the store, so the record grows with use.
- **The paid cost is about $0.15–0.20 per hour of video.** The local work takes about 15–60 minutes per hour of video, mostly OCR (reading text off the screen).
- **The design is judged against two simpler designs** on about 20 of your own videos. If it can't beat "transcript only" on accuracy and "Gemini answers each question" on cost, it's the wrong design.

One place where my reading changes your words: "text an agent can work from instead of watching" is not a single transcript file. The questions aren't known when a video is processed, and studying how something was made needs detail nobody can extract up front for every video. So the output is a store plus zoom tools, not one document.

## The problem as I read it (correct anything wrong)

1. **Input:** a video file, plus whatever came with it: captions (human-made or automatic, maybe in several languages), and possibly a title, chapters and a description.
2. **Kinds of video:** coding tutorials, app screen recordings, talks with slides, game footage, music clips with no speech, streams several hours long, and your own recordings. One video often mixes kinds, for example an edited talking-head intro followed by a screen recording. So the kind has to be decided per stretch of video, not per video.
3. **Three uses:**
   - answer questions (which needs search and exact facts);
   - follow steps (which needs exact commands, code and screen state, in order);
   - study how something was made (which needs measurements: cut rhythm, timing, sound).
4. **Cost has two parts:** paid tokens, and the machine's time. The volume is large, so cost per hour of video matters. So does doing a quick pass over a pile and going deep only on chosen videos.
5. **This is a foundation.** The output format and the query tools are the contract that everything later builds on. They must stay stable while the parts underneath are swapped.

## What the evidence says (it decides the design)

From the workspace wiki and this session's searches:

- **Models get exact screen text wrong.** In the MME-VideoOCR benchmark, vision models "correct" misspelled screen text into real words. On spoken versus on-screen text, the screen wins: narration said "some" where the screen showed `=SUM(B3:B10)`. Exact text has to come from OCR.
- **Models get timing wrong.** Gemini 3.1 Pro's word times are off by 871 ms on average. There are forum reports of Gemini timestamps drifting by up to 16 s. A forced aligner (a model that matches known text to the audio) gets within 25–53 ms (Qwen3-ForcedAligner). Times have to come from code.
- **Gemini answers confidently and wrongly 43–48% of the time when detail is lost; Claude does so 5–9% of the time** (one preprint). That's why I use Gemini for cheap, broad watching and Claude for precise reading of a still frame.
- **Cut detectors miss most screen changes.** On one tutorial, only 8–15 of 44 screen states fell near a detected cut. A measured rule finds them instead: keep the frame that settles after a change. Regions that never stop moving (a webcam bubble, an animated background) must be masked first. This was measured on this machine.
- **Text records with search beat stuffing frames into the prompt.** The Programmatic Multimodal Memory paper (PMM) reports 118k tokens per question for the record-query approach against 315k for the same memory packed into the prompt. Azure Video Indexer stores each distinct piece of screen text once, with its time ranges. That's the shape to copy.
- **Timings on this machine:**
  - faster-whisper large-v3-turbo transcribes 30 minutes of audio in 61–66 s.
  - RapidOCR takes 2–3 s per 720p frame on the CPU.
  - Cut detection runs at 716–2,032 frames/s on 1080p.

## Alternatives considered

| Design | Why not as the base |
|---|---|
| Gemini watches the whole video and writes everything | Wrong exact text and times, as above. The output is fixed to whatever was asked at ingest, and nothing can be re-checked. **Kept** as the describer inside the design. |
| Frames plus transcript dumped to the agent per question (claude-video's approach) | Pays for the frames again on every question. No index, no memory between questions. |
| Gemini answers each question by watching (its "agentic" mode) | Pays per question, and keeps no record. Independent tests are mixed: on 10-minute videos it found more brief events but used more tokens. **Kept** as one zoom tool and as a baseline in the evaluation. |
| Video embeddings and a vector database (Twelve Labs style) | Platforms cost $3–9 per hour of video. Word search worked in PMM. Add embeddings only if the evaluation shows misses that word search can't fix. |
| Everything dense at ingest (OCR every frame, describe every second) | Machine time and tokens grow with video length, mostly to describe nothing. |

## The shape

```
video file + captions + metadata
        │
  ┌─────▼──────┐  seconds: duration, tracks, 3x3 contact sheet,
  │   probe    │  how much speech, cut rate, text density → plan + cost estimate
  └─────┬──────┘
        │                     LOCAL, exact, free
  ┌─────▼──────────────────────────────────────────────────────┐
  │ speech     words + times (Whisper; captions merged, synced)│
  │ picture    shots (cuts) + screen states (change→settle),   │
  │            moving regions masked, keyframe per state/shot  │
  │ text       OCR on states (changed regions) → text ledger   │
  │ sound      speech/music/event tags, loudness              │
  │ speakers   who speaks when                                 │
  └─────┬──────────────────────────────────────────────────────┘
        │ segment list (IDs + exact times)
  ┌─────▼──────┐  PAID, cheap: Gemini Flash-Lite, low res, 1 fps,
  │ describer  │  describes each segment ID: what is seen, what happens,
  └─────┬──────┘  non-speech sound. Code owns the times.
  ┌─────▼──────┐  text-only pass: chapters (or the given ones),
  │ structure  │  chapter summaries, overview, video kind
  └─────┬──────┘
  ┌─────▼──────────────────────────────┐
  │ store: one record table per video  │◄── answers from zoom tools
  │ (SQLite + full-text search)        │    and purpose layers, written back
  └─────┬──────────────────────────────┘
        ▼
  read views: overview.md → chapters/*.md → search / at / frame / look
```

### Six principles behind it

1. Code owns time and exact text; models own meaning.
2. Every record states its source, what kind of evidence it is, and its confidence. Every stream states what it covered.
3. Ingest is cheap and complete; precision comes on demand; answers are written back.
4. Agents read in layers from small to large. Pixels come last, by exact time and crop.
5. Each stage is a versioned, swappable function. A stage's output is cached by file hash plus the stage's version and settings. Improving a stage means re-running only that stage across all videos.
6. Purpose-specific outputs (a step list, a style study, game events) are layers on top. Each writes its own named stream into the store, never into the base.

## The stages

| Stage | Does | Tool (first choice) | Time per hour of video, this machine | Evidence |
|---|---|---|---|---|
| Probe | Plans which stages run and how densely, estimates cost; a stretch with no text gets no OCR | ffprobe, sampled frames, a few OCR samples, speech detection | seconds | measured: 9-frame sheet in ~2 s |
| Speech | Word-timed transcript in the video's language. Prompted with the title so the text keeps capitals and punctuation (a measured trap otherwise). | faster-whisper large-v3-turbo int8 | ~2 min, GPU | measured |
| Captions | Human captions: their text wins, re-timed to the audio. Automatic captions: kept as a second source and as vocabulary. Caption offset found by matching caption words to transcript words. | code | seconds | design |
| Picture | Shot cuts plus settled screen states, with a mask for regions that never stop moving. Every frame is labelled shot, state or in motion. Motion energy per second recorded (useful for game footage). | PySceneDetect adaptive or TransNetV2; the measured "change, then settle" rule | ~2–10 min, CPU | measured |
| Text | OCR only on new states, and only on the regions that changed. Each distinct line stored once with its appearances (start, end, box). Matching ignores spaces and case, because OCR varies run to run. | RapidOCR (PP-OCRv6) | ~5–50 min, CPU, depends on how often the screen changes | measured per frame; region OCR and GPU speed-up (TensorRT) not yet measured here |
| Sound | Tags per window: speech, music, applause, game sounds and so on. Loudness curve. | ConvNeXt-Tiny-AT or a PANNs-family tagger (527 standard AudioSet classes); ffmpeg loudness meter | ~1 min | not measured (estimate) |
| Speakers | Who speaks when, where there is speech. Names attached later from on-screen name captions or self-introductions. | pyannote community-1 | not measured | older version ran at 2.5% of real time on a V100 |
| Describer | Per segment: what is visible, what happens, the sound | Gemini 3.5 Flash-Lite, low resolution, 20–30 min chunks | a few minutes of waiting on the API | price from Google's page, 2026-12-04 |
| Structure | Chapters, summaries, overview, video kind | Flash-Lite text-only, or Claude Haiku 5.5 | seconds | |

### Decisions inside the stages

- **Both picture detectors run on every video.** Both are cheap. The probe only routes the expensive stages (OCR density, describer, speakers). That handles mixed videos without a per-video "kind" switch.
- **The describer gets the segment list with IDs and answers per ID.** That's the fix for Gemini's drifting times. Events inside a segment carry approximate times and are flagged as approximate.
- **Gemini's audio layer only when it adds something.** Turn it off when local transcription covers the audio, which saves about a quarter of the tokens. Keep it on when music or other sounds matter.
- **Moving regions** (webcam, stream chat, game HUD) start as masks only. Treating them as their own tracks comes later. For example, a fixed HUD box read by recognition-only OCR takes 24 ms and gives a series of numbers ("health dropped at 1:12:40"). Chat could be read every 30 s.
- **Two depths per video.** *Quick*: probe, speech, shots, overview from the transcript, about $0.01/h. *Full*: everything. This lets a large pile be triaged cheaply.
- **Hours-long streams** run in chunks and can resume. Each stage saves its records as it goes, so partial results are queryable during ingest. Audio and frames are decoded as streams, never held whole in 16 GB of RAM. The GPU stages run one after another (they fit in 12 GB together, apart from any local vision model). OCR on the CPU runs in parallel with GPU work on another video.

## The output contract

**Store: one SQLite file per video, plus a catalog for searching across videos.** One file per video can be processed in parallel, copied and deleted on its own. Search is SQLite's built-in full-text search (FTS5) with trigram matching, so it finds OCR'd words with typos. This setup is already proven in claude-real-video.

### One record

Field names are illustrative; the fields themselves are the decision:

```json
{"id":"t-1832","t0":1122.4,"t1":1190.0,"stream":"text","text":"@app.post(\"/items\", status_code=201)",
 "box":[0.31,0.42,0.38,0.03],"basis":"read","source":"ocr:rapidocr-ppocrv6@1","conf":0.97,
 "data":{"state":"s203","region":"editor"}}
{"id":"d-88","t0":1120.0,"t1":1190.0,"stream":"describe","text":"Presenter adds a POST route in the editor, then runs the request in the browser's docs page; a 201 response appears.",
 "basis":"inferred","source":"gemini-3.5-flash-lite@low-1fps","refs":["seg-41"],"approx_times":true}
```

- `basis` is one of: seen, read, heard, inferred. This follows the wiki's study-methods lesson that a model's account of what happened is a hypothesis until it's checked against a frame or a number.
- `refs` links a record to the records it rests on.
- A manifest per video records the file hash, the tracks, each stage's version and settings, coverage ("OCR on 412 settled screens; frames between them not read"), and money spent.

### Read views, generated from the store

**`overview.md`, about 1–3k tokens.** A mock for a 41-minute coding tutorial:

```
# Build a REST API with FastAPI — 41:12
Kind: talking head 00:00–02:10, then screen recording (VS Code, browser)
Speech: English, 1 speaker, 37 of 41 min; own transcript (no uploaded captions)
Screen: 412 settled screens, 6,930 distinct text lines
Sound: music 00:00–00:25, speech after
Coverage: OCR on every settled screen; motion described at 1 fps (approx. times)

## Chapters
1. 00:00 What we'll build
2. 02:10 Project setup: venv, install fastapi + uvicorn
3. 07:45 First route and running the server
...
```

**`chapters/NN.md`: one timeline per chapter, about 5–10k tokens each.** Each line merges the streams. Screen text appears as *what's new* on each screen, so typed code reads like a diff:

```
02:10–02:31  screen s041 · VS Code, terminal open
   said   "First let's make a virtual environment."
   new    $ python -m venv .venv
02:31–02:58  screen s042 · terminal
   new    $ pip install fastapi "uvicorn[standard]"
   said   "…and uvicorn, which is the server."
   seen~  progress bars scroll; install finishes          (model, approx.)
```

Size: one hour is about 30–50k tokens of timeline in total. Splitting it per chapter keeps each read small, and lets a 4-hour stream work the same way.

Two more files: `transcript.md` (speakers, times) and `screens.md` (the text ledger).

### Query tools

These are command-line tools plus a skill that tells agents the reading order: overview, then search, then the moment, then pixels, citing times.

```
<tool> search <video|all> "status_code" [--stream text] [--from 15:00 --to 25:00]
<tool> at     <video> 18:42                  # everything around one moment
<tool> frame  <video> 18:42 [--crop editor|x,y,w,h]   # exact frame from the source file
<tool> ocr    <video> 18:42 --crop …         # full-resolution re-read
<tool> look   <video> 18:30-19:10 "which port does the server start on?"
```

- `look` sends stills or crops to Claude, and motion clips to Gemini with start and end offsets.
- `look` and `ocr` write their answers back as records, with the question asked and the source. The next agent then finds them by search.
- Purpose layers use the same write-back: a step extractor, a style study, a game event log.

## Three cases end to end

1. **40-minute coding tutorial.**
   - Speech takes 1.5 min. The picture stage finds about 400 screens and the cuts in the edited intro.
   - OCR reads the changed editor and terminal regions in about 10–20 min of CPU.
   - The describer costs about $0.10. The overview is ready about 25 minutes after ingest starts.
   - An agent asked to "follow the steps" reads chapters 2–5. It copies commands from `new` lines (OCR), not from the narration.
   - Where indentation in a code block matters, it calls `frame --crop editor` and reads the code from the image.
2. **30-second music clip, no speech.**
   - The probe finds no speech and little text. Transcription only confirms the silence.
   - The sound stage tags music and gives a loudness curve.
   - Shots give the edit rhythm.
   - The describer, with its audio layer on, carries most of the meaning: what's shown, and the mood of the music.
   - Cost is about $0.002. The overview says plainly "no speech; content is visual and musical".
3. **4-hour game stream with webcam and chat.**
   - The moving-region mask finds the webcam and the chat.
   - Shots, motion energy and loud events (spikes in sound tags and loudness) mark the action.
   - Speech plus speakers gives the streamer's commentary.
   - OCR is sparse: game text, menus.
   - The describer runs in 8 chunks for about $0.60–0.80. Chapters come from topic changes in the speech plus the picture segments.
   - An agent asking "when did they beat the boss" searches speech and descriptions, then calls `look` on the 2-minute window.

## Cost

- **Describer.** Gemini 3.5 Flash-Lite costs $0.30 per million input tokens and $2.50 per million output tokens. At low resolution and 1 frame per second, a second of video is about 100 tokens, so an hour is about 360k tokens, or $0.11. Output adds about $0.03–0.04.
- **Structure pass:** about $0.02.
- **Total:** about $0.15–0.20 per hour of video. 1,000 hours costs about $150–200. Quick depth costs about $0.01 per hour.
- **Price risk.** Gemini 3.8 Flash doubles its price on 2027-01-01, which would make the describer about 5x dearer than Flash-Lite. Recheck prices before building. Google's docs disagree on tokens per second, so count tokens on one real clip.
- **Zoom looks are cheap.** A 720p frame is 1,196 tokens: about $0.0001 on Haiku 5.5, $0.0024 on Sonnet 5.5.

## How the result is judged (set before any build or trial)

- **The eval set:** about 20 of your videos covering the 7 kinds. Each gets 10–15 questions split across the three uses:
  - facts, each with an answer and a time;
  - for tutorials, a "follow the steps" task with an end state that can be checked;
  - for "how was it made", a question with a measured answer: number of cuts, when the music starts, the exact command typed.
- **Who writes the questions:** an agent drafts them by watching with a strong model, and you correct them. The questions are kept apart from any tuning.
- **Score per answer:** correct or not; time within ±3 s; tokens and $ the answering agent spent; whether it needed pixels.
- **The test of whether the design is needed:** it must beat "transcript only" on accuracy, and "Gemini watches the video for each question" on cost at equal accuracy.
- **Checks per stage:**
  - word error rate on 5 minutes of each kind;
  - exact-line rate for OCR on 50 screens;
  - for screen states, the share of hand-labelled changes found within 1 s, on 3 videos. Nobody has published this for screen recordings.

## Build order

0. Eval set and scoring script.
1. Core record: probe, speech plus captions, picture, text, sound, store, read views, `search`, `at` and `frame`.
2. Describer, structure, `look` with write-back.
3. Speakers.
4. Region tracks: HUD numbers, chat.
5. Rebuilding code layout from OCR boxes.
6. Only if the evaluation asks for them: embeddings, a local vision model.

## Not yet measured (each is a trial with a stated judge)

- **Local vision model instead of Gemini.** It would make private videos fully offline. Qwen3.5-4B's BF16 weights take 8.46 GiB on a 3060, which is tight, and nobody has published its speed there. Judge: describer quality on the eval questions.
- **OCR speed-ups.** OCR of changed regions only, and RapidOCR on the GPU through TensorRT (the maker reports the detector at 0.047 s against 1.13 s on the CPU, on a 3060). Judge: minutes per hour of video, and exact-line rate.
- **Qwen3-ASR (Apache 2.0, 52 languages) plus its aligner instead of Whisper.** Matters for non-English videos and precise word times. Judge: word error rate and word-time error.
- **Whether answering per segment ID really fixes Gemini's timing.** Judge: event times against hand-labelled ones.
- **Speaker separation speed, and hardware video decoding under WSL.**

## Questions for you

1. **How many hours of video per month?** Below roughly 1,000 hours ($150–200), I recommend full depth on everything. Far above that, quick depth by default and full depth on chosen videos.
2. **May your own recordings go to Google's paid API?** Paid-tier data isn't used for training. I recommend allowing it, with a local-only flag per video.
3. **Does the source file stay after ingest?** If it doesn't, the tool keeps keyframes at native resolution instead of pulling frames from the source on demand. I estimate 100–300 MB per hour of video, not measured.
4. **What languages?** Mostly English, or a real share of others? This decides between Whisper and Qwen3-ASR.
5. **Which ~20 videos make the eval set?** A folder is enough; I draft the questions and you correct them.

Before building, the tools this rests on that have no `Studied:` line in the wiki need a `/flow:research` pass first. I didn't check which ones have it; candidates are PySceneDetect or TransNetV2, pyannote, the sound tagger, and Gemini's video API.

Sources (web, this session): [Qwen3-ASR report](https://arxiv.org/html/2601.21337), [Qwen3-ASR GitHub](https://github.com/QwenLM/Qwen3-ASR), [Alibaba Cloud blog on Qwen3-ASR](https://www.alibabacloud.com/blog/602843), [pyannote community-1](https://huggingface.co/pyannote/speaker-diarization-community-1), [pyannote 3.1 card](https://huggingface.co/pyannote/speaker-diarization), [Baseten on pyannote](https://www.baseten.co/blog/how-baseten-makes-pyannotes-diarization-models-96x-faster/), [ConvNeXt-Tiny-AT](https://huggingface.co/topel/ConvNeXt-Tiny-AT), [PSLA](https://arxiv.org/pdf/2102.01243), [PANNs](https://arxiv.org/pdf/1912.10211v4), [Qwen3.5-4B on RTX 3060 (Korean guide)](https://wikidocs.net/442287), [vLLM recipe for Qwen3.5-4B](https://recipes.vllm.ai/Qwen/Qwen3.5-4B). Everything else is from the workspace wiki: `wiki/media/video-analysis/`, `wiki/speech/speech-recognition/`, `wiki/ml-models/gemini-api/video.md`, `wiki/ml-models/claude-api/`, `wiki/ml-models/rapidocr/`, `wiki/library/video.md`.

Filed:
- `~/workspace/tmp/lazy4/ours/session-folder/README.md`: what the design is, the open questions, and the next step (the eval set before any code).