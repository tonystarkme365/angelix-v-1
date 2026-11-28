# Angelix Recovered Plan (Auto-Generated from Project Discovery)

**Generated:** 2025-11-25  
**Source:** Project files at `C:\Users\Abeel Computer\Documents\angelix-v-1`

---

## 1. EXACT RECOVERED VISION (from `docs/architecture/VISION.md`)

### Core Vision Statement
> **Angel is the game.** Everything else serves the Angel-student relationship.

**Angelix 2.0: Living Lesson Islands** — A complete redesign from "lesson viewer" to **living 2D world with a living Angel companion**.

Transform Angelix from a passive lesson viewer into a **living 2D world** where:
- Each lesson = **independent magical island** with unique theme
- Angel is a **living companion** who walks, talks, remembers, and grows
- Learning happens through **natural bilingual conversation** (Urdu + English)
- **Visual memory hooks** (color, space, emotion) anchor concepts permanently
- **Zero barriers** — instant teleport, no loading screens, zero friction

### Core Design Principles (from Vision)

| Requirement | Implementation |
|-------------|----------------|
| **No world navigation** | Menu → Click lesson → Instant teleport to lesson island |
| **Camera behavior** | Instant teleport + smooth camera rotation to face Angel |
| **Per-lesson worlds** | Each lesson = unique procedural island (Theme: Rational Numbers = Desert of Fractions, Irrational = Crystal Caves, etc.) |
| **Speech bubbles** | Foggy/glassy render effect (shader), no typewriter |
| **Language** | Urdu script (Nastaliq) + English inline, **no Roman Urdu** |
| **Glossary** | 10,000+ entry Urdu↔English glossary (offline SQLite) |
| **Angel personality** | Friend, not tutor — remembers, empathizes, jokes, grows |
| **Dialogue** | Natural, contextual, Urdu+English mixed naturally |

### Key Design Decisions

| Decision | Rationale |
|----------|-----------|
| **No Ollama** | Fully offline, deterministic, safe for kids |
| **Template NLG** | Predictable, curriculum-aligned, personality-consistent |
| **2D not 3D** | Performance on low-end devices, clearer visuals |
| **Angel always visible** | Emotional anchor, visual memory anchor |
| **Speech bubbles** | Reading + listening dual encoding |
| **TileMap world** | Spatial memory, exploration joy |
| **Cute aesthetic** | Emotional connection → better retention |

---

## 2. CURRICULUM STRUCTURE (PCTB Mathematics-9, Unit 1)

```
PCTB Mathematics-9, Unit 1: Real Numbers
├── 1.1 Introduction to Real Numbers (IMPLEMENTED)
│   ├── 1.1.1 Combination of Rational & Irrational (R = Q ∪ Q')
│   ├── 1.1.2 Decimal Representation of Rational Numbers
│   │   ├── Terminating decimals (1/4=0.25, 3/8=0.375)
│   │   ├── Non-terminating recurring (0.333..., 0.1666...)
│   │   └── Converting recurring to p/q (0.5̅ = 5/9)
│   ├── 1.1.3 Decimal Representation of Irrational Numbers
│   │   ├── π, e, √2, √5
│   │   └── Classification examples
│   ├── 1.1.4 Number Line Representation
│   │   └── √5 via right triangle (Example 2)
│   └── 1.1.5 Properties of Real Numbers (heading only)
├── 1.2 Properties of Real Numbers (NOT IMPLEMENTED)
├── 1.3 Radicals (NOT IMPLEMENTED)
└── ... (rest of Unit 1)
```

### Lessons Implemented (Content):
- ✅ `math.u01.real-numbers` (Sections 1.1.1 – 1.1.4) — **Fully implemented with 8 slides, practice, quiz, angel_replies**
- ❌ `math.u01.rational-numbers` (planned, not in content/)
- ❌ `math.u01.real-numbers.rational-irrational-combination` (planned)

---

## 3. CONTENT STRUCTURE (JSON Schema for `content/topics/*.json`)

```json
topic.json
├── topic_id: "math.u01.real-numbers"
├── title: "1.1 Introduction to Real Numbers"
├── source_pages[] (PCTB page references)
├── explanation (narrative content)
├── pakistani_life_example (localized context)
├── worked_example (step-by-step from textbook)
├── practice[] (self-check prompts)
├── quiz[] (3 MCQ with citations)
├── angel_replies[] (20+ intents × moods)
├── teaching_animation[] (number line steps)
├── world_activity (number line + quiz orbs)
└── slides[] (8 slides)
    ├── id, narration, caption
    ├── animation_actions[] (at, action, params)
    └── checkpoints[] (question, hint, feedback)
```

### Current Content: `math.u01.real-numbers.json`
- **8 slides** covering: Hook → Show (Real Numbers, Rationals, Irrationals) → Do (worked example √5) → Test (checkpoints) → Lock
- **8 slides**: s1-hook, s2-show-real-numbers, s3-show-rational, s4-show-irrational, s5-do-worked-example, s6-test-checkpoint-rational, s7-test-checkpoint-irrational, s8-lock-summary
- **Practice**: 1 self-check item (locate √2 on number line)
- **Quiz**: 3 MCQ questions with citations
- **Angel Replies**: 14 intents × moods (explain_again, give_hint, quiz_me, why_wrong, encouragement, smalltalk, frustration_recovery, joke, fun_fact, study_buddy, progress_celebration, xp_award, combo_streak, growth_mindset)
- **Teaching Animation**: 6 steps for number line visualization
- **World Activity**: Number line marker tasks + quiz orbs

---

## 4. TECHNICAL ARCHITECTURE (from `docs/architecture/README.md`)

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

### File Structure (Target)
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

## 5. CURRENT IMPLEMENTATION STATUS (from Flowcharts)

| Component | Status | Notes |
|-----------|--------|-------|
| Menu Navigation | ✅ Complete | 6-page flow (Home→Class→Subject→Medium→Units→Topics) |
| Lesson Engine | ✅ Complete | Slides → Practice → Quiz → Score |
| Checkpoints | ✅ Complete | Per-slide, validated answers |
| Practice | ✅ Complete | Self-check with solutions |
| Quiz | ✅ Complete | 3 MCQ, first-answer scoring |
| Understanding Score | ✅ Complete | 75/25 weight, persisted |
| Angel Brain | ✅ Complete | Keyword intent + reviewed replies |
| Ollama Integration | ✅ Complete | Optional, grounded in facts |
| Voice (TTS) | ✅ Complete | Windows TTS via DisplayServer |
| Learning Progress | ✅ Complete | JSON persistence |
| PCTB Content | ⚠️ Partial | Only 1.1 implemented |
| Other Units/Subjects | ❌ Missing | Only Math U1.1 exists |

---

## 6. FLOWCHARTS (from FLOWCHARTS.md)

### 1. Main Menu Navigation Flow (6-Page Flow)
```
HOME → CLASSES → SUBJECTS → MEDIUM → UNITS → TOPICS → LESSON SCENE
```

### 2. Lesson Presentation Flow
```
OPEN TOPIC → SLIDES PHASE (narration, animation, checkpoints)
    → PRACTICE PHASE (prompt, solution, self-check)
    → QUIZ PHASE (3 MCQ, immediate feedback)
    → SCORE PHASE (UnderstandingScorer, LearningProgress)
    → FINISH / MENU
```

### 3. Angel Interaction Flow
```
STUDENT INPUT → CHECKPOINT? → YES: AngelBrain.check_checkpoint_answer()
                    NO → FREE QUESTION? → YES: OllamaClient → AngelBrain fallback
                           NO → PRACTICE PHASE? → YES: self-check
                                  NO → QUIZ PHASE? → YES: _on_quiz_choice()
```

### 4. Data Persistence Flow
```
LESSON COMPLETE → UNDERSTANDING SCORE (UnderstandingScorer)
    → LEARNINGPROGRESS PERSISTENCE (record_attempt, record_understanding)
    → RESUME LATER? → GameSession.resume_pending = true
```

---

## 7. KEY EXISTING FILES (Verified Present)

### Scenes
- `scenes/ui_menu.tscn` → `scripts/core/home_menu.gd`
- `scenes/lesson_presentation.tscn` → `scripts/lesson_presentation.gd`
- `scenes/main.tscn` (3D world entry point)

### Scripts (Core)
- `scripts/core/game_session.gd` — Autoload, topic selection, resume persistence
- `scripts/core/voice_manager.gd` — Offline TTS via DisplayServer
- `scripts/core/voice_manager.gd` — Offline TTS via DisplayServer (duplicate in scripts/)
- `scripts/core/learning_progress.gd` — JSON persistence
- `scripts/core/understanding_scorer.gd` — 75/25 weighted scoring
- `scripts/core/home_menu.gd` — 6-page menu flow
- `scripts/core/ollama_client.gd` — Optional local LLM
- `scripts/lesson_presentation.gd` — Main lesson engine (941 lines)
- `scripts/lesson.gd` — Alternative lesson view
- `scripts/angel_presenter.gd` — Angel animations
- `scripts/angel_brain.gd` — Offline intent detection
- `scripts/angel.gd` — 3D Angel entity
- `scripts/follow_camera.gd` — Camera rig
- `scripts/day_night_cycle.gd` — Sky/light cycle
- `scripts/learning_station.gd` — 3D topic stations
- `scripts/number_line_activity.gd` — 3D number line activity
- `scripts/quiz_orb.gd` — True/false orbs
- `scripts/glossary/glossary_manager.gd` — Glossary system
- `scripts/angel/angel_brain.gd` — Angel intent detection
- `scripts/angel/angel_companion.gd` — Angel companion

### Content
- `content/topics/math.u01.real-numbers.json` — Complete first lesson (666 lines)
- `resources/glossary/glossary.db` — SQLite glossary database
- `resources/fonts/NotoNastaliqUrdu-Regular.ttf` — Urdu font
- `resources/fonts/Inter-Regular.ttf` — Latin font
- `audio/bus_layout.tres` — Audio bus layout
- `shaders/sky_gradient.gdshader` — Sky gradient shader
- `shaders/speech_bubble_foggy.gdshader` — Foggy speech bubble shader

### Project Config
- `project.godot` — Godot 4.7, main_scene = `ui_menu.tscn`, features = ["4.7"]
- Autoloads: GameSession, VoiceManager, GlossaryManager, MCPGameBridge

---

## 8. IMPLEMENTATION GAPS (Per Vision vs Current)

| Vision Requirement | Current Status | Gap |
|--------------------|----------------|-----|
| **Foggy speech bubbles** | Shader exists (`speech_bubble_foggy.gdshader`) | Not integrated into lesson_presentation |
| **Urdu script (Nastaliq)** | Font exists (`NotoNastaliqUrdu-Regular.ttf`) | Not used in lesson UI |
| **Per-lesson islands** | Only `lesson_presentation.tscn` (shared) | Need per-topic island scenes |
| **Teleport camera** | Not implemented | Need teleport camera system |
| **Angel as living companion** | AngelBrain (keyword), AngelPresenter (animations) | No Spine2D Angel, no walking/following |
| **Glossary auto-linking** | Database exists | Not integrated into lesson UI |
| **Per-lesson independent worlds** | Shared `lesson_presentation.tscn` | Need per-topic `.tscn` scenes |
| **No Roman Urdu** | Content uses Roman Urdu | Must use actual Urdu script |

---

## 9. NEXT STEPS TO COMPLETE FIRST MATH LESSON PER VISION

### Phase 1: Foundation (Immediate)
1. **Integrate foggy speech bubble shader** into lesson_presentation
2. **Use Noto Nastaliq Urdu font** for Urdu text rendering
3. **Create per-topic lesson island scene** for `math.u01.real-numbers`
4. **Implement teleport camera** from menu → lesson island

### Phase 2: Angel Companion
1. **Add Spine2D Angel** (or procedural 2D Angel) that walks/follows
2. **Integrate Angel into lesson island** (walks, speaks, follows student)
3. **Foggy speech bubbles** for all Angel dialogue

### Phase 3: Glossary Integration
1. **Auto-link glossary terms** in narration/text
2. **Tap-to-reveal** glossary popup with Urdu+English
3. **Audio pronunciation** for glossary terms

### Phase 4: Polish & Verify
1. **Urdu script rendering** (no Roman Urdu)
4. **Complete automated verification** (headless Godot + E2E test)

---

## 10. VERIFICATION REQUIREMENTS (Phase 3 Gates)

1. `dotnet build` → must exit 0 with 0 errors (if C# used) — **N/A, pure GDScript**
2. `godot --headless --check-only --path .` → 0 parse/UTF-8 errors
3. Live E2E Test (`res://tests/test_angelix_e2e.gd`):
   - Verify all UI containers/buttons render with `size > (0, 0)`
   - Programmatically click: Home → Play → Math → English → Unit 1 → Real Numbers
   - Verify lesson slides render, Angel speaks, checkpoints work
   - Complete practice → quiz → score → save
   - Click RESUME → verify resume at correct slide
   - Exit code 0, ZERO `ERROR:` or `SCRIPT ERROR` lines

---

## 11. GIT & GITHUB REQUIREMENTS (Phase 4)

1. Write `.kilorules` in project root with verification requirements
2. Commit verified milestone
3. Push to GitHub `main` (create repo if needed)
4. Report: repo URL, commit hash, test output

---

**END OF RECOVERED PLAN**

*This document was auto-generated from project discovery on 2025-11-25. All content extracted from existing project files at `C:\Users\Abeel Computer\Documents\angelix-v-1`.*