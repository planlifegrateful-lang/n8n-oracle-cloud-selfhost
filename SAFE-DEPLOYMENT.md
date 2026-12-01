# PLG n8n safe deployment — December 2026

This is a prepared bootstrap for the existing PLG n8n Oracle project. It does not create an Oracle account or cloud server; only the account owner can authorize cloud resources. It does not contain credentials.

## Current decisions
- Pin n8n to 2.49.6 (stable line reviewed 2026-12-01); do not use 3.0 beta for production.
- Set timezone to America/Chicago.
- Persist n8n data in a named Docker volume.
- Generate a unique encryption key on the server; never commit it.
- Restart the container after host reboot.
- Bind port 5678 to 127.0.0.1 only. Do not expose the editor directly to the public internet.
- Do not import the legacy Notion JSON as-is; it contains auto-publish behavior and placeholders.

## Simplest installation path
1. Create one eligible Ubuntu ARM compute instance within Oracle's Always Free limits.
2. In its Advanced options, paste the entire contents of `cloud-init.yaml` into the cloud-init/user-data field before creating the instance.
3. Wait for cloud-init to finish. It installs Docker Compose, generates the encryption key in `/opt/n8n/.env`, and starts the pinned n8n container.
4. The editor is intentionally private at first. Configure a real HTTPS hostname or private access tunnel before using it from a phone or connecting webhooks. Never open port 5678 to the internet.
5. Before production workflows: configure off-host encrypted backups, restore test, monitoring/alerts, and an error workflow.

## Important limitations
- Oracle Always Free capacity is not guaranteed and idle free instances can be reclaimed under Oracle's policy. This is not a guaranteed always-on service.
- No server has been created by this repository change. Oracle account sign-in, region/capacity selection, and instance authorization remain owner-only steps.
- Do not enable public posting, customer replies, product publishing, pricing, payments, or payout actions until each workflow has a human approval gate and has passed tests.
- Use provider-supported credentials/OAuth inside n8n; never paste secrets into GitHub, Notion, or chat.

## First verification after provisioning
On the instance, check:
- `cloud-init status --long`
- `docker compose -f /opt/n8n/docker-compose.yml ps`
- `docker logs --tail 100 n8n`
- Confirm the container is healthy and data volume exists.
- Confirm port 5678 is listening only on localhost.
