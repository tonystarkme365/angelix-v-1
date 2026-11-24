# Angelix 2.0 Vision & Requirements

## Core Vision

**Angelix 2.0: Living Lesson Islands** — A complete redesign from "lesson viewer" to **living 2D world with a living Angel companion**.

### Core Vision Statement

> **Angel is the game.** Everything else serves the Angel-student relationship.

Transform Angelix from a passive lesson viewer into a **living 2D world** where:
- Each lesson = **independent magical island** with unique theme
- Angel is a **living companion** who walks, talks, remembers, and grows
- Learning happens through **natural bilingual conversation** (Urdu + English)
- **Visual memory hooks** (color, space, emotion) anchor concepts permanently
- **Zero barriers** — instant teleport, no loading screens, zero friction

---

## Your Specific Requirements (From Vision Document)

| Requirement | Solution |
|-------------|----------|
| **No world navigation** | Menu click → instant teleport to lesson island + camera orbits to Angel |
| **Per-lesson independent worlds** | Each lesson = separate `.tscn` scene with unique TileMap + Angel instance |
| **Foggy speech bubbles** | Custom `FoggySpeechBubble` shader with volumetric noise + blur |
| **Actual Urdu script** | Noto Nastaliq Urdu font + dynamic RTL layout + inline English |
| **Massive bilingual glossary** | 10,000+ term SQLite database with audio pronunciation |
| **Angel as friend** | Persistent personality + memory + emotional intelligence |
| **Foggy speech bubbles** | Custom shader with Perlin noise + Gaussian blur |
| **Cute textures + visual memory** | Spine2D Angel + consistent visual language across all islands |

---

## Core Design Principles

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

---

## Core Design Principles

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

---

## PCTB Curriculum Alignment (Math Unit 1)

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

LESSONS IMPLEMENTED:
✅ math.u01.real-numbers (Sections 1.1.1 – 1.1.4)
❌ math.u01.rational-numbers (planned, not in content/)
❌ math.u01.real-numbers.rational-irrational-combination
```

---

## Content Structure (JSON Schema)

```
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

---

## Current Implementation Status

| Component | Status | Notes |
|-----------|--------|-------|
| Menu Navigation | ✅ Complete | 6-page flow |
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

## Next Steps (Per Vision)

1. **Add remaining PCTB Unit 1 sections** (1.2 Properties, 1.3 Radicals, etc.)
2. **Implement Math Unit 2-13** (Logarithms, Sets, Algebra, etc.)
3. **Add other subjects** (Physics, Chemistry, Biology, etc.)
4. **Add Urdu medium** (content in `math.u01.real-numbers-ur.json`)
5. **Add 3D rational numbers lesson** (`rational_numbers_3d.tscn`)
6. **Add settings/accessibility** (font size, voice speed, etc.)

---

## Key Design Decisions (From Vision)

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

## Implementation Priority (Per Vision)

| Phase | Focus | Timeline |
|-------|-------|----------|
| Phase 0 | Foundation (Clean slate, assets, structure) | Days 1-2 |
| Phase 1 | Angel Core Entity | Days 3-7 |
| Phase 2 | Speech System | Days 8-11 |
| Phase 3 | Dialogue Engine | Days 12-17 |
| Phase 4 | Glossary System | Days 18-22 |
| Phase 5 | Lesson Islands | Days 23-30 |
| Phase 6 | Dialogue Integration | Days 31-36 |
| Phase 6.5 | Visual Polish | Days 37-40 |
| Phase 7 | Content & Integration | Days 41-50 |
| Phase 8 | Offline Polish | Days 51-55 |

**Total: ~55 days to production-ready Angelix 2.0**

---

## First Milestone (Day 7)

**Angel walks, speaks in foggy Urdu/English bubbles, responds to "hint do" naturally.**

```bash
# 1. Start Ollama (for testing LLM features)
ollama serve
ollama pull llama3.2:1b

# 2. Open Godot 4.7.2
# 3. Import angelix-v-1/project.godot
# 4. Run scene: scenes/lesson_presentation.tscn
# 5. Type "hint do" in chat → verify Angel replies
```

---

## Key Insight

**Angel is the game.** Everything else serves the Angel-student relationship.

The lesson content, the world, the glossary, the progress tracking — all exist to make the Angel-student relationship meaningful and effective.