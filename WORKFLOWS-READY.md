# Importable PLG n8n workflows

These exports are prepared for the PLG n8n installation branch. They are intentionally **inactive and draft-only**.

## Included
1. `workflows/plg-daily-faceless-content-drafts.json` — runs at 9:00 AM America/Chicago and can also be run manually. It produces one faceless-video script, caption, topic and hashtags. It does not publish.
2. `workflows/plg-product-promotion-drafts.json` — manual product promotion draft builder. Replace the sample product fields inside the Set node before running. It flags unverified fields and does not publish.

## Safety
- Neither workflow sends email, posts to social media, changes product listings, charges money, or accesses customer data.
- Both are exported inactive. Keep them inactive until imported and reviewed.
- Never paste API keys, passwords, OAuth tokens, or encryption keys into workflow JSON or GitHub.
- Verify product file, checkout URL, current price, claims, rights, and affiliate disclosures before publishing.
- Faith-related content must be checked against reliable Qur'an and authentic Hadith sources before publication.

## Import
In the n8n editor, use **Workflows → Import from File** and select each JSON export. Review nodes and timezone, then save inactive. Credentials and social platform connections are intentionally not included.

## Current limitation
These are ready-to-import workflow files, not evidence of a running n8n server. Server creation still requires owner-authorized cloud provisioning. The bootstrap in this branch keeps the editor bound to localhost until private/HTTPS access is configured.
