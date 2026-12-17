---
name: research
description: Research a question, primary-source first, and save a cited Markdown report. Use for facts about one thing (docs, APIs, specs, source code) and for choosing between options ("best X for Y", "A vs B", design decisions).
---

Run the research in a **background agent** with a fresh context, so you keep working while it reads.

## Classify

- **Fact** about one thing: follow every claim to the primary source that owns it (official docs, source code, specs, first-party APIs).
- **Choice** between options: read [deep-research.md](deep-research.md), then run its tiered parallel `researcher` subagents. Primary sources still outrank blogs and forums.

## Report

Write one Markdown file where the repo keeps such notes (match the convention; else pick a sensible place and say where). Structure: short answer (1-3 sentences), then the detailed report, then sources.

## Done when

- every claim carries a source URL or file path
- a Choice report covers at least 3 options, each with its gotchas
- the file is saved and its path reported
