> [!CAUTION]
> **LEGACY GUIDE — DO NOT FOLLOW THESE COMMANDS AS-IS.** This original walkthrough uses `n8n:latest`, sets the wrong timezone (`Asia/Kolkata`), and does not generate/manage an explicit encryption key. Use the safer pinned bootstrap in [SAFE-DEPLOYMENT.md](SAFE-DEPLOYMENT.md) and [cloud-init.yaml](cloud-init.yaml) instead. The editor is kept private on localhost until HTTPS/private access is configured.

# Self-Hosting n8n on Oracle Cloud Free Tier

**Docker + Nginx + HTTPS + Free Domain**

This guide walks through deploying **n8n** on an Oracle Cloud Free Tier instance using Docker, securing it with Nginx and HTTPS, and exposing it via a custom domain.

---

## Prerequisites

* Oracle Cloud Free Tier VM (Ubuntu)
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

## 5. Prepare n8n Data Directory

```bash
sudo mkdir -p /opt/n8n/data
sudo chown -R 1000:1000 /opt/n8n
sudo chmod -R 755 /opt/n8n
ls -ld /opt/n8n /opt/n8n/data
```

Permissions should match exactly.

---

## 6. Link Domain to Instance

Point your domain’s **A record** to the instance public IP.

Verify DNS:

```bash
nslookup <your-domain-name>
```

---

## 7. Run n8n Docker Container

```bash
docker run -d \
  --name n8n \
  --restart unless-stopped \
  -p 127.0.0.1:5678:5678 \
  -e N8N_HOST=<your-domain-name> \
  -e N8N_PORT=5678 \
  -e N8N_PROTOCOL=http \
  -e WEBHOOK_URL=https://<your-domain-name>/ \
  -e GENERIC_TIMEZONE=Asia/Kolkata \
  -e NODE_ENV=production \
  -e N8N_DIAGNOSTICS_ENABLED=false \
  -e N8N_VERSION_NOTIFICATIONS_ENABLED=false \
  -e EXECUTIONS_DATA_PRUNE=true \
  -e EXECUTIONS_DATA_MAX_AGE=168 \
  -v /opt/n8n/data:/home/node/.n8n \
  n8nio/n8n:latest
```

Wait ~20 seconds (on small instances), then verify:

```bash
docker ps
curl http://127.0.0.1:5678
```

---

## 8. Install and Configure Nginx

```bash
sudo apt install nginx -y
sudo systemctl enable nginx
sudo systemctl start nginx
sudo systemctl status nginx
```

### Firewall Rules

```bash
sudo ufw allow 'Nginx Full'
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
* Regularly back up `/opt/n8n/data`
* Monitor memory usage on small instances

---

## Reference

This repository accompanies a full step-by-step video walkthrough explaining the setup and reasoning behind each step.
