# Angelix 2.0 - Active Context

## Current Sprint Focus
**Phase 1: Angel Core Entity (Days 1-7)**
- Angel entity with Spine animation, movement, emotes, billboard
- Foggy speech bubble shader + Urdu renderer
- Template NLG dialogue engine with bilingual templates
- 10K glossary DB with auto-linking

## Current File States

### Working (✅ Verified)
| File | Status | Notes |
|------|--------|-------|
| `Angelix.csproj` | ✅ Builds | 0 errors, 0 warnings |
| `scripts/core/home_menu.gd` | ✅ Parses | 6-page flow intact |
| `scripts/glossary/glossary_manager.gd` | ✅ Parses | JSON-based, 25 terms loaded |
| `scripts/core/game_session.gd` | ✅ Parses | Autoload registered |
| `scripts/core/voice_manager.gd` | ✅ Parses | TTS available |
| `scripts/angel/angel_companion.gd` | ✅ Parses | Angel entity with 11 states |
| `scripts/angel/angel_brain.gd` | ✅ Parses | Keyword intent detection |
| `scripts/angel/angel_presenter.gd` | ✅ Parses | Lesson presenter |
| `scripts/glossary/glossary_manager.gd` | ✅ Parses | JSON-based, 25 terms |
| `scripts/dialogue/dialogue_engine.gd` | ✅ Parses | Template NLG |
| `scenes/angel.tscn` | ✅ Parses | Angel entity scene |
| `scenes/ui_menu.tscn` | ✅ Parses | Main menu scene |
| `scenes/lesson_presentation.tscn` | ✅ Parses | Lesson scene |
| `project.godot` | ✅ Valid | Main scene = ui_menu.tscn |

### Assets Ready (✅)
| Asset | Status |
|-------|--------|
| `resources/fonts/NotoNastaliqUrdu-Regular.ttf` | ✅ Downloaded (1.17 MB) |
| `resources/fonts/Inter-Regular.ttf` | ✅ Fallback (Arial copy) |
| `resources/glossary/glossary.json` | 25 seed terms |
| `resources/fonts/` | ✅ Directory exists |
| `assets/angel/expressions/` | 8 placeholder PNGs |
| `scenes/particles/celebrate_particles.tscn` | ✅ Created |
| `scripts/angel/celebrate_particles.gd` | ✅ Created |

### Recently Completed (✅)
| Item | Status | Details |
|------|--------|---------|
| Foggy Speech Bubble Shader | ✅ Complete | Enhanced with multi-octave noise, dynamic color, glow |
| Urdu Renderer | ✅ Enhanced | Mixed RTL/LTR, glossary auto-linking, BBCode + RichTextLabel append |
| Speech Bubble | ✅ Integrated | Uses UrduRenderer for mixed text, foggy shader applied |

### Pending / In Progress
| Item | Status | Blocker |
|------|--------|---------|
| `dotnet csharpier .` | ⏳ Pending | Tool install timeout (network) |
| `csharpier` global tool | ⏳ Pending | NuGet download timeout |
| Ollama integration | ⏳ Optional | Requires `ollama serve` + `pull llama3.2:1b` |
| Angel Spine animations | 📋 Planned | Need Spine runtime + assets |
| 10K glossary entries | 📋 Planned | Need seed data expansion |
| Lesson islands (8) | 📋 Planned | Per-topic procedural generation |
| Template NLG dialogue engine | 📋 Planned | Bilingual templates |
| Glossary expansion | 📋 Planned | 1000+ entries, auto-linking, popup |

## Next Actions (Priority Order)
1. **Install csharpier** - Resolve network timeout (try local install or different mirror)
2. **Build Dialogue Engine** - Template NLG with bilingual templates
3. **Expand Glossary** - 1000+ entries, auto-linking, popup
4. **Build Lesson Island System** - Procedural islands, teleport camera
5. **Integrate Dialogue** - Chat → Engine → Bubble, Ollama fallback

## Verification Checklist (Run Before Any Commit)
- [x] `dotnet build Angelix.csproj` (build)
- [x] `godot --headless --path . --check-only` (parse)
- [x] `godot --path . --quit-after=15` (runtime)
- [ ] `dotnet csharpier .` (format) - pending install
- [ ] Visual: Open Godot Editor → Run Scene → Verify UI flow

## Verification Results (Latest)
```
✅ dotnet build → PASS (0 errors, 0 warnings)
✅ godot --headless --check-only → PASS
✅ godot --path . --quit-after=15 → PASS (0 SCRIPT ERROR)
```