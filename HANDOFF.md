# Handoff ? RO Offline blank Error (updated)

**For:** higher-level agent continuing client work  
**Return to:** local agent for launch/login verification after your changes  
**Date:** 2026-07-25 (second handoff ? Akkarin pack tried, still failing)  
**Workspace:** `C:\Users\tobyroman\Desktop\RO_Offline`  
**Repo:** `https://github.com/JayroldSoriano/OfflineRagnarok.git` (branch `main`)

---

## Goal

Playable offline/LAN RO client that:

1. Launches **without** the blank **Error** dialog (`#32770`, empty Static text)
2. Connects to local rAthena (`PACKETVER 20211103`)
3. Logs in GM **`admin` / `admin`**

**Server side works.** Client launch is the blocker.

---

## Critical update since first handoff

### Option A was executed ? still blank Error

User downloaded Akkarin **kRO Full Client 2023-04-04** to:

```text
C:\Users\tobyroman\Desktop\RO_Offline\kRO_FullClient_20230404\client\
```

Contents look complete:

| Asset | Present |
|--------|---------|
| `data.grf` | Yes ? ~3552 MB |
| `rdata.grf` | Yes ? ~276 MB |
| `System\` (30 files) | Yes ? includes `PrivateAirplane_Sakray.lub`, `itemInfo_Sak.lub` |
| `BGM\`, `skin\`, `DATA.INI` | Yes |
| Stock `Ragexe.exe` / `RagexeRE.exe` | Yes |

That tree was robocopied into `RO_Offline\client\` (GRFs updated). `clientinfo.xml` restored; WARP-patched **2021-11-03** `RO.exe` rebuilt.

### New verdict (do not rediscover)

| Finding | Evidence |
|--------|----------|
| Blank Error is **not** only ¡°incomplete RAG_SETUP¡± | Pristine Akkarin pack (launch from `kRO_FullClient_20230404\client\`) **also** shows blank Error |
| Stock `Ragexe.exe` (Akkarin) | Alive briefly (~109 MB WS), then `#32770` **Error**, empty Static, exits ~5s |
| Stock `RagexeRE.exe` (Akkarin) | Same blank Error (needs `asInvoker` or elevation; with asInvoker still Error) |
| Our patched 2021-11-03 `RO.exe` on full data | Same blank Error (~1.4s) |
| `CPrivateAirplaneMgr` | Seen earlier on RAG_SETUP data; **not** always the title on Akkarin runs (often just `Error`) |

So the next agent must treat this as: **environment / pack integrity / EXE?data coupling / graphics?init**, not ¡°just get a bigger GRF.¡±

---

## What ¡°done¡± looks like

1. `client\RO.exe` (or chosen Ragexe) ¡æ login/service UI, **no** blank Error  
2. Login `admin`/`admin` ¡æ char select ¡æ map  
3. Optional: `@go 0`  

Leave **`HANDOFF_RETURN.md`** with pack used, PACKETVER, files changed, how to launch, risks.

---

## Critical paths

| Role | Path |
|------|------|
| Project root | `C:\Users\tobyroman\Desktop\RO_Offline` |
| **Akkarin extract (pristine)** | `...\kRO_FullClient_20230404\client\` |
| Working client | `...\client\` |
| Launch | `RO.exe` / `RagexeRE.exe` ? **not** official `Ragnarok.exe` START |
| `clientinfo.xml` | `127.0.0.1:6900`, langtype `1` |
| Clean 2021-11-03 source | `...\tools\ragexe\2021-11-03_Ragexe_1635926200.exe` |
| WARP | `...\tools\WARP\WARP-rock_win32\` + `ro_offline_session.yml` |
| asInvoker | `...\tools\ro_asinvoker.manifest` + `mt.exe` |
| English pack | `...\tools\ROenglishRE\ROenglishRE-master\` |
| Old Gravity install | `C:\Gravity\Ragnarok\` (also blank Error) |
| rsu | `...\tools\rsu\extracted\rsu-kro-rag-lite-x64.exe` |
| GRF tools | `...\tools\GRFEditor\GrfCL\GrfCL\` |
| Server start | `START SERVER.bat` |
| GM | `admin` / `admin` |

### Downloads

- Akkarin MEGA (already used): https://mega.nz/folder/jUsDgRxQ#ttLmLjPY9p9cfU5_ShWVCw  
- Thread: https://rathena.org/board/topic/106413-kro-full-client-20230404-includes-bgm-rsu/  
- 2021-11-03 Ragexe: http://nemo.herc.ws/downloads/2021-11-03_Ragexe_1635926200/  
- OpenSetup: https://nn.ai4rei.net/dev/opensetup/  
- rsu: https://nn.ai4rei.net/dev/rsu/

---

## Current `client\` snapshot

| Item | Status |
|------|--------|
| `data.grf` / `rdata.grf` | From Akkarin 2023-04-04 (~3552 / ~276 MB) |
| `DATA.ini` | `[Data]` `0=rdata.grf` `1=data.grf` |
| `RO.exe` / `RagexeRE.exe` | WARP-patched **2021-11-03**, asInvoker, ~12.3 MB |
| `System\PrivateAirplane_*` | Present from Akkarin (+ aliases) |
| `ExternalSettings` | Written under `data\luafiles514\lua files\service_korea\` and `data\Lua Files\service_korea\` (`AssistAddr=127.0.0.1:8888`) |
| `clientinfo.xml` | Restored (LAN/offline) |
| Leftovers from earlier attempts | Possible old `data\` overrides, stubs, `data_bak_*` ? clean carefully |

### WARP session (last direction)

File: `tools\WARP\WARP-rock_win32\ro_offline_session.yml`

Patches typically: `NoFilenameCheck`, `RestoreClientInfo`, `DataFolderFirst`, `LoadKrExtSettings`, packet/GG disables, `CallKoreaClientInfo`, `GRFsFromIni`, `EnableDnsSupport`, `OpenToServiceSelect`, ads/logo off, etc.

After WARP:

```bat
mt.exe -manifest "...\tools\ro_asinvoker.manifest" -outputresource:"...\client\RagexeRE.exe;#1"
```

PowerShell must quote `"${exe};#1"` or `;#` is a comment.

`WARP_console.exe -using ro_offline_session.yml` ? `Patches.yml` is resolved under `tools\WARP\` (junctions to `WARP-rock_win32\Patches` etc. already created).

---

## Reproduce (tester)

```powershell
$dst = "C:\Users\tobyroman\Desktop\RO_Offline\client"
# Also compare pristine:
# $dst = "C:\Users\tobyroman\Desktop\RO_Offline\kRO_FullClient_20230404\client"
Get-Process RO,RagexeRE,Ragexe -EA SilentlyContinue | Stop-Process -Force
$p = Start-Process "$dst\RO.exe" -WorkingDirectory $dst -PassThru   # or Ragexe.exe on pristine
Start-Sleep 3
# Fail: MainWindowTitle 'Error', class #32770, Static text empty
```

Success: real login/game window; process stays up.

---

## Recommended plan for the higher agent

### 1) Prove pack integrity (first)

- Confirm MEGA extract is complete (compare sizes/file counts to Akkarin thread expectations).
- Re-extract if needed; test **only** from `kRO_FullClient_20230404\client\` with stock EXE before touching WARP.
- Run **OpenSetup** once (windowed, basic renderer) ? blank Error can be a silent gfx/init failure with empty resource string.

### 2) Diagnostics that were not finished

- **ProcMon / last-file-before-Error** on Ragexe (highest value next step).
- Compatibility: Win8 / admin / disable fullscreen optimizations.
- Temporarily rename `GameGuard.des` / HShield (GG diffs already on our hexed EXE).
- Confirm no leftover `data\` folder overrides poisoning DataFolderFirst builds.
- Dump whether Error is Invalid Exe / missing GRF / lua ? titles sometimes `CPrivateAirplaneMgr` on older data.

### 3) Client strategy options

**A ? Keep PACKETVER 20211103**

- Prefer a full pack **closer to late 2021** if Akkarin 2023-04 refuses all EXEs.
- Or fix why even Akkarin stock EXE errors (env/gfx/integrity), then attach hexed 20211103.

**B ? Match 2023 data (likely)**

- Pick a Ragexe near **2023-04** (or date Akkarin¡¯s included EXE actually is).
- Set `#define PACKETVER YYYYMMDD` in `server\src\custom\defines_pre.hpp`, rebuild Release\|x64.
- WARP recommended diffs; `clientinfo` + `AssistAddr`; do not use Gravity launcher.

**C ? rsu on pack** (risky)

- Pack already includes `rsu-kro-rag-lite.exe`. Full live update ¡æ 2025+ data ¡æ forces B and may hit new GRF `/compat` issues.

### 4) Airplane / System notes (if CPrivateAirplaneMgr returns)

- Live path often `System\PrivateAirplane_Sakray.lub`.
- English `PrivateAirplane.lub` `main()` fails if maps/items unknown ¡æ use era-matched file or stub `main` returning `true`.
- `CustomPrivAirplaneLub` may append a string without retargeting the live path ? prefer hex/replace or correct file on disk.

---

## Do / don¡¯t

**Do**

- Launch only private EXE; keep server up for login tests  
- Prefer ProcMon / OpenSetup / PACKETVER realign over more blind WARP on broken launches  
- Write `HANDOFF_RETURN.md` when handing back  

**Don¡¯t**

- Run official `Ragnarok.exe` START (live patches)  
- Assume blank Error = UAC only  
- Commit `*.grf` / full `kRO_FullClient_*` into git (gitignored; huge)  
- Force-push  

---

## Return package

Create `HANDOFF_RETURN.md`:

```text
Pack used:
PACKETVER / Ragexe date:
Root cause of blank Error (if found):
Files changed:
Rebuild server? (yes/no + how):
How to launch:
Expected result:
Notes / risks:
```

Local agent checklist after return:

1. Kill old client processes  
2. `START SERVER.bat` if needed  
3. Launch documented EXE with cwd = client folder  
4. Confirm no blank Error; else capture title/class/children  
5. Try `admin`/`admin`  

---

## Related

- `client\CLIENT_SETUP.md` ? setup + Akkarin link  
- `README.md`, `tools\README.md`  
- Transcript: `6871d89d-ad80-4993-a37a-73b3815e9ad6`  
- Prior handoff commit: `2ef716b`

---

## One-line summary

**Akkarin 2023-04 full data is on disk and still blank-Errors even with stock Ragexe ? find why the EXE dies (gfx/integrity/era), or switch PACKETVER + matching Ragexe; then hand back for login verification.**
