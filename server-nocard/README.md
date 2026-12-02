# PLG n8n server — no card, no cloud, on your own computer

**What this is:** n8n (the automation engine for the PLG workflows) running on your own
computer with Docker. **Cost: $0. No credit card. No cloud account. No domain needed.**

**What it is NOT:** it is not a datacenter server. It only runs while your computer is on
and awake. If the computer is off or asleep, scheduled workflows do not run. That is the
honest trade for $0 with no card — every free hosted option sleeps, wipes your data, or
wants a card (see `hosting-options-nocard.md` for the full comparison).

**What you need:** a Windows computer (these steps are written for Windows; Mac notes at
the end) with at least 4 GB of RAM free, about 2 GB of disk space, and an internet
connection for the one-time downloads.

---

## Step 1 — Install Docker Desktop (one time, ~10 minutes)

1. Go to **https://www.docker.com/products/docker-desktop/** and download Docker Desktop
   for Windows.
2. Run the installer. Accept the defaults. When it asks, let it install the WSL 2
   components it needs — it does this itself.
3. Restart the computer if the installer asks.
4. Open Docker Desktop from the Start menu. Wait until the bottom-left corner says
   **"Engine running"** (green). If it says it is still starting, wait — do not continue
   until it is green.
5. If Docker Desktop asks you to sign in or create a Docker account: you can press
   **"Skip" / "Continue without signing in"**. No account is needed for this.

## Step 2 — Get these files onto your computer

Copy this whole folder (`server-nocard`) somewhere easy to find, for example:

```
C:\plg-n8n\
```

It must contain: `docker-compose.yml`, `.env.example`, `README.md`,
`cloudflare-tunnel.md`, `deploy-checklist-nocard.md`, `backup-n8n.bat`.

## Step 3 — Create your encryption key (one time, 1 minute)

The encryption key locks your saved passwords inside n8n. Generate it once, keep it safe,
never change it afterwards.

1. Press the Windows key, type **PowerShell**, open it.
2. Paste this command and press Enter:

```powershell
[Convert]::ToHexString((1..32 | ForEach-Object { Get-Random -Maximum 256 }))
```

3. It prints a long line of letters and numbers (64 characters). Copy it.

## Step 4 — Create the `.env` file (one time, 2 minutes)

1. In the `C:\plg-n8n` folder, copy `.env.example` and rename the copy to `.env`
   (just `.env` — nothing before the dot).
2. Open `.env` in Notepad.
3. Replace `PASTE_YOUR_GENERATED_64_CHARACTER_HEX_KEY_HERE` with the key from Step 3.
4. Leave everything else as it is. Save and close.

## Step 5 — Start n8n (1 minute)

1. In PowerShell, go to the folder:

```powershell
cd C:\plg-n8n
```

2. Start it:

```powershell
docker compose up -d
```

3. Wait about 30 seconds. Check it is running:

```powershell
docker compose ps
```

You should see `plg-n8n` with status **Up**. If it says anything else, see
"Troubleshooting" below.

## Step 6 — Create your owner account (first run only)

1. Open your browser and go to **http://localhost:5678**
2. n8n shows a setup screen. Create the owner account (your email + a password you will
   remember). This account is the login for n8n — there is no separate "basic auth"
   login in n8n 2.x; the owner account IS the login.
3. On the "what will you use n8n for" screen, pick anything or skip — it does not matter.

**Security note:** n8n only listens on your own computer (`127.0.0.1`). Nobody on the
internet can reach it. It only becomes reachable outside when you deliberately start the
tunnel (Step 8). Never forward port 5678 on your router.

## Step 7 — Import the 6 workflows (5 minutes)

The workflows live in `../workflows/` (next to this folder):

1. `plg-daily-faceless-content-drafts.json` — daily 9 AM content drafts
2. `plg-faceless-video-production-drafts.json` — video production drafts
3. `plg-product-promotion-drafts.json` — product promotion drafts
4. `plg-social-scheduling-approval.json` — social scheduling + approval pack
5. `plg-payhip-sale-ledger-welcome.json` — Payhip sale → ledger + welcome draft
6. `plg-weekly-performance-report.json` — weekly performance report

For each file, in n8n: **Workflows → (three dots) → Import from File** → pick the file →
**Import**. All 6 import **inactive** — that is correct. Do NOT activate any of them yet.

Then verify: **Workflows** in the left menu should list all 6. Click workflow #1 and press
**"Execute workflow"** once — it should finish and show a draft output. That proves n8n
works. It does not publish anything.

**Credentials come later, one at a time, inside n8n:** Google Sheets (for the Payhip
ledger, workflow #5) and anything else get connected in n8n's Credentials screen, when
Karim approves each one. No credentials are in these files.

## Step 8 — Remote access from your phone (optional, Cloudflare Tunnel)

See **`cloudflare-tunnel.md`** for the full steps. Short version: run

```powershell
docker compose --profile tunnel up -d
```

then read the public `https://...trycloudflare.com` URL from
`docker compose logs cloudflared` and open it on your phone. Log in with the same owner
account. **The URL changes every time the tunnel restarts** — it is for your own access,
not a stable address for Payhip webhooks (that needs a domain, which costs money — see
the tunnel doc).

## Step 9 — Back up (do this weekly, and before any change)

Double-click **`backup-n8n.bat`** in the folder. It saves a dated backup file into
`C:\plg-n8n\backups\`. Keep a copy of the newest backup somewhere else (USB stick, Drive).
To restore: stop n8n, unpack the backup into the volume — ask Lux for the exact commands
rather than guessing.

---

## Everyday use

| To do this | Command / action |
|---|---|
| Start n8n | `docker compose up -d` (in `C:\plg-n8n`) |
| Stop n8n | `docker compose down` |
| See if it is running | `docker compose ps` |
| See the logs | `docker compose logs n8n` |
| Open n8n | http://localhost:5678 |
| Update n8n later | Edit the version number in `docker-compose.yml` after checking the release notes, then `docker compose pull` + `docker compose up -d` |
| Back up | Double-click `backup-n8n.bat` |

**Computer asleep = n8n asleep.** Scheduled workflows (daily 9 AM drafts, weekly report)
only run while the computer is on and Docker Desktop is running. If you want them to run
overnight, leave the computer on and plugged in, and set Windows not to sleep
(Settings → System → Power → Sleep: Never while plugged in).

## Troubleshooting

- **Docker Desktop says "Engine starting" forever:** restart the computer, open Docker
  Desktop again, wait for green. If it still fails, Docker needs WSL 2 — the installer
  normally handles this; the Docker docs page "Troubleshoot" covers it.
- **`docker compose up -d` says "port is already allocated":** something else is using
  port 5678. Stop the other program, or ask Lux.
- **n8n page does not load:** check `docker compose ps` — the container must say **Up**.
  If it says **Restarting**, run `docker compose logs n8n` and send Lux the last lines.
- **"Invalid encryption key" or credentials look broken after a change:** the key in
  `.env` was changed after first run. Put the ORIGINAL key back. If it is lost, saved
  credentials cannot be recovered — workflows survive, credentials must be re-entered.
- **Workflows are missing after a restart:** the named volume `plg_n8n_data` holds them.
  If the volume was deleted, restore from the latest backup in `backups/`.

## Mac notes

Same steps, with two differences: install Docker Desktop for Mac from the same Docker
page, and use a terminal instead of PowerShell. Generate the key with
`openssl rand -hex 32`. Use `backup-n8n.sh` instead of the `.bat` file.
