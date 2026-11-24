# Angelix Project Flowcharts

## 1. Main Menu Navigation Flow (6-Page Flow)

```
┌─────────────────┐
│     HOME        │  ← Entry point
│ "Learning is    │
│  an adventure!" │
└────────┬────────┘
         │ PLAY
         ▼
┌─────────────────┐
│    CLASSES      │  ← 9th, 10th, 1st Year
│ "Choose class"  │
└────────┬────────┘
         │ SELECT
         ▼
┌─────────────────┐
│   SUBJECTS      │  ← Math, Physics, Chemistry...
│ "Pick subject"  │     (per class)
└────────┬────────┘
         │ SELECT
         ▼
┌─────────────────┐
│    MEDIUM       │  ← English, Urdu...
│ "Choose medium" │
└────────┬────────┘
         │ SELECT
         ▼
┌─────────────────┐
│    UNITS        │  ← Unit 1-13 (Math)
│ "Choose unit"   │
└────────┬────────┘
         │ SELECT
         ▼
┌─────────────────┐
│    TOPICS       │  ← Lessons per unit
│ "Pick lesson"   │
└────────┬────────┘
         │ SELECT
         ▼
┌─────────────────┐
│  LESSON SCENE   │  ← lesson_presentation.tscn
│  (Slides →      │
│   Practice →    │
│   Quiz → Score) │
└─────────────────┘
```

---

## 2. Lesson Presentation Flow

```
┌────────────────────┐
│   OPEN TOPIC       │  ← load_topic() from GameSession
│   _load_topic()    │
└────────┬───────────┘
         │
         ▼
┌────────────────────┐
│  SLIDES PHASE      │  ← _start() → _go_next()
│  _show_slide()     │
│  • Narration       │
│  • Animation       │
│  • Checkpoints     │
└────────┬───────────┘
         │
    ┌────┴────┐
    │ Check-  │──YES──► Wait for student answer
    │ point?  │        _handle_checkpoint_answer()
    └────┬────┘
         │ NO
         ▼
    ┌────┴────┐
    │ More    │──YES──► _go_next() (next slide)
    │ slides? │
    └────┬────┘
         │ NO
         ▼
┌────────────────────┐
│  PRACTICE PHASE    │  ← _start_practice()
│  _present_practice()│
│  • Show prompt     │
│  • Show solution   │
│  • Self-check      │
└────────┬───────────┘
         │
         ▼
┌────────────────────┐
│  QUIZ PHASE        │  ← _start_quiz()
│  _present_quiz()   │  (3 questions)
│  • MCQ choices     │
│  • Immediate FB    │
└────────┬───────────┘
         │
         ▼
┌────────────────────┐
│  SCORE PHASE       │  ← _show_score()
│  Understanding     │  UnderstandingScorer.compute()
│  Persistence       │  LearningProgress.record()
└────────┬───────────┘
         │
         ▼
┌────────────────────┐
│  FINISH / MENU     │  ← _exit_pressed()
└────────────────────┘
```

---

## 3. Angel Interaction Flow

```
┌────────────────────┐
│  STUDENT INPUT     │  (Typed or Listen)
│  _on_send_pressed()│
└────────┬───────────┘
         │
         ▼
┌────────────────────┐
│  CHECKPOINT?       │  → _handle_checkpoint_answer()
│  _awaiting_checkpt │     → AngelBrain.check_checkpoint_answer()
└────────┬───────────┘
         │
    ┌────┴────┐
    │ FREE    │
    │ Q?      │──YES──► OllamaClient.generate() (if available)
    └────┬────┘          → AngelBrain.respond() fallback
         │ NO
         ▼
    ┌────┴────┐
    │ PRACTICE│  → _handle_practice_input()
    │ PHASE?  │     Self-check (yes/no)
    └────┬────┘
         │ NO
         ▼
    ┌────┴────┐
    │ QUIZ    │
    │ PHASE?  │──YES──► _on_quiz_choice()
    └────┴────┘
```

---

## 4. Data Persistence Flow

```
┌────────────────────┐
│  LESSON COMPLETE   │
│  _show_score()     │
└────────┬───────────┘
         │
         ▼
┌────────────────────┐
│  UNDERSTANDING     │  UnderstandingScorer.compute()
│  SCORE             │  (quiz%, practice%, understanding%)
└────────┬───────────┘
         │
         ▼
┌────────────────────┐
│  LEARNINGPROGRESS  │  record_attempt()
│  PERSISTENCE       │  record_understanding()
│  JSON file         │  (user://learning_progress.json)
└────────┬───────────┘
         │
    ┌────┴────┐
    │ RESUME  │──YES──► GameSession.resume_pending = true
    │ LATER?  │         start_index = last_slide_index
    └────┬────┘
         │ NO
         ▼
┌────────────────────┐
│  MENU / NEW LESSON │
└────────────────────┘
```

---

## 5. PCTB Curriculum Alignment (Math Unit 1)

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

## 6. Content Structure (JSON Schema)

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

## 7. Current Implementation Status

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

## 8. Next Steps (Per Flowchart)

1. **Add remaining PCTB Unit 1 sections** (1.2 Properties, 1.3 Radicals, etc.)
2. **Implement Math Unit 2-13** (Logarithms, Sets, Algebra, etc.)
3. **Add other subjects** (Physics, Chemistry, Biology, etc.)
4. **Add Urdu medium** (content in `math.u01.real-numbers-ur.json`)
4. **Add 3D rational numbers lesson** (`rational_numbers_3d.tscn`)
5. **Add settings/accessibility** (font size, voice speed, etc.)