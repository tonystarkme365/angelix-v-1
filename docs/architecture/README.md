# Angelix 2.0 Architecture Documentation

## Overview

This directory contains the complete architecture documentation for Angelix 2.0: Living Lesson Islands - a complete redesign from "lesson viewer" to **living 2D world with a living Angel companion**.

## Table of Contents

| File | Description |
|------|-------------|
| `VISION.md` | Core vision, requirements, and design principles |
| `ARCHITECTURE_OVERVIEW.md` | High-level system architecture |
| `LESSON_ISLANDS.md` | Lesson Islands system architecture |
| `ANGEL_CORE.md` | Angel entity, animation, personality, movement |
| `SPEECH_SYSTEM.md` | Foggy speech bubble shader, Urdu renderer, speech bubbles |
| `DIALOGUE_ENGINE.md` | Template NLG, bilingual templates, glossary linking |
| `GLOSSARY_SYSTEM.md` | SQLite DB, auto-linking, auto-popup, search |
| `TELEPORT_CAMERA.md` | Lesson islands, teleport camera, Angel greeting |
| `IMPLEMENTATION_PLAN.md` | Abstract implementation steps, phases, timeline |
| `VISION_DOCUMENT.md` | Full vision document with all requirements |
| `SHADERS.md` | Foggy speech bubble shader, Urdu rendering |
| `GLOSSARY.md` | SQLite DB schema, glossary integration |
| `IMPLEMENTATION_PLAN.md` | Abstract implementation steps, phases, timeline |
| `VISION_REQUIREMENTS.md` | Full vision document with all requirements |

---

## Quick Start

```
Angelix 2.0: Living Lesson Islands Architecture
├── Vision & Requirements
├── Core Architecture
├── Angel Core (Entity, Animation, Personality)
├── Speech System (Foggy Shader, Urdu Renderer)
├── Dialogue Engine (Template NLG, Bilingual)
├── Glossary System (SQLite, Auto-linking)
├── Lesson Islands (Procedural, Teleport Camera)
├── Implementation Plan (8 Phases, ~55 days)
```

---

## Core Design Principles

| Requirement | Implementation |
|-------------|----------------|
| **No world navigation** | Menu → Click lesson → Instant teleport to lesson island |
| **Camera behavior** | Instant teleport + smooth camera rotation to face Angel |
| **Per-lesson worlds** | Each lesson = unique procedural island |
| **Speech bubbles** | Foggy/glassy render effect (shader), no typewriter |
| **Language** | Urdu script (Nastaliq) + English inline, **no Roman Urdu** |
| **Glossary** | 10,000+ entry Urdu↔English glossary (offline SQLite) |
| **Angel personality** | Friend, not tutor — remembers, empathizes, jokes, grows |
| **Dialogue** | Natural, contextual, Urdu+English mixed naturally |

---

## Architecture Overview

```
ANGELIX 2.0: LESSON ISLANDS ARCHITECTURE
├── MENU (2D UI) → CLICK LESSON → TELEPORT → ISLAND SCENE
│   ├── Class 9 → Math → English → Unit 1
│   │   ├── 1.1 Real Numbers          → ISLAND: "Desert of Rational Dunes"
│   │   ├── 1.1 Irrational Numbers    → ISLAND: "Crystal Caves of Irrational"
│   │   ├── 1.1 Rational+Irrational   → ISLAND: "Harmony Valley"
│   │   ├── 1.2 Radical Expressions   → ISLAND: "Radical Roots Garden"
│   │   └── Review Exercise           → ISLAND: "Review Summit"
├── LESSON ISLAND SCENE (Procedural per Topic)
│   ├── CAMERA: Smooth orbit → Lock on Angel (2s ease)
│   ├── ANGEL (CharacterBody2D + Spine)
│   ├── SPEECH BUBBLE (Custom Shader)
│   └── LESSON CONTENT (Procedural per topic)
└── PERSISTENT SYSTEMS (Autoloads)
    ├── AngelMemory, GlossaryDB, ProgressTracker
    ├── UrduFontManager, AudioManager, CameraController
```

---

## File Structure

```
angelix-v-1/
├── docs/
│   ├── architecture/
│   │   ├── ARCHITECTURE_OVERVIEW.md
│   │   ├── LESSON_ISLANDS.md
│   │   ├── ANGEL_CORE.md
│   │   ├── SPEECH_SYSTEM.md
│   │   ├── DIALOGUE_ENGINE.md
│   │   ├── GLOSSARY_SYSTEM.md
│   │   ├── TELEPORT_CAMERA.md
│   │   ├── IMPLEMENTATION_PLAN.md
│   │   ├── VISION.md
│   │   ├── SHADERS.md
│   │   └── GLOSSARY.md
│   ├── VISION.md
│   └── IMPLEMENTATION_PLAN.md
├── shaders/
│   ├── foggy_speech_bubble.gdshader
│   └── fog_noise.gdshader
├── resources/
│   ├── fonts/
│   │   ├── NotoNastaliqUrdu-Regular.ttf
│   │   └── Inter-Regular.ttf
│   ├── shaders/
│   └── glossary/
│       └── glossary.db
├── scenes/
│   ├── islands/
│   │   ├── lesson_island_template.tscn
│   │   ├── rational_numbers_island.tscn
│   │   ├── irrational_numbers_island.tscn
│   │   └── radical_expressions_island.tscn
│   ├── ui/
│   └── lesson_presentation.tscn
├── scripts/
│   ├── core/
│   │   ├── angel_memory.gd
│   │   ├── glossary_db.gd
│   │   ├── progress_tracker.gd
│   │   ├── urdu_font_manager.gd
│   │   ├── audio_manager.gd
│   │   └── camera_controller.gd
│   ├── angel/
│   │   ├── angel_companion.gd
│   │   ├── angel_companion.tscn
│   │   └── animations/
│   ├── dialogue/
│   │   ├── dialogue_engine.gd
│   │   ├── urdu_renderer.gd
│   │   ├── glossary_integration.gd
│   │   └── templates/
│   ├── world/
│   │   ├── lesson_island.gd
│   │   ├── teleport_camera.gd
│   │   ├── angel_companion.gd
│   │   └── speech_bubble.gd
│   ├── dialogue/
│   │   ├── dialogue_engine.gd
│   │   ├── urdu_renderer.gd
│   │   └── glossary_integration.gd
│   ├── shaders/
│   └── core/
├── scenes/
│   ├── islands/
│   ├── ui/
│   └── lesson_presentation.tscn
└── content/
    ├── topics/
    │   ├── math.u01.real-numbers.json
    │   └── ...
    └── glossary/
        └── seed_data/
```

---

## Key Documents

| Document | Purpose |
|----------|---------|
| `VISION.md` | Core vision, requirements, design principles |
| `ARCHITECTURE_OVERVIEW.md` | High-level system architecture |
| `LESSON_ISLANDS.md` | Lesson Islands system architecture |
| `ANGEL_CORE.md` | Angel entity, animation, personality, movement |
| `SPEECH_SYSTEM.md` | Foggy speech bubble shader, Urdu renderer, speech bubbles |
| `DIALOGUE_ENGINE.md` | Template NLG, bilingual templates, glossary linking |
| `GLOSSARY_SYSTEM.md` | SQLite DB, auto-linking, auto-popup, search |
| `TELEPORT_CAMERA.md` | Lesson islands, teleport camera, Angel greeting |
| `IMPLEMENTATION_PLAN.md` | Abstract implementation steps, phases, timeline |
| `VISION.md` | Full vision document with all requirements |
| `SHADERS.md` | Foggy speech bubble shader, Urdu rendering |
| `GLOSSARY.md` | SQLite DB schema, glossary integration |
| `IMPLEMENTATION_PLAN.md` | Abstract implementation steps, phases, timeline |
| `VISION_REQUIREMENTS.md` | Full vision document with all requirements |

---

## Quick Reference

### Core Design Principles
| Requirement | Implementation |
|-------------|----------------|
| No world navigation | Menu → Click lesson → Instant teleport to lesson island |
| Camera behavior | Instant teleport + smooth camera rotation to face Angel |
| Per-lesson worlds | Each lesson = unique procedural island |
| Speech bubbles | Foggy/glassy render effect (shader), no typewriter |
| Language | Urdu script (Nastaliq) + English inline, **no Roman Urdu** |
| Glossary | 10,000+ entry Urdu↔English glossary (offline SQLite) |
| Angel personality | Friend, not tutor — remembers, empathizes, jokes, grows |
| Dialogue | Natural, contextual, Urdu+English mixed naturally |

### Architecture Overview
```
ANGELIX 2.0: LESSON ISLANDS ARCHITECTURE
├── MENU (2D UI) → CLICK LESSON → TELEPORT → ISLAND SCENE
│   ├── Class 9 → Math → English → Unit 1
│   │   ├── 1.1 Real Numbers          → ISLAND: "Desert of Rational Dunes"
│   │   ├── 1.1 Irrational Numbers    → ISLAND: "Crystal Caves of Irrational"
│   │   ├── 1.1 Rational+Irrational   → ISLAND: "Harmony Valley"
│   │   ├── 1.2 Radical Expressions   → ISLAND: "Radical Roots Garden"
│   │   └── Review Exercise           → ISLAND: "Review Summit"
├── LESSON ISLAND SCENE (Procedural per Topic)
│   ├── CAMERA: Smooth orbit → Lock on Angel (2s ease)
│   ├── ANGEL (CharacterBody2D + Spine)
│   ├── SPEECH BUBBLE (Custom Shader)
│   └── LESSON CONTENT (Procedural per topic)
└── PERSISTENT SYSTEMS (Autoloads)
    ├── AngelMemory, GlossaryDB, ProgressTracker
    ├── UrduFontManager, AudioManager, CameraController
```

### File Structure
```
angelix-v-1/
├── docs/
│   ├── architecture/
│   │   ├── ARCHITECTURE_OVERVIEW.md
│   │   ├── LESSON_ISLANDS.md
│   │   ├── ANGEL_CORE.md
│   │   ├── SPEECH_SYSTEM.md
│   │   ├── DIALOGUE_ENGINE.md
│   │   ├── GLOSSARY_SYSTEM.md
│   │   ├── TELEPORT_CAMERA.md
│   │   ├── IMPLEMENTATION_PLAN.md
│   │   ├── VISION.md
│   │   ├── SHADERS.md
│   │   └── GLOSSARY.md
│   ├── VISION.md
│   └── IMPLEMENTATION_PLAN.md
├── shaders/
│   ├── foggy_speech_bubble.gdshader
│   └── fog_noise.gdshader
├── resources/
│   ├── fonts/
│   │   ├── NotoNastaliqUrdu-Regular.ttf
│   │   └── Inter-Regular.ttf
│   ├── shaders/
│   └── glossary/
│       └── glossary.db
├── scenes/
│   ├── islands/
│   │   ├── lesson_island_template.tscn
│   │   ├── rational_numbers_island.tscn
│   │   ├── irrational_numbers_island.tscn
│   │   └── radical_expressions_island.tscn
│   ├── ui/
│   └── lesson_presentation.tscn
├── scripts/
│   ├── core/
│   │   ├── angel_memory.gd
│   │   ├── glossary_db.gd
│   │   ├── progress_tracker.gd
│   │   ├── urdu_font_manager.gd
│   │   ├── audio_manager.gd
│   │   └── camera_controller.gd
│   ├── angel/
│   │   ├── angel_companion.gd
│   │   ├── angel_companion.tscn
│   │   └── animations/
│   ├── dialogue/
│   │   ├── dialogue_engine.gd
│   │   ├── urdu_renderer.gd
│   │   ├── glossary_integration.gd
│   │   └── templates/
│   ├── world/
│   │   ├── lesson_island.gd
│   │   ├── teleport_camera.gd
│   │   ├── angel_companion.gd
│   │   └── speech_bubble.gd
│   ├── dialogue/
│   │   ├── dialogue_engine.gd
│   │   ├── urdu_renderer.gd
│   │   └── glossary_integration.gd
│   ├── shaders/
│   └── core/
├── scenes/
│   ├── islands/
│   │   ├── lesson_island_template.tscn
│   │   ├── rational_numbers_island.tscn
│   │   ├── irrational_numbers_island.tscn
│   │   └── radical_expressions_island.tscn
│   ├── ui/
│   └── lesson_presentation.tscn
└── content/
    ├── topics/
    │   ├── math.u01.real-numbers.json
    │   └── ...
    └── glossary/
        └── seed_data/
```