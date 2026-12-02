# Deploy checklist — PLG n8n on your own computer (no card)

Tick each step off in order. Do not skip ahead — Step 3's key must exist before Step 5
starts n8n.

## Before you start

- [ ] Computer: Windows, at least 4 GB RAM free, ~2 GB disk free, internet connected.
- [ ] This folder (`server-nocard`) copied to the computer, e.g. `C:\plg-n8n\`.
- [ ] The 6 workflow files are in `../workflows/` next to this folder.

## Setup

- [ ] **1. Install Docker Desktop** from https://www.docker.com/products/docker-desktop/
      (Windows). Restart if asked. Open it and wait for "Engine running" (green,
      bottom-left). No Docker account needed — skip sign-in if offered.
- [ ] **2. Generate the encryption key** in PowerShell:
      `[Convert]::ToHexString((1..32 | ForEach-Object { Get-Random -Maximum 256 }))`
      Copy the 64-character output. Keep it somewhere safe (password manager).
- [ ] **3. Create `.env`**: copy `.env.example` to `.env` in the folder, open in Notepad,
      replace `PASTE_YOUR_GENERATED_64_CHARACTER_HEX_KEY_HERE` with the key. Save.
- [ ] **4. Start n8n**: in PowerShell, `cd C:\plg-n8n`, then `docker compose up -d`.
      Wait 30 seconds.
- [ ] **5. Confirm it is running**: `docker compose ps` — `plg-n8n` must say **Up**.
- [ ] **6. Open http://localhost:5678** and create the owner account (email + password).
      This is the n8n login from now on.
- [ ] **7. Import the 6 workflows** (Workflows → three dots → Import from File), one
      file each, from `../workflows/`. Confirm all 6 are listed and all 6 show
      **Inactive**.
- [ ] **8. Test one workflow**: open `plg-daily-faceless-content-drafts`, press
      **Execute workflow**. It should finish and show a draft output. Nothing is
      published by this test.

## Verification — done means ALL of these are true

- [ ] http://localhost:5678 loads and the owner login works.
- [ ] The Workflows list shows all 6, all inactive.
- [ ] A manual run of workflow #1 completes with a draft output.
- [ ] `docker compose ps` shows `plg-n8n` Up.
- [ ] A backup file exists in `C:\plg-n8n\backups\` (see below).

## Remote access from your phone (optional)

- [ ] Start the tunnel: `docker compose --profile tunnel up -d`.
- [ ] Read the URL: `docker compose logs cloudflared` — look for
      `https://...trycloudflare.com`.
- [ ] Open that URL on your phone, log in with the owner account.
- [ ] Remember: the URL changes every tunnel restart. Read it fresh from the logs
      each time. Do NOT use it as the Payhip webhook address (see
      `cloudflare-tunnel.md` — it is not stable).

## Backup routine

- [ ] **Weekly, and before any change:** double-click `backup-n8n.bat` in the folder.
      It saves a dated file into `C:\plg-n8n\backups\`.
- [ ] **Keep a copy off the computer** (USB stick or Drive) of the newest backup.
- [ ] **Before upgrading n8n:** back up first, then edit the version tag in
      `docker-compose.yml`, then `docker compose pull` + `docker compose up -d`.
- [ ] **Never change the encryption key in `.env`** after first run. If it is lost,
      saved credentials cannot be recovered (workflows survive; credentials must be
      re-entered).

## When to activate workflows (NOT yet)

- [ ] Do NOT activate any workflow until Karim approves activation, one workflow at a
      time.
- [ ] Workflow #5 (Payhip sale) needs Google Sheets credentials connected first, and a
      stable webhook address (domain + Named Tunnel) before it can receive sales
      automatically. Until then it stays inactive.
- [ ] Workflow #1 (daily 9 AM drafts) is the first candidate to activate once n8n is
      running and Karim says go — it only drafts, it publishes nothing.

## If something goes wrong

- n8n page does not load → `docker compose ps` (must say Up) → `docker compose logs n8n`
  → send Lux the last lines.
- Port already in use → something else is on 5678; stop it or ask Lux.
- Docker Desktop will not start → restart the computer, open Docker Desktop again.
