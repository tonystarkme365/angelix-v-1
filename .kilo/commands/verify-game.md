# Verify Game Workflow

## Purpose
Run complete verification pipeline for Angelix 2.0 before any commit/merge. Ensures code quality, build integrity, runtime stability, and visual correctness.

## Usage
```bash
# From project root
.kilo/commands/verify-game.md
```

Or run individual steps:
```bash
dotnet csharpier .          # 1. Format
dotnet build Angelix.csproj # 2. Build
dotnet test                 # 3. Test (when GdUnit4Net added)
godot --headless --path . --check-only  # Parse check
godot --path . --quit-after=15          # Runtime test
```

---

## Step 1: Format Code with csharpier

```bash
dotnet csharpier .
```

**Expected**: All C# files formatted per `.editorconfig` (4-space indent, LF endings, etc.)

**If csharpier not installed**:
```bash
dotnet tool install --local csharpier --version 0.30.0
# Or globally:
dotnet tool install -g csharpier --version 0.30.0
```

---

## Step 2: Build Project

```bash
dotnet build Angelix.csproj
```

**Expected Output**:
```
Build succeeded.
    0 Warning(s)
    0 Error(s)
```

**Common Issues**:
- If `addons/godot_mcp` errors → Ensure `<Compile Remove="addons/**/*.cs" />` in `.csproj`
- Missing NuGet packages → Run `dotnet restore`

---

## Step 3: Run Tests (When GdUnit4Net Added)

```bash
dotnet test
```

**Expected**: All tests pass (0 failed)

**Note**: GdUnit4Net not yet added. When added:
```xml
<PackageReference Include="GdUnit4Net" Version="1.0.0" />
<PackageReference Include="GdUnit4Net.Analyzer" Version="1.0.0" />
```

---

## Step 4: Parse Check (Headless)

```bash
godot --headless --path . --check-only
```

**Expected Output** (warnings only, no errors):
```
Godot Engine v4.7.2.stable.mono.official...
GlossaryManager: Loaded 25 terms from JSON
WARNING: VoiceManager: TTS not available on this platform
Unicode parsing error: Byte 20... (Urdu JSON - expected)
```

**FAIL Criteria**:
- Any `SCRIPT ERROR:` or `Parse Error:`
- `Failed to load script`
- `Class ... hides a global script class`

---

## Step 5: Runtime Test (15 seconds)

```bash
godot --path . --quit-after=15
```

**Expected Output** (no SCRIPT ERROR lines):
```
Godot Engine v4.7.2...
VoiceManager: TTS available with voice: ...
GlossaryManager: Loaded 25 terms from JSON
ERROR: No support for shader models... (D3D12 fallback - expected)
WARNING: switching to OpenGL 3... (expected)
WARNING: switching to ANGLE... (expected)
```

**FAIL Criteria**:
- Any `SCRIPT ERROR:` line
- `Failed to load script`
- `System.Exception` / `System.NullReferenceException`
- Process exit code != 0

---

## Step 6: Visual Verification (Godot MCP)

```bash
# Via Godot MCP (requires godot-mcp running)
# 1. Launch scene
# 2. Capture screenshot
# 3. Verify UI/layout matches expected
```

**Manual Checklist** (if running in Godot Editor):
- [ ] Main menu loads: "ANGELIX" title, "Learning is an adventure!", RESUME button
- [ ] Click PLAY → Shows Class cards (9th, 10th, 1st Year)
- [ ] Click Class → Shows Subject cards (Math, Physics, etc.)
- [ ] Click Subject → Shows Medium (English)
- [ ] Click Medium → Shows Units (Unit 1 Real Numbers...)
- [ ] Click Unit → Shows Topics (Rational Numbers, Real Numbers...)
- [ ] Click Topic → Loads lesson_presentation.tscn
- [ ] Lesson loads: Slides, Checkpoints, Practice, Quiz
- [ ] Angel appears, speaks, animates
- [ ] Glossary terms highlight on hover/click
- [ ] Progress saves (XP, stars)

---

## Step 7: Console Log Inspection

**After runtime test, verify NO lines containing**:
- `SCRIPT ERROR:`
- `Parse Error:`
- `Failed to load script`
- `System.NullReferenceException`
- `System.ArgumentNullException`
- `System.InvalidOperationException`

**Acceptable Warnings** (do not fail):
- `WARNING: VoiceManager: TTS not available` (headless)
- `ERROR: No support for shader models...` (GPU fallback)
- `WARNING: switching to OpenGL 3...` (driver fallback)
- `WARNING: switching to ANGLE...` (driver fallback)
- `Unicode parsing error...` (Urdu JSON console display)

---

## Automated Script (PowerShell)

```powershell
# Save as verify-game.ps1
Write-Host "=== Angelix 2.0 Verification Pipeline ===" -ForegroundColor Cyan

function Check-Step($name, $scriptBlock) {
    Write-Host "`n[$name]..." -ForegroundColor Yellow
    try {
        & $scriptBlock
        Write-Host "[$name] PASS" -ForegroundColor Green
        return $true
    } catch {
        Write-Host "[$name] FAIL: $_" -ForegroundColor Red
        return $false
    }
}

$allPassed = $true
$allPassed = $allPassed -and (Check-Step "Format" { dotnet csharpier . })
$allPassed = $allPassed -and (Check-Step "Build" { dotnet build Angelix.csproj })
$allPassed = $allPassed -and (Check-Step "ParseCheck" { godot --headless --path . --check-only })
$allPassed = $allPassed -and (Check-Step "Runtime15s" { godot --path . --quit-after=15 })

if ($allPassed) {
    Write-Host "`n=== ALL VERIFICATIONS PASSED ===" -ForegroundColor Green
    exit 0
} else {
    Write-Host "`n=== VERIFICATION FAILED ===" -ForegroundColor Red
    exit 1
}
```

---

## CI/CD Integration (GitHub Actions)

```yaml
# .github/workflows/verify.yml
name: Verify Game
on: [push, pull_request]
jobs:
  verify:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with: { dotnet-version: '8.0.x' }
      - name: Install Godot
        run: |
          choco install godot --version=4.7.2
      - name: Install csharpier
        run: dotnet tool install --local csharpier --version 0.30.0
      - name: Format
        run: dotnet csharpier .
      - name: Build
        run: dotnet build Angelix.csproj
      - name: Parse Check
        run: godot --headless --path . --check-only
      - name: Runtime Test
        run: godot --path . --quit-after=15
```

---

## Troubleshooting

| Error | Solution |
|-------|----------|
| `csharpier: command not found` | `dotnet tool install --local csharpier --version 0.30.0` |
| `dotnet build` fails on addons | Ensure `<Compile Remove="addons/**/*.cs" />` in csproj |
| `godot: command not found` | Add Godot to PATH or use full path |
| `SCRIPT ERROR` in parse check | Fix GDScript syntax / missing resources |
| Runtime crashes | Check `godot_run_err.log` for stack trace |

---

## Sign-off

**All steps must pass before merge**. No exceptions.

```
✅ Format    → dotnet csharpier .
✅ Build     → dotnet build
✅ Test      → dotnet test (when ready)
✅ Parse     → godot --headless --check-only
✅ Runtime   → godot --quit-after=15
✅ Visual    → Godot MCP screenshot diff
✅ Logs      → Zero SCRIPT ERROR
```