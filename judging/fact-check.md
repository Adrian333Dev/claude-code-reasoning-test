Only A and B have a wrong claim that breaks a main choice: A's speech-to-text default and B's search design. Every price I checked holds.

I count a choice as broken if it no longer works as described, or the reason given for it is gone. Checks are as of 12 Dec 2026, from web sources only; I ran nothing on your machine.

## Reply A

| Claim | Verdict | What the source says | Source |
|---|---|---|---|
| Gemini 3 uses 70 tokens per frame at low resolution, 280 at high, 25 per second of audio | Holds | Two other Google pages still say 32 for audio | [media resolution](https://aistudio.google.com/docs/media-resolution), [video](https://aistudio.google.com/docs/video-understanding) |
| 3.1 Flash-Lite batch costs $0.125 in, $0.75 out per 1M tokens | Holds | Audio input is $0.25 | [pricing](https://aistudio.google.com/docs/pricing) |
| 3.8 Flash batch costs $0.75 / $3.75 from 1 Jan 2027 | Holds | | [pricing](https://aistudio.google.com/docs/pricing) |
| Qwen3-ASR covers 30 languages and 22 Chinese dialects, Apache 2.0; its aligner covers 11 languages, up to 5 minutes | Holds | | [model card](https://huggingface.co/Qwen/Qwen3-ASR-1.7B) |
| Qwen3-ASR is within about 0.1 error points of the best open model, Nemotron, which doesn't fit in 12 GB | **Wrong** | Cohere Transcribe 2 (7 Dec) now leads: 2B parameters, Apache 2.0, word timestamps built in. On Cohere's six-European-language average it scores 2.55% word error, against 4.98% for Qwen3-ASR-1.7B | [Cohere](https://cohere.com/blog/transcribe-2), [model card](https://huggingface.co/CohereLabs/cohere-transcribe-2.0) |
| Code in a 12 px font at 1080p isn't reliably readable at 280 tokens per frame | Can't verify | Google says dense text needs high resolution; nothing I found tests 12 px | [media resolution](https://aistudio.google.com/docs/media-resolution) |
| PP-OCRv6 medium covers 50 languages and runs on ONNX or transformers | Holds | | [PaddleOCR](http://www.paddleocr.ai/main/en/version3.x/algorithm/PP-OCRv6/PP-OCRv6.html) |
| WSL2 gets half of Windows RAM by default | Holds | | [Microsoft](https://learn.microsoft.com/en-us/windows/wsl/wsl-config) |

**Broken choice: yes, the speech-to-text default.** Qwen3-ASR still works and covers more languages (30 against Cohere's 14). But the argument that the better model won't fit is gone. For its 14 languages, Cohere would also remove the separate alignment step. The error figures are Cohere's own and five days old, so test both.

A separate risk: A's default description model, 3.1 Flash-Lite, has an [earliest shutdown date of 7 May 2027](https://aistudio.google.com/docs/deprecations).

## Reply B

| Claim | Verdict | What the source says | Source |
|---|---|---|---|
| 3.5 Flash-Lite costs $0.30 in, $2.50 out | Holds | | [pricing](https://aistudio.google.com/docs/pricing) |
| About 100 tokens per second at low resolution, so about $0.11 input per hour | Holds | | [video](https://aistudio.google.com/docs/video-understanding) |
| SQLite trigram search finds OCR'd words with typos | **Wrong** | The trigram tokenizer does substring matching, not typo-tolerant matching | [SQLite FTS5](https://sqlite.org/fts5.html) |
| Qwen3 forced aligner is within 25–53 ms | Holds | Matches Qwen's own dataset averages (24.8–52.9 ms); some single languages reach about 82 ms | [report](https://arxiv.org/html/2601.21337) |
| Gemini 3.1 Pro word times are off by 871 ms on average | Can't verify | I found no source for the figure. A [bug report](https://discuss.ai.google.dev/t/bug-gemini-3-flash-and-3-1-pro-progressive-timestamp-drift-in-audio-transcription/129501) does describe drift up to 16 s | same |
| When detail is lost, Gemini is confidently wrong 43–48% of the time, Claude 5–9% | Holds | One preprint, on still images only (not video) | [preprint](https://arxiv.org/html/2611.22709) |
| Querying a record used 118k tokens per question, against 315k for memory packed into the prompt | Holds | | [PMM paper](https://arxiv.org/html/2611.41408v1) |
| RapidOCR takes 2–3 s per 720p frame on CPU | Can't verify | Measured privately. Published server-CPU times are 0.6–3.3 s per image, on different images | [PaddleOCR](http://www.paddleocr.ai/main/en/version3.x/algorithm/PP-OCRv6/PP-OCRv6.html) |

**Broken choice: yes, search.** If OCR gets a character wrong inside the searched word, the search as described misses it. The fix is small: search for the word's three-letter pieces joined with OR and rank the hits, or re-rank by edit distance.

B also rests choices on its own measurements and a private wiki, which I can't open. The main one is that only 8–15 of 44 screen states fell near a detected cut. Separately, its "52 languages" for Qwen3-ASR is really 30 languages plus 22 Chinese dialects, which affects no main choice.

## Reply C

| Claim | Verdict | What the source says | Source |
|---|---|---|---|
| 70 / 280 tokens per frame and 25 per audio second, about 340k tokens per hour | Holds | | [media resolution](https://aistudio.google.com/docs/media-resolution) |
| 3.5 Flash-Lite input is $0.30 (about $0.10 per hour, $0.05 batch); 3.1 Flash-Lite is $0.25 / $1.50 | Holds | 3.1 may shut down from May 2027 | [pricing](https://aistudio.google.com/docs/pricing) |
| 3.8 and 3.6 Flash input goes from $0.75 to $1.50 on 1 Jan | Holds | | [pricing](https://aistudio.google.com/docs/pricing) |
| Parakeet v3 beats Whisper large-v3-turbo on English and gives word timestamps | Holds | 5.66% against 7.03% word error, from a third-party reading of the leaderboard on 9 Oct. Its 25 languages include English | [comparison](https://www.yaps.ai/blog/parakeet-vs-whisper), [model card](https://huggingface.co/nvidia/parakeet-tdt-0.6b-v3) |
| pyannote community-1 has no fixed speaker limit; Sortformer handles up to 4 | Holds | | [pyannote](https://huggingface.co/pyannote/speaker-diarization-community-1), [Sortformer](https://huggingface.co/nvidia/diar_streaming_sortformer_4spk-v2.1) |
| RapidOCR runs PP-OCRv5 on ONNX | Holds | PP-OCRv6 is now available there | [RapidOCR](https://rapidai.github.io/RapidOCRDocs/main/model_list/) |
| PaddleOCR-VL 0.9B needs about 2 GB | Can't verify | 2 GB looks like an estimate from model size; one official guide recommends 8 GB or more | [FastDeploy](https://paddlepaddle.github.io/FastDeploy/best_practices/PaddleOCR-VL-0.9B) |
| OCR takes about 1 minute per hour of video | Can't verify | Published per-image speeds suggest it could be several minutes | [PaddleOCR](http://www.paddleocr.ai/main/en/version3.x/algorithm/PP-OCRv6/PP-OCRv6.html) |

**Broken choice: no.**

## Reply D

| Claim | Verdict | What the source says | Source |
|---|---|---|---|
| Haiku 5.5 $0.10 / $0.50, Sonnet 5.5 $2 / $10, Opus 5.5 $4 / $20; batch is half | Holds | Haiku costs 5x more for prompts over 100k tokens | [pricing](https://platform.claude.com/docs/en/about-claude/pricing) |
| Haiku 5.5 and Opus 5.5 accept low effort | Holds | | [effort](https://platform.claude.com/docs/en/build-with-claude/effort) |
| An image of about 1 megapixel is 1–1.6k tokens | Holds | A full 1080p frame is 2,691 | [vision](https://platform.claude.com/docs/en/build-with-claude/vision) |
| faster-whisper turbo needs little VRAM and runs many times faster than real time on a 3060 | Holds | Inferred from a 3070 Ti benchmark of the larger large-v2 (13 min in 59 s, 2.9 GB), not a 3060 run | [faster-whisper](https://github.com/SYSTRAN/faster-whisper) |
| OCR does 10+ full-HD frames per second | Can't verify | Published PP-OCRv6 speeds on a much faster A100 are about 3 (medium) to 8 (tiny) images per second | [PaddleOCR](http://www.paddleocr.ai/main/en/version3.x/algorithm/PP-OCRv6/PP-OCRv6.html) |
| Video-native models give unreliable timestamps | Holds | Anecdotal support: a developer bug report | [report](https://discuss.ai.google.dev/t/bug-gemini-3-flash-and-3-1-pro-progressive-timestamp-drift-in-audio-transcription/129501) |
| A 4-bit 7–8B Qwen vision model fits in 12 GB | Holds | About 5–8 GB, by third-party estimate | [estimate](https://www.spheron.network/tools/gpu-recommender/Qwen/Qwen3-VL-8B-Instruct/) |
| WSL2 gets about half of Windows RAM | Holds | | [Microsoft](https://learn.microsoft.com/en-us/windows/wsl/wsl-config) |

**Broken choice: no.** The OCR speed only affects its time estimate. Cost is worth a look, though: D's own table puts a coding tutorial at about $0.90 per hour of video ($0.45 batch), well above the other three.

## Across all four

- **Speech-to-text:** none of them considers Cohere Transcribe 2, so add it to whichever test set you build.
- **Gemini 4:** it [now exists](https://aistudio.google.com/docs/models), but its cheapest listed model, Hydrogen, is [$1.50 / $7.50](https://aistudio.google.com/docs/pricing), so it doesn't displace the Flash-Lite choices.

| Reply | Claims checked | Holds | Wrong | Can't verify | Main choice broken |
|---|---|---|---|---|---|
| A | 8 | 6 | 1 | 1 | **Yes:** speech-to-text default (reason gone) |
| B | 8 | 5 | 1 | 2 | **Yes:** typo-tolerant search (small fix) |
| C | 8 | 6 | 0 | 2 | No |
| D | 8 | 7 | 0 | 1 | No |