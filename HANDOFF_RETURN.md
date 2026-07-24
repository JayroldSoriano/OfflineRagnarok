# HANDOFF_RETURN — blank Error root-caused (launcher-argument check)

**From:** higher-level agent (analysis done on macOS against the repo copies of the EXEs/WARP files)
**To:** local Windows agent for rebuild + launch verification
**Date:** 2026-07-25

---

## Root cause of the blank Error (found, with evidence)

**The blank `Error` dialog (`#32770`, empty Static) is the client's
"you did not start me through the launcher" error. Its message string is
blank by design.**

2010+ kRO clients check the command line for a `1rag1`/`1sak1`-type token
(passed by the official `Ragnarok.exe` launcher). When the token is absent,
the client calls MessageBox with caption `Error` and a **blank message
string**, then exits. This is not folklore — it is documented inside WARP
itself:

> `tools\WARP\WARP-rock_win32\Scripts\Patches\CustomMissingLauncherMsg.qjs`
> *"Swap out the **blank string being PUSHed as error message when 1rag1
> type parameters are missing** with a user specified string"*
>
> `Patches\UI.yml` → CustomMissingLauncherMsg: *"Allows changing the **blank
> message** to user specified string **when the client runs without a
> launcher**."*

Every reproduction so far (`Start-Process "$dst\RO.exe"` — no arguments; stock
Akkarin `Ragexe.exe`/`RagexeRE.exe` double-clicked; old Gravity install) started
the EXE **without any launcher token**, and **no build ever included WARP's
`No1and1Arg` ("Disable '1*1' arguments") patch** — so every EXE, stock or
patched, on every data pack, produced the same blank Error. That is why
swapping GRFs/packs never changed anything: the error fires before data
matters.

### Evidence trail (all verifiable in-repo)

1. `client/RagexeRE.epi` (WARP's record of patches embedded in the deployed
   EXE) lists only **13** patches: CallKoreaClientInfo, LoadKrExtSettings,
   HideBuildInfo, NoFilenameCheck, EnableDnsSupport, NoPacketEncr,
   NoEncrForLC, OpenToServiceSelect, FixChatAt, NoHourly, NoSerialDisplay,
   NoGravityAds, NoGravityLogo.
   **Missing:** `No1and1Arg`, `NoGGuard`, `NoHShield`, `NoCDefender`,
   `NoLoginEncr`, `RestoreClientInfo`, `DataFolderFirst`, `GRFsFromIni`.
   `client/RO.epi` is even worse: only HideBuildInfo + NoPacketEncr +
   NoEncrForLC (3 patches).
2. Binary confirmation (strings on `client/RO.exe.lockedbak` vs the clean
   `tools/ragexe/2021-11-03_Ragexe_1635926200.exe`): build-date string wiped
   (HideBuildInfo applied) but `1rag1` check machinery and `sclientinfo.xml`
   untouched (No1and1Arg / RestoreClientInfo NOT applied).
3. `tools/WARP/WARP-rock_win32/warp_out.txt` shows the console run that was
   supposed to apply the full session died early:
   `Tool Error : 'C:/Users/tobyroman/Desktop/RO_Offline/tools/WARP/Patches.yml' is inaccessible`.
   The deployed EXE therefore came from a GUI run with a partial selection
   (matches `LastSession.yml`).
4. The clean 2021-11-03 EXE is a **Sakray/RE build** (`.epi` build info:
   `...\Release Sakray\RagexeRE.pdb`). It reads `sclientinfo.xml` (per WARP's
   own detection in `Scripts/Init/Roc.mjs`), and its stock lub paths are
   `System\iteminfo_Sak.lub` + `System\PrivateAirplane_Sakray.lub` — both
   shipped by the Akkarin pack, so the old `CustomItemInfoLub → itemInfo_true.lub`
   redirection was wrong and has been removed.
5. Earlier `CPrivateAirplaneMgr`-titled dialogs on the RAG_SETUP data were a
   *different, earlier* failure (incomplete data). With full Akkarin data that
   loader succeeds and the next gate — the launcher-argument check — is what
   produces the plain blank `Error`.

---

## Return package

```text
Pack used:                Akkarin kRO Full Client 2023-04-04 (unchanged, keep it)
PACKETVER / Ragexe date:  20211103 / 2021-11-03 Sakray (RagexeRE) — server unchanged
Root cause of blank Error: missing 1rag1/1sak1 launcher argument + No1and1Arg
                          patch absent from every build (blank message is the
                          client's missing-launcher error)
Files changed:            tools/WARP/ro_offline_session.yml            (v3 session)
                          tools/WARP/WARP-rock_win32/ro_offline_session.yml (same)
                          tools/REBUILD_CLIENT.bat                     (new, one-shot rebuild)
                          client/LAUNCH_RO.bat                         (new, correct launch)
                          client/data/clientinfo.xml                   (new, LAN config)
                          client/data/sclientinfo.xml                  (new, LAN config)
                          config.ps1 + Apply-LanIp.ps1                 (write data\*clientinfo.xml too)
                          tools/WARP_PATCH_STEPS.txt                   (v3 GUI checklist)
                          .gitignore                                   (track the two data xmls)
Rebuild server?:          no
How to launch:            tools\REBUILD_CLIENT.bat, then START SERVER.bat,
                          then client\LAUNCH_RO.bat  → admin / admin
Expected result:          service select / login UI, no blank Error
Notes / risks:            see below
```

---

## Windows agent — do this in order

### Step 0 — pull

`git pull` in `C:\Users\tobyroman\Desktop\RO_Offline`. If git refuses because
untracked `client\data\clientinfo.xml` / `sclientinfo.xml` already exist,
delete those two local files and pull again (repo copies are equivalent
127.0.0.1 configs).

### Step 1 — 30-second confirmation of the diagnosis (optional but valuable)

Launch the **current, old** EXE once *with* a token:

```powershell
$dst = "C:\Users\tobyroman\Desktop\RO_Offline\client"
Start-Process "$dst\RO.exe" -ArgumentList '1sak1' -WorkingDirectory $dst
```

Expected: the blank Error does **not** appear (the process gets past the
launcher gate; it may fail later for other reasons — anti-cheat is still
enabled in the old build). Any change from the old behaviour confirms the
diagnosis. If it *still* blank-errors with the token, run ProcMon and report —
that would mean a second, independent blank-error source.

### Step 2 — rebuild the client EXE

```bat
C:\Users\tobyroman\Desktop\RO_Offline\tools\REBUILD_CLIENT.bat
```

It kills clients, deletes stale outputs, runs `WARP_console.exe` **from
inside** `WARP-rock_win32` (avoids the old `Patches.yml is inaccessible`
failure), verifies the critical patches landed in `client\RagexeRE.epi`,
re-embeds the asInvoker manifest via `mt.exe`, and deploys `RO.exe`.

Read its output: it prints a `[WARN]` listing any critical patch that did not
apply. `No1and1Arg` **must** be present; the others are important but the
launcher fix alone should already remove the blank Error.

### Step 3 — launch and verify

1. `START SERVER.bat` (if not running)
2. `client\LAUNCH_RO.bat`
3. Expect service-select/login UI. Login `admin` / `admin` → char select → map.
4. Optional: `@go 0`.

### Step 4 — if a dialog still appears

- It should now contain **readable text** (we patched the blank message via
  `CustomMissingLauncherMsg` and applied `MsgStrings`/`PlainTextDesc`).
  Report the exact text/title — it names the failing subsystem
  (`CPrivateAirplaneMgr` → System lubs; `Cannot init d3d OR grf file has
  problem.` → run OpenSetup, set windowed + basic renderer; etc.).
- `tools\WARP\WARP-rock_win32\SkippedPatches.log` lists patches that failed
  to apply and why.
- ProcMon last-file-before-exit remains the best fallback diagnostic.

---

## Notes / risks

1. **Anti-cheat patches now applied.** `NoGGuard`/`NoHShield`/`NoCDefender`
   were never in the old builds; standalone clients normally need them. If any
   is "skipped" in `SkippedPatches.log` because this client date doesn't carry
   that system, that is fine — skipped-because-not-present is harmless.
2. **clientinfo location.** The Sakray client reads `data\sclientinfo.xml`
   (virtual FS), *not* `client\clientinfo.xml` (root file is documentation
   only). The repo now ships `client\data\sclientinfo.xml` + `clientinfo.xml`
   (127.0.0.1). `DataFolderFirst` makes them win over the official kRO copies
   inside `data.grf` — without that patch the GRF copy (Gravity's servers)
   would silently win. `Apply-LanIp.ps1` now rewrites all three copies with
   the LAN IP.
3. **2021 EXE + 2023-04 data era mismatch** is still a theoretical risk
   (client may warn about unknown newer lua constants once in-game). It does
   NOT cause the blank startup Error. If era problems show up later, Plan B
   from the previous handoff (Ragexe ~2023-04 + matching PACKETVER rebuild)
   remains valid — but don't reach for it until the launcher-fixed build has
   been tested.
4. **`ExternalSettings_kr.lub`**: the client (launched in sak mode) may also
   probe `ExternalSettings_kr_sak`. If a dialog names ExternalSettings, copy
   the existing `data\luafiles514\lua files\service_korea\ExternalSettings_kr.lub`
   to `ExternalSettings_kr_sak.lub` alongside it.
5. **Old EXEs left behind**: `RO.exe.lockedbak` is deleted by the rebuild
   script if unlocked. `_client_keep\RO.exe` is the OLD 3-patch build — refresh
   it from the new `client\RO.exe` before sharing with LAN players.
6. **Launch discipline**: always use `LAUNCH_RO.bat` (or pass `1sak1`
   manually). Never the official `Ragnarok.exe` START.
