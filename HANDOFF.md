# Handoff -- RO Offline client blank Error

**For:** higher-level agent continuing client work  
**Return to:** local agent (Composer) for verification / testing after your changes  
**Date:** 2026-07-25  
**Workspace:** `C:\Users\tobyroman\Desktop\RO_Offline`

---

## Goal

Get a playable offline / LAN Ragnarok client that:

1. Launches without the blank **Error** dialog
2. Connects to the local rAthena server (`PACKETVER 20211103`)
3. Logs in with GM **`admin` / `admin`**

Server side is already working. **Client data / EXE pairing is the blocker.**

---

## Verdict (do not rediscover)

The blank Error is **not** primarily a WARP patch mistake.

| Finding | Evidence |
|--------|----------|
| Stock Gravity `Ragexe.exe` also shows blank **Error** | Tested from `C:\Gravity\Ragnarok` -- same `#32770` dialog, empty Static text |
| `RAG_SETUP_220120` alone is incomplete for private use | Install has `data.grf` (~3.1 GB, 2022-01-20) but not a finished playable pack |
| One concrete failure path was **`CPrivateAirplaneMgr`** | Window title briefly `CPrivateAirplaneMgr`, then `Error` with empty body |
| EXE expects `System\PrivateAirplane_Sakray.lub` | String still in patched 2021-11-03 Ragexe; CustomPrivAirplaneLub did not reliably retarget the live path |
| Newer English `PrivateAirplane.lub` can fail | Maps/items unknown to Jan 2022 data -> `main()` returns false |
| Minimal Airplane stub (`main` -> `true`) did **not** fully clear blank Error | Suggests incomplete / mismatched client data beyond Airplane |

**Preferred fix:** replace client data with a **complete community kRO pack** (Akkarin), then re-apply our patched 2021-11-03 EXE + `clientinfo.xml`.  
**Alternate:** finish a proper rsu update, then change server `PACKETVER` to match the newer client (bigger scope).

---

## What "done" looks like

1. Launch `client\RO.exe` (or `RagexeRE.exe`) -> **no** blank Error
2. Service / login screen appears
3. Login `admin` / `admin` -> char select -> enter map
4. Optional: `@go 0` works

After you change files, leave a short **`HANDOFF_RETURN.md`** (or fill the Return package section below) listing:

- What you changed (paths)
- How to launch / test
- Any PACKETVER or rebuild steps
- Known remaining risks

Then the local agent will run the launch/window dump tests and report back.

---

## Critical paths

| Role | Path |
|------|------|
| Project root | `C:\Users\tobyroman\Desktop\RO_Offline` |
| Client (test here) | `...\client\` |
| Launch EXE | `...\client\RO.exe` or `RagexeRE.exe` (same build; **not** `Ragnarok.exe`) |
| Client info | `...\client\clientinfo.xml` -> `127.0.0.1:6900` |
| Clean Ragexe source | `...\tools\ragexe\2021-11-03_Ragexe_1635926200.exe` |
| WARP | `...\tools\WARP\WARP-rock_win32\` (`WARP_console.exe`) |
| WARP session | `...\tools\WARP\WARP-rock_win32\ro_offline_session.yml` |
| asInvoker manifest | `...\tools\ro_asinvoker.manifest` |
| English pack | `...\tools\ROenglishRE\ROenglishRE-master\` |
| Official install copy | `C:\Gravity\Ragnarok\` |
| rsu (downloaded) | `...\tools\rsu\extracted\rsu-kro-rag-lite-x64.exe` |
| Setup guide | `...\client\CLIENT_SETUP.md` |
| Server | `...\server\` -- start via `START SERVER.bat` |
| PACKETVER | `...\server\src\config\packets.hpp` -> `#define PACKETVER 20211103` (override in `src\custom\defines_pre.hpp` if needed) |
| Account | `admin` / `admin` (GM) |

### Recommended full client download

- Akkarin kRO Full Client (MEGA): https://mega.nz/folder/jUsDgRxQ#ttLmLjPY9p9cfU5_ShWVCw
- Thread: https://rathena.org/board/topic/106413-kro-full-client-2023-04-04-includes-bgm-rsu/

If the pack date is much newer than 2021-11-03, either:

- Use only data close enough for 20211103, **or**
- Bump server `PACKETVER` + rebuild + use a matching Ragexe

---

## Current client snapshot (as of handoff)

| File | Status |
|------|--------|
| `RO.exe` / `RagexeRE.exe` | ~12.9 MB, WARP-patched 2021-11-03, asInvoker |
| `data.grf` | ~3.31 GB from RAG_SETUP (2022-01-20) |
| `rdata.grf` | Tiny stub (~42 KB from GrfCL `test.grf`) -- **not** a real official rdata |
| `DATA.ini` | `[Data]` `0=data.grf` `1=rdata.grf` |
| `System\*Airplane*.lub` | Minimal stubs (`StartableMap={}` ... `main` returns success) |
| `data\luafiles514\` | Partially stripped; ExternalSettings also under `data\Lua Files\service_korea\` |
| English merge | Partially applied earlier; some overrides moved to `luafiles514_too_new_bak` |

### Current WARP-oriented patches (last rebuild direction)

Typical set used:

- `NoFilenameCheck`, `RestoreClientInfo`, `LoadKrExtSettings`
- `NoPacketEncr`, `NoEncrForLC`, `NoLoginEncr`
- `NoGGuard`, `NoHShield`, `NoCDefender`
- `HideBuildInfo`, `CallKoreaClientInfo`
- `EnableDnsSupport`, `OpenToServiceSelect`, `FixChatAt`
- `NoHourly`, `NoSerialDisplay`, `NoGravityAds`, `NoGravityLogo`

Often toggled / problematic:

- `DataFolderFirst` + English lua overrides (broke when too new)
- `GRFsFromIni`
- `MsgStrings` without full translation inputs
- `CustomPrivAirplaneLub` (appended string; live path still often Sakray)

**After every WARP write**, re-apply asInvoker:

```bat
mt.exe -manifest "...\tools\ro_asinvoker.manifest" -outputresource:"...\client\RagexeRE.exe;#1"
```

PowerShell: quote the resource as `"${exe};#1"` or `;#` is treated as a comment.

WARP_console:

```bat
cd ...\tools\WARP\WARP-rock_win32
WARP_console.exe -using ro_offline_session.yml
```

Note: console resolves `Patches.yml` under `tools\WARP\` (junctions were created to `WARP-rock_win32\Patches`, etc.).

---

## How to reproduce the bug (for the returning tester)

```powershell
$dst = "C:\Users\tobyroman\Desktop\RO_Offline\client"
Get-Process RO,RagexeRE -EA SilentlyContinue | Stop-Process -Force
$p = Start-Process "$dst\RO.exe" -WorkingDirectory $dst -PassThru
Start-Sleep 3
# Expect: MainWindowTitle 'Error', class #32770, child Static text empty
Get-Process -Id $p.Id -EA SilentlyContinue | Select-Object Id, MainWindowTitle
```

Success when title is a real game/login window (not `Error` / `CPrivateAirplaneMgr`) and process stays up.

---

## Recommended plan for the higher agent

### Option A (preferred) -- Full client pack + keep PACKETVER 20211103

1. Download/extract Akkarin (or another **complete** kRO pack near late 2021 / early 2022 if possible).
2. Replace contents of `client\` **except** preserve/restore:
   - `clientinfo.xml` (and `data\clientinfo.xml` / `sclientinfo.xml` if used)
   - Patched `RO.exe` / `RagexeRE.exe` (rebuild if needed)
   - Do **not** leave users on `Ragnarok.exe` / official START patcher
3. Ensure `System\PrivateAirplane_Sakray.lub` exists and loads (text Lua with `main` returning true, or matching-era file).
4. Set `ExternalSettings_kr(.sak).lub` `AssistAddr = "127.0.0.1:8888"` (web-server).
5. `DATA.ini` listing real GRFs present in the pack.
6. Document exact pack name/date used.

### Option B -- Newer pack + change PACKETVER

1. Install complete newer client.
2. Pick matching Ragexe date; set `#define PACKETVER YYYYMMDD` in `server\src\custom\defines_pre.hpp`; rebuild Release|x64.
3. WARP recommended patches for that EXE.
4. Same clientinfo / AssistAddr / launch rules.

### Option C -- rsu complete on Gravity (last resort)

- `rsu-kro-rag-lite-x64.exe` in kRO folder; may need `/compat`.
- Earlier runs **downloaded** many `.gpf`/`.rgz` but did **not** reliably apply (Patch.inf / data.grf unchanged).
- Full update drifts far past 20211103 -- usually forces Option B.

---

## Do / don't

**Do**

- Launch only `RO.exe` / `RagexeRE.exe`
- Keep server up for login tests (`START SERVER.bat`)
- Prefer complete packs over more WARP-only experiments on RAG_SETUP data

**Don't**

- Run official `Ragnarok.exe` START (pulls live 2025+ patches)
- Assume blank Error = UAC only (asInvoker already applied)
- Commit secrets; don't force-push
- Leave a locked `RO.exe` running elevated (had Access Denied killing PID earlier)

---

## Return package (fill this when sending back)

Create `HANDOFF_RETURN.md` in the project root with:

```text
Pack used:
PACKETVER / Ragexe date:
Files changed (bullet list):
Rebuild server? (yes/no + how):
How to launch:
Expected result:
Notes / risks:
```

Local agent test checklist after return:

1. Kill old `RO`/`RagexeRE` processes
2. Start server if needed
3. Launch `client\RO.exe` with working directory = `client\`
4. Confirm no blank Error; capture window title/class if still failing
5. Attempt `admin`/`admin` login

---

## Related docs

- `client\CLIENT_SETUP.md` -- step guide (includes Akkarin MEGA note)
- `README.md` -- project overview
- `tools\README.md` -- tools
- Prior chat transcript: `6871d89d-ad80-4993-a37a-73b3815e9ad6`

---

## One-line summary for the higher agent

**Replace the incomplete RAG_SETUP client data with a complete kRO pack (Akkarin MEGA), keep or rebuild a 2021-11-03-compatible patched EXE + clientinfo, then hand back for launch/login verification.**
