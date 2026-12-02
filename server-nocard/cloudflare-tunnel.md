# Cloudflare Tunnel — remote access to your home n8n (free, no card)

**What it does:** gives your n8n on your home computer a public `https://...` address so
you can open it from your phone or anywhere else — without opening any port on your
router and without a domain name.

**Cost: $0. No Cloudflare account, no credit card, no domain** — for the Quick Tunnel
below. (A permanent address needs a domain, which costs money — see "The honest limit".)

**How it works:** a small program (`cloudflared`) makes an outbound-only connection from
your computer to Cloudflare. Traffic comes back down that connection. Nothing inbound
ever touches your router.

---

## Option A — Quick Tunnel (recommended: $0, 1 minute)

This is already wired into `docker-compose.yml` as the `cloudflared` service.

1. Start n8n first (README Step 5), then start the tunnel:

```powershell
cd C:\plg-n8n
docker compose --profile tunnel up -d
```

2. Read the public URL it was given:

```powershell
docker compose logs cloudflared
```

Look for a line like:

```
https://some-random-words.trycloudflare.com
```

3. Open that URL on your phone or any browser. Log in with the same n8n owner account
   from README Step 6.

4. To stop the tunnel (n8n keeps running locally):

```powershell
docker compose --profile tunnel down
```

### Rules for the Quick Tunnel

- **The URL changes every time the tunnel restarts.** Bookmarking it does not work
  long-term. Each time you start the tunnel, read the new URL from the logs.
- **It is public.** Anyone who has the URL can reach the n8n login page — but they still
  need your owner-account password to get in. Never share the URL, and keep the owner
  password strong.
- **No uptime promise.** Cloudflare says Quick Tunnels are for testing and development.
  In practice they work fine for your own access; they are not a production address.

## Option B — Named Tunnel (permanent address, needs a domain — NOT $0)

A Named Tunnel gives you one address that never changes (for example
`n8n.yourdomain.com`). It needs:

1. A free Cloudflare account (no card).
2. A domain name whose nameservers point at Cloudflare. A domain costs roughly
   $10/year — **this is the one thing in this whole setup that costs money**, which is
   why it is NOT the recommended route under the no-money-up-front rule.

If Karim later buys a domain, the steps are: create the tunnel in the Cloudflare
dashboard (Zero Trust → Networks → Tunnels → Create), copy the tunnel token, add it to
the compose file as a `cloudflared` service with `command: tunnel --no-autoupdate run`,
set `WEBHOOK_URL` in `.env` to the permanent address and `N8N_PROTOCOL=https`, and
restart. Ask Lux to write that change when the time comes — do not guess at it.

## The honest limit — webhooks (Payhip)

Workflow #5 (`plg-payhip-sale-ledger-welcome`) receives Payhip sale events at a webhook
address. Payhip needs a **stable** address to send sales to. A Quick Tunnel address is
**not stable** — it changes on every restart, so Payhip would be sending sales to a dead
address after the next restart.

That means, on this route:

- **Your own access from your phone: works** (Quick Tunnel, read the new URL each time).
- **Scheduled workflows (daily drafts, weekly report): work** while the computer is on —
  they do not need any public address at all.
- **Payhip webhook (automatic sale → ledger): does NOT work reliably** until there is a
  stable address — i.e. a domain + Named Tunnel, or a real always-on server later.
  Until then, sales are entered in the ledger by hand (or the workflow is run manually
  with the sale details pasted in).

This is stated plainly so nobody is surprised later. The workflows that matter most
right now (daily drafts, video production, promotion, scheduling approval, weekly report)
do not need a webhook and work fully on this route.
