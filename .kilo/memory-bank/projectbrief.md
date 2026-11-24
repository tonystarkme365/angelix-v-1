# Angelix 2.0 - Project Brief

## Project Overview
**Angelix 2.0** is an educational adventure game for Pakistani students (Grades 9-12) built with **Godot 4.7.2 (.NET 8 / C#)**. The game features a living **Angel companion** who guides students through PCTB-aligned curriculum through natural bilingual (Urdu/English) conversation in immersive 2D lesson islands.

## Core Vision
> **Angel is the game.** Everything else serves the Angel-student relationship.

Transform Angelix from a passive lesson viewer into a **living 2D world** where:
- Each lesson = **independent magical island** with unique theme (Rational Numbers = Desert of Fractions, Irrational = Crystal Caves, etc.)
- Angel is a **living companion** who walks, talks, remembers, and grows
- Learning happens through **natural bilingual conversation** (Urdu + English inline)
- **Visual memory hooks** (color, space, emotion) anchor concepts permanently
- **Zero barriers** — instant teleport, no loading screens, zero friction

## Target Audience
- Pakistani students Grades 9-12 (Matric/FSc)
- PCTB (Punjab Curriculum & Textbook Board) aligned content
- Bilingual Urdu (Nastaliq) + English interface

## Current State (as of Nov 2026)
- **Engine**: Godot 4.7.2 (.NET 8 / C#) - mono build
- **Architecture**: GDScript-based legacy + C# migration in progress
- **Working Systems**:
  - 6-page menu flow (Home → Class → Subject → Medium → Unit → Lesson)
  - Lesson engine (Slides → Checkpoints → Practice → Quiz → Score)
  - PCTB Math Unit 1.1 implemented (8 slides, practice, quiz, checkpoints)
  - AngelBrain (keyword-based offline intent detection)
  - Ollama integration for optional LLM fallback
  - VoiceManager (Windows TTS via DisplayServer)
  - LearningProgress (JSON persistence)
- **Assets**: Noto Nastaliq Urdu font, Spine-ready Angel rig (GLB), foggy speech bubble shader

## Key Technical Decisions
- **No Ollama dependency** - Fully offline, deterministic, safe for kids
- **Template NLG** - Predictable, curriculum-aligned, personality-consistent
- **2D not 3D** - Performance on low-end devices, clearer visuals
- **Angel always visible** - Emotional anchor, visual memory anchor
- **Speech bubbles** - Reading + listening dual encoding
- **TileMap world** - Spatial memory, exploration joy
- **Cute aesthetic** - Emotional connection → better retention

## Immediate Priorities
1. **Angel Core Entity** - Spine animation, movement, emotes, billboard
2. **Speech System** - Foggy shader, Urdu renderer, instant render (no typewriter)
3. **Dialogue Engine** - Template NLG, bilingual templates, glossary linking
4. **Glossary System** - 10K+ entry SQLite, auto-linking, popup
4. **Lesson Islands** - Procedural islands, teleport camera, Angel greeting
5. **Dialogue Integration** - Chat → Engine → Bubble, Ollama fallback chain
6. **Content** - Build all 8 lesson islands for Real Numbers unit