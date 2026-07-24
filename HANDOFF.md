> **UPDATE 2026-07-25 (higher agent):** Candidate fix applied — WARP
> **`NoLoginOTP`** added to the session (skips the OTP/TokenAgency login that
> this build defaults to, which is what null-derefs against rAthena's plain
> login server). Rebuild with `tools\REBUILD_CLIENT.bat` and retest login.
> Full write-up + next-step (web-auth-token) diagnostics in **`HANDOFF_RETURN.md`**.

# Handoff ? post-login ACCESS_VIOLATION (current blocker)

**For:** next agent continuing client/server work  
**Date:** 2026-07-25 (~02:40 UTC+8)  
**Workspace:** `C:\Users\tobyroman\Desktop\RO_Offline`  
**Repo:** `https://github.com/JayroldSoriano/OfflineRagnarok.git` (branch `main`)

---

## Goal

Playable offline/LAN RO:

1. Launch without blank Error ? **DONE**
2. Login to local rAthena (`PACKETVER 20211103`) ? **partial** (credentials accepted; dies after)
3. Char select �� map ? **BLOCKED**

**GM login:** `admin` / `admin1` (password must be **6+** chars; old `admin`/`admin` is rejected by client)

---

## Current blocker (do not rediscover)

### Symptom

After entering login credentials, client crashes:

| Field | Value |
|--------|--------|
| Exception | `0xc0000005` ACCESS_VIOLATION |
| Null | `edx = 0` |
| Top frames | `0x013b5040` �� `0x00810b51` �� `0x0081314d` �� `0x0089a01b` �� `0x00c52c65` |
| Stack string | **`127.0.0.1:6900`** (ASCII at `001AECCC`) |
| Dump footer | `Job : Novice` / `835` |
| EXE stamp | `0x61823a71` = 2021-11-03 Sakray Ragexe |

Latest dump (user, after pincode skip attempt) is the **same fingerprint** as earlier post-login crashes. Stack still shows `127.0.0.1:6900`.

### What that stack string means

`NoHardCodedAddr` rewrites official TokenAgency host  
`kro-agency.ragnarok.co.kr:6953` �� **clientinfo address:port** = `127.0.0.1:6900` (login port).

So after login the client still runs an **agency/auth connect path** aimed at login. Login does not speak TokenAgency protocol �� bad/null parse �� AV (`edx=0`).

**PIN screen was a red herring for the root cause.** User once *saw* the PIN UI (with pincode forced), but the persistent dump fingerprint is the agency/`127.0.0.1:6900` path ? not char-select rendering alone.

---

## What is already solved

| Issue | Fix |
|--------|-----|
| Blank `#32770` Error (empty Static) | Missing launcher token `1sak1`/`1rag1`. Fix: WARP **`No1and1Arg`** and/or launch via `client\LAUNCH_RO.bat` |
| Official Gravity agency host in dump | WARP **`NoHardCodedAddr`** (string becomes `127.0.0.1:6900`) |
| Full client data | Akkarin kRO Full Client 2023-04-04 in `client\` (`data.grf` ~3.5 GB, `rdata.grf`) |
| Server | rAthena `PACKETVER 20211103`, MariaDB, ports 6900/6121/5121/8888 |
| Password length | Client requires 6+; GM is `admin`/`admin1` |
| Signup button closes client | Empty `registrationweb` ? use `_M`/`_F` register or pre-made account |

### WARP patches that **crash this EXE** (never re-enable)

- **`GRFsFromIni`**
- **`EnableDnsSupport`**

### WARP patches that skip harmlessly

- GG / HackShield / CheatDefender (no GameGuard strings in this Ragexe)

---

## What was tried for post-login AV (and result)

| Attempt | Result |
|---------|--------|
| `NoHardCodedAddr` | Agency host fixed in dump; **crash persists** with `127.0.0.1:6900` |
| `UseOldLogin` + `NoLoginOTP` | Login path changes; **still AV**; idle/launch less stable in some runs |
| `pincode_enabled: no` + `pincode_force: no` | Stops forcing PIN *create* UI; **crash persists** |
| Char-server patch: **do not send `0x8b9`** when pincode disabled | Built into current `char-server.exe` (`"skipping 0x8b9"` string present); **crash persists** with same dump |
| `ExternalSettings_*` AssistAddr �� `127.0.0.1:8888` | Present under `data\luafiles514\...` and `data\Lua Files\...` |
| `char_ip`/`map_ip` �� `127.0.0.1` for local | Applied for host testing |
| `use_web_auth_token: yes` | In `login_athena.conf` / import |

**Conclusion:** Redirecting agency to login is insufficient. Need to **skip/NOP the TokenAgency connect** (or point it at a real compatible service), not only rewrite the host string.

---

## Live environment (as of handoff)

### Client

| Item | Value |
|------|--------|
| Launch | `client\LAUNCH_RO.bat` (passes `1sak1`) |
| EXE | `client\RO.exe` �� copy of WARP output `RagexeRE.exe` |
| Clean source | `tools\ragexe\2021-11-03_Ragexe_1635926200.exe` |
| Session | `tools\WARP\WARP-rock_win32\ro_offline_session.yml` |
| Rebuild | `tools\REBUILD_CLIENT.bat` (must `cd` into `WARP-rock_win32`) |
| asInvoker | `tools\ro_asinvoker.manifest` + SDK `mt.exe` (**x64** kit, not arm64) |
| `sclientinfo.xml` | `data\sclientinfo.xml` ? Sakray reads this (`CallKoreaClientInfo`) |
| Backup EXE | `_client_keep\RO.exe` (older; **no** `NoHardCodedAddr` ? still has `kro-agency`) |

**Current `.epi` patches (deployed):**  
`No1and1Arg`, `IgnoreAccArg`, `NoFilenameCheck`, `DataFolderFirst`, `CallKoreaClientInfo`, `LoadKrExtSettings`, `NoHardCodedAddr`, `MsgStrings`, `PlainTextDesc`, `NoPacketEncr`, `NoEncrForLC`, `HideBuildInfo`, `OpenToServiceSelect`, `FixChatAt`, `NoHourly`, `NoSerialDisplay`, `NoGravityAds`, `NoGravityLogo`, `CustomMissingLauncherMsg`  

**Not in current build:** `UseOldLogin`, `NoLoginOTP`, `GRFsFromIni`, `EnableDnsSupport`

### Server

| Item | Value |
|------|--------|
| Start | Prefer starting `*-server.exe` directly if you need fixed `127.0.0.1` IPs ? `START SERVER.bat` runs `Apply-LanIp` and rewrites import IPs to LAN |
| Import char | `server\conf\import\char_conf.txt` ? `pincode_enabled: no`, `pincode_force: no`, `char_ip: 127.0.0.1` (local) |
| Import map | `map_ip: 127.0.0.1` (local) |
| Char binary | **Rebuilt x64 Release** with skip-`0x8b9` when pincode off (`src\char\char_logif.cpp`) |
| Build note | Servers are **x64**, not Win32. Use `Platform=x64` + `SolutionDir=...\server\` |
| Web | port `8888`, `AssistAddr = "127.0.0.1:8888"` |
| DB | MariaDB, user/db `ragnarok` / `ragnarok` |

### Known process hazard

An elevated/stuck `RO.exe` sometimes cannot be killed (`Access denied`). End it in Task Manager before testing, or launch as `RagexeRE.exe` / unique name to avoid testing the wrong EXE.

---

## Diagnose next (ordered)

### 1) Confirm crash is still agency path (30s)

On next dump, check stack ASCII:

- `kro-agency.ragnarok.co.kr` �� `NoHardCodedAddr` missing / wrong EXE
- `127.0.0.1:6900` �� agency redirected to **login** (current state)
- `127.0.0.1:8888` �� HTTP AssistAddr path
- `192.168.x.x` �� LAN char/map handoff

Also: `netstat` during login ? ESTABLISHED to `6900` and/or `6121`?

- Both �� past login into char; crash during post-login UI/agency  
- Only `6900` �� fail before char  
- `lastlogin` in DB (`mysql -uragnarok -pragnarok ragnarok -e "SELECT userid,lastlogin,last_ip FROM login WHERE userid='admin'"`)

### 2) Identify who calls with null (`edx=0`)

Same top address `0x013b5040` across dumps �� load EXE in IDA/Ghidra/x64dbg (32-bit! Ragexe is x86):

- Resolve `0x013b5040` and callers `0x00810b51` / sometimes `0x00811926`
- Find xref to g_auth_host / `%s:%d` / `kro-agency` snprintf site that `NoHardCodedAddr` patches
- Goal: **NOP the connect/call** after host fill, or return success without socket

### 3) Packet / timing

- Wireshark/RawCap localhost: after login packet, does client open a **second** TCP to `:6900`? (agency)  
- Char console: does it print `Pincode disabled ? skipping 0x8b9`? If never printed, client may die **before** char auth completes (still on login/agency).

### 4) Rule out char-select asset crash

Only after agency is proven skipped:

- Empty char list vs existing char  
- Missing `data\` UI/lua for char select  
- `Job: Novice` / `835` in dump may be Gravity handler defaults ? do not assume map ID 835

---

## Fix next (recommended)

### A ? Primary: skip TokenAgency connect (client)

Do **not** only rewrite host to `127.0.0.1:6900`.

Options:

1. **Custom WARP/hex:** after `NoHardCodedAddr` fill, NOP the function that connects using `g_auth_host` (or force early `ret` / zero the call).
2. **Replace agency host with invalid + soft-fail:** only works if client handles connect fail without AV (so far it does not).
3. Re-test **`UseOldLogin`** carefully *after* agency NOP ? alone it did not fix AV; may still help packet choice.
4. Search WARP/NEMO/community for TokenAgency / `HC_SECOND_PASSWD` / auth-host skip for **2021-11-03 Sakray** specifically.

Keep omitting `GRFsFromIni` + `EnableDnsSupport`.

### B ? Server-side support (secondary)

- Keep pincode off + skip `0x8b9` (already in tree) until PIN UI is proven safe.
- If agency must speak HTTP: ensure web-server routes match what Sakray expects (likely **not** the same as TokenAgency TCP `:6953`).
- For LAN friends: restore `Apply-LanIp` advertised IPs; keep `pincode_*` lines in `config.ps1` template (already added).

### C ? Do not do

- Official `Ragnarok.exe` / live patcher  
- Re-adding `GRFsFromIni` / `EnableDnsSupport`  
- Assuming ��just disable pincode�� is enough (already disproved)  
- Building char-server as **Win32** (binaries are **x64**)  
- Using arm64 `mt.exe` on x64 EXE  

---

## Critical paths

| Role | Path |
|------|------|
| Root | `C:\Users\tobyroman\Desktop\RO_Offline` |
| Client | `client\` ? launch `LAUNCH_RO.bat` |
| WARP session | `tools\WARP\WARP-rock_win32\ro_offline_session.yml` |
| Rebuild client | `tools\REBUILD_CLIENT.bat` |
| Char pincode skip | `server\src\char\char_logif.cpp` �� `chlogif_pincode_start` else-branch |
| Rebuild char | MSBuild `src\char\char-server.vcxproj` `/p:Configuration=Release` `/p:Platform=x64` `/p:SolutionDir=...\server\` |
| Apply-LanIp | `config.ps1` (rewrites import IPs + clientinfo; keeps pincode off) |
| Prior blank-Error notes | Old content superseded; see git history if needed |
| Return doc | Update `HANDOFF_RETURN.md` when fixed |

---

## Done criteria

1. Login `admin`/`admin1` �� **character select** (no AV)  
2. Create/select char �� enter map  
3. Dump no longer shows agency/`127.0.0.1:6900` null-deref path  
4. `HANDOFF_RETURN.md` updated with final patch set + how to launch  

---

## Quick verify commands

```powershell
# Patches in deployed epi
$t = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes("$pwd\client\RO.epi"))
$t.Contains('NoHardCodedAddr'); $t.Contains('No1and1Arg'); $t.Contains('UseOldLogin')

# Char-server skip patch present
([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes("$pwd\server\char-server.exe"))).Contains('skipping 0x8b9')

# Ports
netstat -an | findstr "6900 6121 5121 8888"
```

---

## One-line summary for next agent

**Blank Error is fixed; post-login AV remains. Stack `127.0.0.1:6900` = TokenAgency redirected onto login by `NoHardCodedAddr`. Skipping pincode/`0x8b9` did not help. Next fix: NOP/skip the agency connect itself on the 2021-11-03 Sakray client, then retest char select.**
