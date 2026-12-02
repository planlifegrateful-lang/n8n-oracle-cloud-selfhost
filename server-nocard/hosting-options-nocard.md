# Hosting options for n8n — $0, no credit card (researched Dec 2, 2026)

**The question:** where can n8n actually run with $0 spent and no credit card anywhere?

**The short answer:** only on Karim's own computer. Every free hosted option either
wants a card now, sleeps (so scheduled workflows never fire), or wipes n8n's data on
restart. This file shows the work so nobody has to re-research it — or re-offer a dead
option.

**What n8n needs to be a real server:** (a) it stays running so scheduled workflows fire,
(b) its data (workflows, credentials, encryption key) survives restarts, (c) enough
memory — n8n's own guidance is 320 MB–2 GB for the app, idle around 100 MB; the full
official Docker Compose stack (Postgres + task runner) asks for 4 GB / 2 vCPU, but the
light single-container SQLite setup in this folder is fine on a normal home computer.

---

## Comparison

| Option | Card? | RAM / CPU | Sleeps? | Data survives restart? | n8n verdict |
|---|---|---|---|---|---|
| **Own computer + Docker Desktop (RECOMMENDED)** | **No** | Your computer's (needs ~2 GB free) | Only when the computer is off/asleep | **Yes** — Docker named volume | **The only genuine $0/no-card server.** Runs schedules while the PC is on. |
| Own computer + Cloudflare Quick Tunnel (remote access add-on) | **No** | — | Tunnel URL dies on restart | n/a | Phone access works; URL changes each restart — NOT a stable webhook address. |
| Oracle Cloud Always Free | **Yes — $5 + card** | 1 vCPU / 1 GB (Ampere up to 4 vCPU / 24 GB) | No (always-on if capacity available) | Yes | **REJECTED by Karim Dec 2** — wants $5 and a credit card. Do not re-offer. |
| Koyeb free tier | **Yes — card + $29 hold** (since Feb 2026) | 512 MB / 0.1 vCPU | Yes — scales to zero after 1 h idle | **No** — no volumes on free tier | OUT — card required, sleeps, data lost. |
| Hugging Face Spaces (free CPU) | No | 2 vCPU / 16 GB | Yes — pauses after 48 h idle | **No** — disk is ephemeral, wiped on restart/stop | OUT — data lost, sleeps; Docker SDK reported paid for new Spaces ~Jul 2026 (unconfirmed, conflicting reports). |
| Replit (free) | No | ~0.25–0.5 vCPU / ~1 GB | Yes — 15 min idle; published app goes offline after 30 days | Repl files persist, but the deployment expires | OUT — free Starter closed to new accounts Nov 2026 (3-day Core trial instead); no Docker; always-on is $15/mo Reserved VM. |
| Render free tier | No | 512 MB / 0.1 vCPU | Yes — spins down after 15 min idle | **No** — ephemeral disk; free services cannot attach a persistent disk | NOT a real server — data lost on every spin-down; schedules never fire while asleep. (Pairing with free Neon Postgres would save the data, but the sleep problem stays.) |
| Fly.io | **Yes** | — | — | Yes (volumes) | OUT — free tier ended Oct 2024; card required. |
| Railway | **Yes** | — | — | Yes | OUT — $5 trial requires a card. |
| AWS / GCP / Azure free tiers | **Yes** | Varies | No | Yes | OUT — all require a card. |

---

## Per-option detail (with sources, checked Dec 2, 2026)

### RECOMMENDED — Own computer + Docker Desktop

- **Card:** none. Docker Desktop is free for personal use.
- **Resources:** whatever the computer has. n8n (SQLite, single container) is happy with
  2 GB free RAM; the 6 PLG workflows are light draft-only workflows.
- **Sleep:** n8n runs while the computer is on and Docker Desktop is running. Windows
  sleep pauses it — set Sleep to Never while plugged in, or leave the machine on.
- **Persistence:** yes — the `plg_n8n_data` Docker named volume survives restarts,
  upgrades, and reboots. Backed up by `backup-n8n.bat`.
- **Remote access:** Cloudflare Quick Tunnel (free, no account, no card) gives a public
  `https://...trycloudflare.com` URL. It changes on every restart — fine for Karim's
  own phone access, not a stable Payhip webhook address. A stable address needs a domain
  (~$10/year) + Named Tunnel — see `cloudflare-tunnel.md`.
- **Verdict:** the only option that is $0, no card, persistent, and runs schedules.

### Oracle Cloud Always Free — REJECTED

- **Card:** yes. Oracle requires a card and a $5 verification charge (refunded) to open
  the account. **Karim rejected this Dec 2, 2026: "I dont want oracle they want 5.00
  and credit card."** Do not re-offer Oracle.
- The previous deployment instructions (`../oracle-free-tier-deploy.md`) are kept for
  reference only and are NOT the plan.

### Koyeb free tier — OUT (card + no persistence + sleeps)

- **Card:** yes since Feb 2026 — a credit card is required, verified with a $29
  pre-authorisation hold (cancelled immediately, can take 7–21 days to leave a
  statement). Older articles saying "no card" are out of date.
- **Resources:** 1 free web service per organisation, 512 MB RAM, 0.1 vCPU, 2 GB SSD.
- **Sleep:** scales to zero after 1 hour without traffic; wakes in 1–5 seconds on the
  next request. Scheduled workflows do not wake it.
- **Persistence:** no — volumes cannot be attached to a Free Instance. n8n's workflows
  and credentials would be lost on restart.
- Sources: https://freetier.wiki/services/koyeb/ (checked 23 Nov 2026);
  https://snapdeploy.dev/state-of-free-hosting (verified 26–28 Sep 2026);
  https://snapdeploy.dev/blog/koyeb-vs-free-container-tier

### Hugging Face Spaces (free CPU) — OUT (data lost + sleeps)

- **Card:** no.
- **Resources:** 2 vCPU, 16 GB RAM, 50 GB disk — generous on paper.
- **Sleep:** free `cpu-basic` Spaces pause automatically after 48 hours of inactivity.
- **Persistence:** no. "Every Space comes with a small amount of disk storage. This disk
  space is ephemeral, meaning its content will be lost if your Space restarts or is
  stopped." Storage Buckets (object storage, not a block device) are the supported
  persistence path — n8n's SQLite database file needs a real filesystem, which a bucket
  is not. (Whether buckets are free or paid is reported both ways; unresolved.)
- **Extra flag:** as of ~July 2026, Hugging Face was reported to have marked the Docker
  SDK a paid feature for new Spaces — reported on HF's own forums, described as
  possibly temporary. UNVERIFIED either way; do not build on it.
- Sources: https://huggingface.co/blog/hal9/where-a-hugging-face-spaces-files-go-on-restart-an ;
  https://github.com/oruwe/synthetic.api/blob/HEAD/deploy/huggingface/SETUP.md

### Replit — OUT (free tier closed to new accounts + sleeps + expires)

- **Card:** no for sign-up.
- **Free tier:** the Starter plan is no longer available to new accounts as of November
  2026 — new accounts get a 3-day Core trial instead. Accounts already on Starter keep
  one free published app, and its link goes down automatically after 30 days.
- **Sleep:** Autoscale deployments scale to zero after 15 minutes of inactivity.
  Always-on ("Reserved VM") starts at $15/month.
- **Docker:** not supported — n8n would have to run via npm, not the supported image.
- Sources: https://bot-hosting.net/blog/replit-alternative-discord-bot-hosting
  (Replit pages re-checked 30 Nov 2026);
  https://www.altftool.com/lookouts/free-domain-hosting/cloud/replit

### Render free tier — NOT a real server (data lost + sleeps)

- **Card:** no — genuinely no card required.
- **Resources:** 512 MB RAM, 0.1 CPU, 750 free instance-hours/month.
- **Sleep:** spins down after 15 minutes without inbound traffic; 30–60 second cold start.
- **Persistence:** no. Render's own docs: free web services have an ephemeral filesystem
  — "any changes to your web service's filesystem (uploaded images, local SQLite
  databases, etc.) are lost every time the service redeploys, restarts, or spins down",
  and free services cannot attach a persistent disk. n8n's entire state would be wiped
  on every spin-down.
- **Partial fix that does not fix it:** pairing Render with a free Neon Postgres
  database (no card) would persist the data — but the service still sleeps, so the
  daily 9 AM and weekly scheduled workflows would never fire. A sleeping automation
  server is not an automation server.
- Source: https://render.com/docs/free (Render's own docs)

### Fly.io / Railway / AWS / GCP / Azure — OUT (card)

- Fly.io: free allowances ended October 2024; a card is required.
- Railway: the $5 trial requires a card.
- AWS, Google Cloud, Azure: all require a card for their free tiers.
- (Reported in https://snapdeploy.dev/state-of-free-hosting and
  https://github.com/faiyajjarif/cha-ghor/blob/HEAD/extras/guides/DEPLOY.md ; no
  separate check run — these were already out on the card rule alone.)

### n8n resource notes (for the RAM column)

- n8n's own guidance: 320 MB–2 GB of RAM for the application; idle around 100 MB.
- The full official Docker Compose stack (Postgres + task runner + AI sandbox) asks for
  4 GB RAM / 2 vCPU. The setup in this folder is the light single-container SQLite
  path, which is what the PR #1 bootstrap used and what fits a home computer.
- Sources: https://serverserv.com/guide-n8n-system-requirements ;
  https://scriptxeno.github.io/posts/how-to-self-host-n8n-installation-guide/

---

## What would change the answer

- **A domain (~$10/year):** stable webhook address via Cloudflare Named Tunnel, so the
  Payhip sale webhook works. Still $0 for the server itself.
- **A cheap always-on VPS later (his call, not now):** the same `docker-compose.yml`
  runs unchanged on any Linux box with Docker — the package is portable by design.
- **Free-tier rules change constantly.** This file is a Dec 2, 2026 snapshot. Re-check
  any hosted option before using it; do not assume a 2025-era "no card" article is
  still true (Koyeb is the proof).
