# HANDOFF_RETURN — post-login ACCESS_VIOLATION fix (OTP/TokenAgency)

**From:** higher-level agent (macOS — analysed the binary + WARP patch scripts; cannot run the .exe here)
**To:** local Windows agent for rebuild + login verification
**Date:** 2026-07-25
**Addresses:** the post-login `0xc0000005` crash in `HANDOFF.md`

---

## Root cause (verified against the binary, not guessed)

The 2021-11-03 client is a **full modern OTP / TokenAgency + web-auth-token
Sakray build**. Confirmed by strings inside
`tools/ragexe/2021-11-03_Ragexe_1635926200.exe`:

- `.?AVUILoginOTPWnd@@` (the OTP login window class)
- `\login_interface\bt_otp_normal.bmp`, `bg_newotp1.bmp` (OTP UI assets)
- `TokenAgency`, `kro-agency.ragnarok.co.kr`, `kro-agency-s.ragnarok.co.kr:6954`
- `%s?AID=%d&AuthToken=%s` (the post-login web-auth-token HTTP request)

By **default this client logs in via OTP**: on "Login" it dispatches the OTP
message and opens a TCP connection to `g_auth_host` (the token-agency server)
to fetch a login token *before* talking to the login server.

`NoHardCodedAddr` (in the deployed build) only **rewrites** `g_auth_host` from
`kro-agency…:6954` to the clientinfo address = **`127.0.0.1:6900`**. That is
rAthena's *plain login server*, which does not speak the agency/OTP protocol.
The client connects there, sends the OTP/agency request, gets a normal
login-server reply, parses it as an agency response, dereferences a field that
is null → **`edx = 0` ACCESS_VIOLATION**, with `127.0.0.1:6900` left on the
stack. That is exactly the dump fingerprint in `HANDOFF.md`.

The previous conclusion ("need to skip the agency connect, not just rewrite the
host") was **correct**. The fix below does precisely that — with a real WARP
patch instead of hand-rolled hex NOPs.

## The fix — WARP `NoLoginOTP` (added to the session)

`NoLoginOTP` (`Scripts/Patches/NoLoginOTP.qjs`) patches `UILoginWnd::SendMsg`:

```
push 26h ; push 2735h ; call [eax+18h]   ->   push 0 ; push 2710h ; call [eax+18h]
```

i.e. it swaps the **OTP login message (0x2735)** for the **classic login
message (0x2710)**. The client then sends the ordinary `CA_LOGIN` packet
straight to the login server on 6900 and **never opens the agency/OTP
connection** — so the null-deref can't happen. `validate()` requires
`BuildDate > 20181019`; ours is `20211103`, so it applies.

`NoHardCodedAddr` is **kept** (belt-and-suspenders): with OTP off it is unused
for login, but it still stops any stray code path from reaching the official
`kro-agency…` / `kro-acc…` hosts (the older `_client_keep\RO.exe` lacked it and
showed `kro-agency` in dumps).

### Why not the earlier attempts

- `NoHardCodedAddr` alone → redirects but does **not** skip → the crash you saw.
- `UseOldLogin + NoLoginOTP` together → `UseOldLogin` also swaps the whole login
  *window* and made runs unstable; the two changes fought each other. This
  build uses **`NoLoginOTP` only** (no `UseOldLogin`), which is the minimal,
  targeted change.
- pincode / `0x8b9` skip → those are char-select-stage concerns; the crash
  never got that far (stack was login 6900, not char 6121 or web 8888).

---

## Files changed (this handoff)

| File | Change |
|------|--------|
| `tools/WARP/WARP-rock_win32/ro_offline_session.yml` | **+ `NoLoginOTP`** (after `NoHardCodedAddr`) — the file `REBUILD_CLIENT.bat` consumes |
| `tools/WARP/ro_offline_session.yml` | kept in sync (documented copy) |
| `tools/REBUILD_CLIENT.bat` | verifier now also requires `NoLoginOTP` + `NoHardCodedAddr` in the `.epi`; warns that a missing `NoLoginOTP` = post-login AV returns |
| `HANDOFF_RETURN.md` | this doc |

Deliberately unchanged: `GRFsFromIni`, `EnableDnsSupport` stay **out** (they AV
this EXE). No server source is in the repo, so no server binary was touched —
server to-dos are called out below.

---

## Windows agent — do this

### 1. Rebuild the client
```bat
C:\Users\tobyroman\Desktop\RO_Offline\tools\REBUILD_CLIENT.bat
```
Watch step [4/6]: it must print **`[OK] All critical patches present.`** If it
lists `NoLoginOTP` as missing, open
`tools\WARP\WARP-rock_win32\SkippedPatches.log` — the byte pattern wasn't found
and we need to inspect `UILoginWnd::SendMsg` for this exact EXE.

Confirm in the deployed EXE:
```powershell
$t=[Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes("$pwd\client\RO.epi"))
$t.Contains('NoLoginOTP'); $t.Contains('NoHardCodedAddr'); $t.Contains('No1and1Arg')
# expect: True True True
```

### 2. Start server + launch
```
START SERVER.bat
client\LAUNCH_RO.bat        # RO.exe with cwd + 1sak1
```
Login `admin` / `admin1` (6+ char password). **Expected: reaches character
select with no ACCESS_VIOLATION.**

### 3. Capture the result
- **Char select shown** → the OTP crash is fixed. Create/select a char → map.
  Update this file's status to DONE with the final `.epi` patch set.
- **Still crashes** → grab the new dump and check the stack ASCII (see below);
  the *address* tells you which stage now fails.

---

## If a NEW crash appears (most likely next: web-auth-token, char stage)

The classic login still ends with the client wanting a **web auth token**
(`%s?AID=%d&AuthToken=%s`) to authenticate to the **char server via HTTP**.
That is the `use_web_auth_token` path and it is **server-side** (no server
source is in this repo, so I could not set it here). Verify on the box:

| Stack ASCII in next dump | Meaning | Action |
|--------------------------|---------|--------|
| `127.0.0.1:6900` again | OTP patch didn't take | re-check step 1; SkippedPatches.log |
| `127.0.0.1:8888` or an `http…AuthToken=` URL | web-auth-token / API server | see below |
| `…:6121` / `192.168.x.x` | char/map handoff | char-server IP + pincode/0x8b9 (already in tree) |

Web-auth-token checklist (server side, `login_athena.conf` + char/web conf):
- `use_web_auth_token: yes` **and the web server (port 8888) is actually
  running** — with the token on but no web server, the client hangs/faults on
  the HTTP auth step.
- If you do **not** want the HTTP step at all, set `use_web_auth_token: no`
  server-side; a classic-login client tolerates that. Try this first for pure
  offline — it removes a whole moving part.
- `netstat -an | findstr "6900 6121 5121 8888"` during login to see which
  connections actually open.

`packet_obfuscation` must match the client: the client has `NoPacketEncr` +
`NoEncrForLC`, so the map/char/login side must have obfuscation **off** (no
packet keys). A key mismatch also produces post-handshake garbage → AV.

---

## Current intended client patch set (after this fix)

`No1and1Arg`, `IgnoreAccArg`, `NoFilenameCheck`, `DataFolderFirst`,
`CallKoreaClientInfo`, `LoadKrExtSettings`, `NoHardCodedAddr`, **`NoLoginOTP`**,
`MsgStrings`, `PlainTextDesc`, `NoPacketEncr`, `NoEncrForLC`, `HideBuildInfo`,
`OpenToServiceSelect`, `FixChatAt`, `NoHourly`, `NoSerialDisplay`,
`NoGravityAds`, `NoGravityLogo`, `CustomMissingLauncherMsg`.

Never re-add: `GRFsFromIni`, `EnableDnsSupport` (AV this EXE). `UseOldLogin`
not needed (and made runs unstable). GG/HShield/CDefender skip harmlessly.

## Done criteria (unchanged from HANDOFF.md)

1. Login `admin`/`admin1` → character select, no AV
2. Create/select char → enter map
3. Dump no longer shows the agency/`127.0.0.1:6900` null-deref
4. This file updated with the final result
