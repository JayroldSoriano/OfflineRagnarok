# Client setup — step by step

Gravity / kRO game files are copyrighted and are **not** included in this folder.  
Follow these steps once on the **host PC**, then share the finished `client\` folder with friends.

---

## Download links (get these first)

### 1) Full kRO client (game data)

| What | Link |
|------|------|
| Official kRO installer | http://rofull.gnjoy.com/RAG_SETUP_220120.exe |
| **Recommended: Akkarin full kRO pack (complete data)** | https://mega.nz/folder/jUsDgRxQ#ttLmLjPY9p9cfU5_ShWVCw |
| Alternate kRO mirror list | http://www.nickyzai.com/?p=kro |
| Ready full clients (community) | https://rathena.org/board/forum/99-client-releases/ |
| Client setup guide (translations + full clients) | https://llchrisll.github.io/ROTPDocs/guides/install/ |

> **Important:** `RAG_SETUP_220120.exe` alone is **not** a playable private-server client.  
> The stock `Ragexe.exe` from that installer also shows a blank **Error** dialog until the client is completed via **rsu** or replaced with a **full community pack** (Akkarin MEGA above).  
> Prefer the Akkarin pack; then drop in our patched `2021-11-03` EXE (`RO.exe` / `RagexeRE.exe`).

### 2) Keep kRO updated

| What | Link |
|------|------|
| RO Patcher Lite (rsu) | https://nn.ai4rei.net/dev/rsu/ |
| OpenSetup (graphics / window options) | https://nn.ai4rei.net/dev/opensetup/ |

Put `rsu-kro-rag-lite.exe` and `rsu-kro-renewal-lite.exe` in your client folder and run both until finished.

### 3) Ragexe matching this server (`PACKETVER 20211103`)

| What | Link |
|------|------|
| **2021-11-03 Ragexe download page** | http://nemo.herc.ws/downloads/2021-11-03_Ragexe_1635926200/ |
| Patch list for that client | http://nemo.herc.ws/clients/2021-11-03_Ragexe_1635926200/ |
| Community thread (data + hexed 2021-11-03) | https://rathena.org/board/forum/99-client-releases/ |

On the nemo.herc.ws page, use **Method 1** (Windows `.exe` downloader) if you do not want to install Python.

### 4) Client patcher (hex / diff the EXE)

| What | Link |
|------|------|
| **WARP** (recommended successor to NEMO) | https://github.com/Neo-Mind/WARP |
| NEMO (GitLab 4144 — zip) | https://gitlab.com/4144/Nemo/-/archive/master/Nemo-master.zip |
| NEMO (original GitHub) | https://github.com/MStr3am/NEMO |
| NEMO reports / client DB | http://nemo.herc.ws/ |

### 5) English translation (recommended)

| What | Link |
|------|------|
| ROenglishRE (Renewal English) | https://github.com/llchrisll/ROenglishRE |
| Install docs for that project | https://llchrisll.github.io/ROTPDocs/guides/install/ |
| Older English pack (zackdreaver) | https://github.com/zackdreaver/ROenglishRE |

### 6) Optional tools

| What | Link |
|------|------|
| GRF Editor | https://rathena.org/board/files/file/2766-grf-editor/ |
| rAthena connecting wiki | https://github.com/rathena/rathena/wiki/Connecting |
| rAthena Discord / board help | https://rathena.org/board/ |

**This folder:** `C:\Users\tobyroman\Desktop\RO_Offline\client\`

---

## Before you start checklist

- [ ] Full **kRO Renewal** client downloaded
- [ ] Client updated with **rsu** patchers
- [ ] **2021-11-03** ragexe downloaded
- [ ] **WARP** or **NEMO** downloaded
- [ ] (Optional) **ROenglishRE** translation downloaded

---

## Part A — Put the client files here

### Step 1 — Download the full client
1. Download the official installer: http://rofull.gnjoy.com/RAG_SETUP_220120.exe  
   **or** pick a full client from: https://rathena.org/board/forum/99-client-releases/  
   **or** use mirrors: http://www.nickyzai.com/?p=kro
2. Install / extract it somewhere temporary (example: `C:\kRO\`).

### Step 2 — Update the client
1. Download RO Patcher Lite: https://nn.ai4rei.net/dev/rsu/
2. Copy `rsu-kro-rag-lite.exe` and `rsu-kro-renewal-lite.exe` into the kRO folder.
3. Run both and wait until each finishes patching.
4. (Optional) Download OpenSetup: https://nn.ai4rei.net/dev/opensetup/

### Step 3 — Copy into RO Offline
Copy **everything** from that client into:

```
C:\Users\tobyroman\Desktop\RO_Offline\client\
```

You should see things like `data\`, `BGM\`, `.grf` files, and usually an original `.exe`.

### Step 4 — Add English files (recommended)
1. Download: https://github.com/llchrisll/ROenglishRE  
   (Code → Download ZIP, or clone with Git)
2. Follow: https://llchrisll.github.io/ROTPDocs/guides/install/
3. Copy the generated `data\` / `System\` (or `SystemEN\`) files into `client\`, overwriting when asked.
4. Keep this folder’s `clientinfo.xml` (or merge its contents into `data\clientinfo.xml`).

### Step 5 — Confirm clientinfo.xml
Confirm `clientinfo.xml` is in this folder (ships with RO Offline).  
If missing, run `START SERVER.bat` once from the parent folder — it recreates the file.  
Copy it to `client\data\clientinfo.xml` as well if your patch reads from `data\`.

---

## Part B — Patch the EXE (WARP / NEMO)

### Step 6 — Download the matching ragexe
1. Open: http://nemo.herc.ws/downloads/2021-11-03_Ragexe_1635926200/
2. Use Method 1 (Windows downloader) and save the ragexe.
3. Put the downloaded ragexe somewhere easy to find (example: Desktop).

### Step 7 — Download the patcher
Pick one:

- WARP: https://github.com/Neo-Mind/WARP → Code → Download ZIP → extract → run WARP
- NEMO zip: https://gitlab.com/4144/Nemo/-/archive/master/Nemo-master.zip

### Step 8 — Load the ragexe
In WARP/NEMO, browse to the **2021-11-03** ragexe and load it.

### Step 9 — Apply these diffs
(Names may vary slightly by patcher version. You can also click **Select Recommended**, then add the extras below.)

| # | Diff / option | Required? |
|---|---------------|-----------|
| 1 | Read Data Folder First | Yes |
| 2 | Read msgstringtable.txt | Yes |
| 3 | Load custom clientinfo.xml / Use Plaintext clientinfo | Yes |
| 4 | Disable Packet Encryption / Skip Packet Obfuscation (all 3 keys) | Yes |
| 5 | Remove Gravity Ads / Logo | Recommended |
| 6 | Restore Login Window (if using old login UI) | Recommended |
| 7 | @ Shortcut | Recommended |
| 8 | Enable 64k Hairstyles / Unlimited Cloth Colors | Optional |

Patch details for this client: http://nemo.herc.ws/clients/2021-11-03_Ragexe_1635926200/

### Step 10 — Save the patched EXE
Apply/Save and output a patched EXE into the client folder, for example:

```
client\RO.exe
```

### Step 11 — clientinfo.xml location
Our 2021-11-03 client is a **Sakray/RE build**: it reads
**`client\data\sclientinfo.xml`** through its virtual filesystem (the loose
`data\` file wins over the GRF copy only when the **Read Data Folder First**
patch is applied). The repo ships both:

- `client\data\sclientinfo.xml`  ← what the EXE actually reads
- `client\data\clientinfo.xml`   ← covers a RestoreClientInfo build

The root `client\clientinfo.xml` is kept for reference only — the client does
not read it. `Apply-LanIp.ps1` updates all three automatically.

---

## Part C — Start the server (host PC)

### Step 12
Open:

```
C:\Users\tobyroman\Desktop\RO_Offline\
```

### Step 13
Right‑click **`SETUP FIREWALL.bat`** → **Run as administrator** (only needed once).

### Step 14
Double‑click **`START SERVER.bat`**.

### Step 15
Wait until these windows are open and ready:

1. `login-server`
2. `char-server`
3. `map-server` (wait until maps finish loading)
4. `web-server` (optional but normal)

### Step 16
Note the LAN IP printed by the start script, for example:

```
LAN address for players: 192.168.254.112
```

`clientinfo.xml` is updated to that IP automatically.

---

## Part D — Log in on the host

### Step 17
Launch via **`client\LAUNCH_RO.bat`** (sets the working directory and passes the
`1sak1` launcher token).

> **Why the token:** 2010+ clients that were not patched with WARP's
> **Disable '1*1' arguments** (`No1and1Arg`) show a **blank Error dialog** and
> exit when started without a `1rag1`/`1sak1` argument — this was the root
> cause of the long-standing blank Error here (see `HANDOFF_RETURN.md`).
> A rebuilt EXE from `tools\REBUILD_CLIENT.bat` no longer needs the token,
> but the .bat is always the safe way to start.

### Step 18
Log in with the GM account:

| Username | Password |
|----------|----------|
| `admin`  | `admin1`  |

### Step 19
Create a character and enter the game.

### Step 20 (optional GM test)
In chat, try:

```
@commands
@go 0
```

If that works, your client and server match.

---

## Part E — Let friends join on your LAN

### Step 21
Make sure friends are on the **same Wi‑Fi / network** as you.

### Step 22
Copy your whole `client\` folder to their PC (USB, shared folder, etc.).

### Step 23
On their PC, open `clientinfo.xml` and check:

```xml
<address>192.168.254.112</address>
```

That number must be **your** host LAN IP from Step 16.  
If your IP changed, run `START SERVER.bat` again on the host, then re-copy the updated `clientinfo.xml`.

### Step 24
On the host, keep the server running (`START SERVER.bat`).

### Step 25
Friends launch the patched EXE and log in with either:

**Option A — auto register in the login screen**

| Username style | Meaning |
|----------------|---------|
| `bob_M` | creates male account `bob` |
| `bob_F` | creates female account `bob` |

Use any password they want.

**Option B — you create accounts for them on the host**

Open PowerShell in `RO_Offline` and run:

```powershell
.\Create-Account.ps1 -Username bob -Password secret
.\Create-Account.ps1 -Username gm2 -Password secret -GroupId 99
```

Then they log in with that username/password (no `_M` / `_F` suffix).

---

## Daily use (after first setup)

### Host
1. Double‑click `START SERVER.bat`
2. Wait for map-server to finish loading
3. Launch `client\RO.exe`
4. When done: double‑click `STOP SERVER.bat`

### Friends
1. Confirm host server is running
2. Launch their patched EXE
3. Log in

---

## Troubleshooting

| Problem | What to try |
|---------|-------------|
| Rejected from server / cannot connect | Host server running? Same Wi‑Fi? Firewall set up? IP in `clientinfo.xml` correct? |
| Failed to connect to server | Wrong packet version — re-download ragexe from http://nemo.herc.ws/downloads/2021-11-03_Ragexe_1635926200/ and re-diff |
| Black screen / missing files | Incomplete client — re-run rsu patchers from https://nn.ai4rei.net/dev/rsu/ |
| Wrong server / empty list | `clientinfo.xml` not being read — enable plaintext/custom clientinfo diff; place XML in expected path |
| Friends can open client but not join | Re-run `SETUP FIREWALL.bat` as Admin; confirm host IP |
| Korean text everywhere | Add ROenglishRE from https://github.com/llchrisll/ROenglishRE |

---

## Default accounts

| Account | Password | Notes |
|---------|----------|--------|
| `admin` | `admin1` | GM (group 99) — password must be **6+** characters |
| `name_M` | any | Auto-creates male account |
| `name_F` | any | Auto-creates female account |
