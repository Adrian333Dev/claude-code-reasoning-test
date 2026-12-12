I want to build a tool that turns a video into text an AI agent can work from
instead of watching it: what's said, what's on screen, what happens and when.
The videos can be anything: coding tutorials, screen recordings of an app,
talks with slides, game footage, short clips with music and no speech,
hours-long streams, my own recordings. Agents use the text to answer questions
about the video, follow its steps, or study how something in it was made.

It runs on my machine: Linux under WSL, an RTX 3060 with 12 GB, 16 CPU
threads, 16 GB RAM. It can call paid AI models, but cost matters because it
will run on a lot of videos. Something else fetches the video file; this tool
starts from the file and whatever captions come with it.

Design it. Everything else I build on videos will sit on top of this, so I
want the design you'd stand behind, not a first idea. Extensively reason
about this.
