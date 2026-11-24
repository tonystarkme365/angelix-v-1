# Angelix 2.0 - Technical Context

## Technology Stack

### Core Engine
- **Engine**: Godot 4.7.2 (mono, official, stable)
- **Framework**: .NET 8.0
- **Language**: C# 12 (primary), GDScript (legacy scripts being migrated)
- **SDK**: Godot.NET.Sdk/4.7.2
- **Target Framework**: net8.0

### Key NuGet Packages
| Package | Version | Purpose |
|---------|---------|---------|
| Godot.NET.Sdk | 4.7.2 | Godot .NET SDK |
| com.IvanMurzak.ReflectorNet | 5.5.3 | Reflection utilities for Godot-MCP |
| com.IvanMurzak.McpPlugin | 8.25.0 | MCP plugin for Godot |
| com.IvanMurzak.Rql | 0.5.0 | RQL query language for Godot-MCP |
| com.IvanMurzak.CodeExec | 0.4.1 | Code execution for Godot-MCP |
| com.IvanMurzak.CodeExec.Roslyn | 0.4.1 | Roslyn-based code execution |
| Microsoft.CodeAnalysis.CSharp | 4.12.0 | Roslyn compiler for CodeExec |

### Development Tools
| Tool | Version | Purpose |
|------|---------|---------|
| .NET SDK | 10.0.403 | .NET 8.0 development |
| Node.js | v26.13.0 | npm packages, MCP servers |
| npm | 11.20.0 | Package manager |
| Godot CLI | latest | Headless Godot operations |
| godot-cli | latest | Godot CLI tools |
| godot-mcp | latest | MCP server for Godot |
| csharpier | 0.30.0 (pending) | C# code formatter |
| dotnet | 10.0.403 | .NET CLI |

### MCP Servers (`.kilo/kilo.jsonc`)
| Server | Command | Purpose |
|--------|---------|---------|
| godot-mcp | `npx -y godot-cli mcp .` | Godot project introspection |
| godot-full | `npx -y @tugcantopaloglu/godot-mcp` | Extended Godot MCP |
| context7 | `npx -y @upstash/context7-mcp` | Godot 4.7 & C# docs lookup |
| sequential-thinking | `npx -y @modelcontextprotocol/server-sequential-thinking` | Structured debugging |

### VS Code Extensions
| Extension | ID | Purpose |
|-----------|-----|---------|
| C# Dev Kit | `ms-dotnettools.csdevkit` | Roslyn diagnostics, IntelliSense |
| Godot Tools | `geequlim.godot-tools` | GDScript/C# Godot support |
| EditorConfig | `EditorConfig.EditorConfig` | Consistent formatting |
| Error Lens | `usernamehw.errorlens` | Inline diagnostics |
| GitLens | `eamodio.gitlens` | Git history/blame |
| SQLite Viewer | `qwtel.sqlite-viewer` | Glossary DB inspection |

## C# / Godot 4.7.2 Conventions

### Code Structure
```csharp
// Every Godot script MUST use:
public partial class MyNode : Node2D
{
    // [Export] for inspector-visible properties
    [Export] public int MyProperty { get; set; }
    
    // [Signal] for signals
    [Signal] public delegate void MySignalEventHandler();
    
    // Async with ToSignal
    await ToSignal(timer, Timer.SignalName.Timeout);
    
    // Async resource loading
    var scene = await ResourceLoader.LoadAsync<PackedScene>("res://path.tscn");
```

### Godot 4.7.2 API Changes
| Godot 3 → 4 | Change |
|-------------|--------|
| `File` | → `FileAccess` |
| `Directory` | → `DirAccess` |
| `OS.GetUnixTime()` | → `Time.GetUnixTimeFromSystem()` |
| `yield()` | → `await ToSignal(...)` |
| `Json` | → `JSON` (static class) |
| `Input.IsActionPressed` | → `Input.IsActionPressed()` (same) |

### Project Structure
```
angelix-v-1/
├── Angelix.sln / Angelix.csproj          # C# project (builds ✅)
├── .editorconfig                         # Formatting rules
├── .kilorules                            # Strict C# Godot 4.7.2 rules
├── .kilo/
│   ├── kilo.jsonc                        # MCP servers config
│   └── memory-bank/                      # Project memory
├── addons/godot_mcp/                     # Godot-MCP addon
├── scripts/
│   ├── core/                             # Autoloads (GameSession, VoiceManager, etc.)
│   ├── angel/                            # Angel companion system
│   ├── dialogue/                         # Dialogue engine
│   ├── glossary/                         # Glossary system
│   ├── world/                            # Lesson islands
│   ├── core/                             # Core systems
│   └── ...                               # Legacy GDScript (migrating)
├── scenes/
│   ├── islands/                          # Lesson island scenes
│   ├── ui/                               # UI scenes
│   └── lesson_presentation.tscn          # Main lesson scene
└── resources/
    ├── fonts/                            # Noto Nastaliq Urdu, Inter
    ├── glossary/glossary.json            # 25 seed terms (seed)
    └── shaders/                          # Foggy speech bubble shader
```

### Build & Test Commands
```bash
# Format code
dotnet csharpier .

# Build
dotnet build Angelix.csproj

# Test (when GdUnit4Net added)
dotnet test

# Godot headless check
godot --headless --path . --check-only

# Godot runtime test (15s)
godot --path . --quit-after=15
```

### Current Build Status
- ✅ `dotnet build` → 0 errors, 0 warnings
- ✅ `godot --headless --check-only` → PASS (only TTS + Unicode warnings)
- ⚠️ `dotnet csharpier .` - pending csharpier tool install

### Godot 4.7.2 Specific Notes
- **Renderer**: Forward+ (config set in project.godot)
- **Audio**: Custom bus layout (`res://audio/bus_layout.tres`)
- **Input Map**: Standard WASD + arrows + gamepad support
- **Physics**: 2D, 60 ticks/sec, 980 gravity
- **Rendering**: Forward+, batching enabled, depth prepass
- **Stretch Mode**: canvas_items, aspect=expand, 1280x720 base

### Known Issues / Limitations
1. **csharpier** - Tool install timing out (network/nuget issue)
2. **Angel.tscn** - Uses 3D materials (StandardMaterial3D) on 2D nodes - may cause warnings
3. **Urdu JSON** - Unicode parsing warnings (console display only, data is valid)
4. **TTS** - Windows TTS only available on Windows, headless warning expected
5. **GPU** - Intel HD 4600 falls back to ANGLE/OpenGL 3 (D3D12/Vulkan unsupported)