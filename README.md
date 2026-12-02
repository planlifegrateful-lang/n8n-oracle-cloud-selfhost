> [!CAUTION]
> **LEGACY GUIDE — DO NOT FOLLOW THESE COMMANDS AS-IS.** This original walkthrough uses `n8n:latest`, sets the wrong timezone (`Asia/Kolkata`), and does not generate/manage an explicit encryption key. Use the safer pinned bootstrap in [SAFE-DEPLOYMENT.md](SAFE-DEPLOYMENT.md) and [cloud-init.yaml](cloud-init.yaml) instead. The editor is kept private on localhost until HTTPS/private access is configured.

# Self-Hosting n8n on Oracle Cloud Free Tier

**Docker + Nginx + HTTPS + Free Domain**

This guide walks through deploying **n8n** on an Oracle Cloud Free Tier instance using Docker, securing it with Nginx and HTTPS, and exposing it via a custom domain.

---

## Prerequisites

* Oracle Cloud Free Tier VM (Ubuntu) — Always Free eligible shape: **VM.Standard.E2.1.Micro** (pick it at instance creation time; do not guess)
* Cloudflare Account
* SSH key access
* A domain name (free or paid)
* Basic Linux command-line familiarity

---

## 1. SSH Login

```bash
ssh -i "<private-key-file-path>" ubuntu@<INSTANCE_PUBLIC_IP>
```

---

## 2. Create Swap Memory

⚠️ *Required only for low-memory instances like `e2.1.micro`*

```bash
free -h
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
sudo sysctl vm.swappiness=10
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-swappiness.conf
free -h
```

---

## 3. Update System

```bash
sudo apt update && sudo apt upgrade -y
```

---

## 4. Install Docker

```bash
sudo apt install docker.io -y
sudo systemctl enable docker
sudo systemctl start docker
docker --version
```

---

## 5. Prepare n8n Data (named volume — no host directory)

No host data directory is needed. The named volume `plg_n8n_data` is created by Docker Compose.
Do NOT create `/opt/n8n/data` or set ownership/permissions on it. (If a host directory exists
from an earlier attempt, leave it alone — the container does not use it.) The backup routine
in Notes points at the named volume, not at a host directory.

---

## 6. Link Domain to Instance

Point your domain’s **A record** to the instance public IP.

Verify DNS:

```bash
nslookup <your-domain-name>
```

---

## 7. Start n8n with Compose (corrected — replaces the bare `docker run` command)

The bare run command is gone. One compose-based start closes the old inconsistencies at once:
protocol is `https`, timezone is `America/Chicago`, data lives in the named volume
`plg_n8n_data`, and the encryption key comes from the env file.

```bash
# 1. Copy the env template and fill it in
cp .env.example .env

# 2. In .env, set the host name and generate the encryption key ON THE SERVER:
#    openssl rand -hex 32
#    Put the output in N8N_ENCRYPTION_KEY. Never reuse a key from another install,
#    and never change it afterwards (changing it locks every saved credential).

# 3. Start with Compose
docker compose up -d
```

Wait ~20 seconds (on small instances), then verify:

```bash
docker ps            # plg-n8n must show as running
curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:5678/   # expect 200
```

### First login — create the owner account (auth)

On first login n8n asks you to create the **owner account**. That account is the authentication
mechanism in n8n 2.x — create it before doing anything else. Do NOT add basic-auth settings;
`N8N_BASIC_AUTH_*` variables are ignored in n8n 2.x.

---

## 7a. Open Ports 80/443 in the Cloud Security List (before Nginx)

The old guide only said to *remove* port 5678 (step 14) and only opened the ports on the host
itself. Neither reaches the cloud-level firewall. Before the Nginx/HTTPS steps, open ingress
for ports **80 and 443** on the instance's security list in the cloud console. Without this,
Nginx/HTTPS will appear to work locally and fail from the internet.

---

## 8. Install and Configure Nginx

```bash
sudo apt install nginx -y
sudo systemctl enable nginx
sudo systemctl start nginx
sudo systemctl status nginx
```

### Firewall Rules

Enable the firewall in the right order — allow SSH first so enabling it cannot lock you out:

```bash
sudo ufw allow ssh          # FIRST — so enabling the firewall cannot lock you out
sudo ufw enable
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw reload
```

---

## 9. Temporary HTTP Nginx Config (for SSL)

```bash
sudo nano /etc/nginx/sites-available/n8n
```

Paste:

```nginx
server {
    listen 80;
    server_name <your-domain-name>;

    location / {
        proxy_pass http://127.0.0.1:5678;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $remote_addr;
    }
}
```

Enable site:

```bash
sudo ln -s /etc/nginx/sites-available/n8n /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx
```

Test:

```bash
curl http://<your-domain-name>
```

---

## 10. Fix Common iptables Issues (if needed)

```bash
sudo iptables-save > ~/iptables-backup.txt

sudo iptables -I INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
sudo iptables -I INPUT -p tcp --dport 80 -j ACCEPT
sudo iptables -I INPUT -p tcp --dport 443 -j ACCEPT
sudo iptables -I INPUT -p tcp --dport 22 -j ACCEPT

sudo apt install iptables-persistent -y
sudo netfilter-persistent save
```

Recheck access:

```bash
curl http://<your-domain-name>
```

---

## 11. Install SSL (Let’s Encrypt)

```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d <your-domain-name>
```

---

## 12. Final HTTPS Nginx Configuration

```bash
sudo nano /etc/nginx/sites-available/n8n
```

Paste:

```nginx
server {
    listen 443 ssl http2;
    server_name <your-domain-name>;

    ssl_certificate /etc/letsencrypt/live/<your-domain-name>/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/<your-domain-name>/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:5678;
        proxy_http_version 1.1;

        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;

        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;

        proxy_read_timeout 3600;
    }
}

server {
    listen 80;
    server_name <your-domain-name>;
    return 301 https://$host$request_uri;
}
```

Reload:

```bash
sudo nginx -t
sudo systemctl reload nginx
```

---

## 13. Final Verification

```bash
curl -I https://<your-domain-name>
```

Expected:

```
HTTP/2 200
```

---

## 14. Security Hardening

* Remove port **5678** from Oracle Cloud Ingress Rules
* Enable proxy / SSL mode on Cloudflare (if used)
* Keep only ports **22, 80, 443** open

---

## 📺 Video Walkthrough

If you prefer a visual, step-by-step walkthrough of the same setup, you can follow along with the video version here:

➡️ **YouTube:** (https://youtu.be/WpnNMwCwXAU?si=JIcyOpx9OcNjr8R_)

The video follows the same flow and commands documented in this repository and may help clarify steps like:

* Oracle Free Tier instance setup
* Docker + n8n configuration
* Nginx reverse proxy
* HTTPS (Let’s Encrypt) and final verification

---

## Notes

* Oracle Free Tier resources are limited; avoid heavy workloads
* Back up on a schedule (a backup that has never been restore-tested is not a backup):
  * Weekly: back up the named volume `plg_n8n_data` plus the `.env` file to the Drive
    weekly-backup folder (`PlanLifeGrateful / Weekly-Backups / YYYY-MM-DD`).
  * Monthly restore test: restore the volume backup to a throwaway container and confirm
    n8n starts and the workflows list. Record the test date; a backup with no test date is
    treated as untested.
  * Before any upgrade: back up first, then upgrade, then verify the workflows still run.
* Monitor memory usage on small instances

---

## Reference

This repository accompanies a full step-by-step video walkthrough explaining the setup and reasoning behind each step.
