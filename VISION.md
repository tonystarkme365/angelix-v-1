# Angelix 2.0 Vision

## Core Identity ("Angel is the Game")
Living 2D interactive learning worlds for Pakistani students (PCTB / Federal Board: 9th Class, 10th Class, 1st Year). Instant scene teleportation (zero loading screens) into per-lesson 2D islands (.tscn) with smooth Camera2D focus onto the living 2D Angel companion.

## Technical Stack
- Engine: Godot 4.7.2 (C# Mono)
- Language: C# .NET, Godot GDScript, SQLite (Microsoft.Data.Sqlite) with FTS5
- Audio: Windows TTS via DisplayServer, procedural chimes, ambient desert wind
- Typography: Noto Nastaliq Urdu font (RTL shaping) + inline English, strict UTF-8 (no BOM)

## Pedagogical Loop (2x5‑Minute Micro‑Cycles)
1. **Hook** – Real‑world scenario (e.g., Bazaar cloth vs √2)  
2. **Show** – Visual/animated explanation of concept (number line, fractions)  
3. **Do** – Interactive practice (place markers on Number Line Bridge, self‑check)  
4. **Test** – Diagnostic 3‑MCQ quiz; each wrong option triggers a misconception‑specific Urdu + English hint  
5. **Lock** – Celebration animation, bilingual Angel feedback, score update, resume position saved

## Diagnostic Quiz & Misconception Mapping
- 3 multiple‑choice questions per lesson.  
- Each incorrect distractor maps to a specific learning misconception (e.g., “0.5̅ = 1/2” → “confuses recurring decimals with terminating decimals”).  
- Angel delivers a short Urdu + English diagnostic hint that clarifies the misconception before the student proceeds.

## Scoring Formula
```
UnderstandingScore = round(0.75 × QuizAccuracy + 0.25 × PracticeAccuracy)
```
- QuizAccuracy = (correct MCQ answers) / 3  
- PracticeAccuracy = (correct self‑check responses) / total practice items  

## Audio & Visual Design
- **Angel voice**: expressive, mood‑aware (neutral, happy, excited, thinking) with Urdu‑English code‑switching.  
- **Tactile UI chimes** synchronized to dialogue cues.  
- **Ambient desert wind** background for the “Desert of Fractions” island, fading in/out with scene transitions.  
- **Frosted‑glass Perlin‑noise shader** for the FoggySpeechBubble, using depth‑based distortion to keep text legible while adding a subtle 3‑D feel.

## Offline Bilingual Glossary (SQLite FTS5)
- Database: `user://angelix_glossary.db` (Microsoft.Data.Sqlite)  
- Virtual table schema:  

```sql
CREATE VIRTUAL TABLE glossary_fts 
USING fts5(term_en, term_ur, definition_en, definition_ur, example_en, example_ur, subject, unit);
```

- Contentless mode optional (`content=''`) for index‑only use.  
- In‑island drawer provides instant <1 ms search for English or Urdu Nastaliq queries.

## Development Harness
- Debug hotkeys (F1‑F6) for instant state jumps during automated MCP verification.  
- Real‑time visual/audio/animation checks via the Godot MCP (127.0.0.1:6550).

## Next Steps
1. Implement remaining PCTB Unit 1 sections (1.2 Properties, 1.3 Radicals, …).  
2. Add other subjects (Physics, Chemistry, Biology, etc.) and Urdu medium content.  
3. Build 3D rational‑numbers lesson (`rational_numbers_3d.tscn`).  
4. Add accessibility settings (font size, voice speed).