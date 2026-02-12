# 📦 Raspberry Pi Production Web Server (Nginx + Gunicorn + Flask)

## 🚀 Project Overview

This project demonstrates how to deploy a production-style Python web application on a **Raspberry Pi 4B (8GB)** using:

* Nginx (Frontend Reverse Proxy)
* Gunicorn (WSGI Application Server)
* Flask (Backend Framework)
* systemd (Process Manager)
* UFW (Firewall)
* Linux networking principles

The goal was to simulate real-world DevOps architecture on edge hardware.

---

# 🏗 Final Architecture

```
Client (Browser)
        ↓
Nginx (Port 80)
        ↓
Gunicorn (127.0.0.1:5000)
        ↓
Flask Application
```

---

# 🧠 Core Concepts Learned

---

## 1️⃣ Reverse Proxy Concept

### What is a Reverse Proxy?

A reverse proxy sits between clients and backend services.

Instead of the client talking directly to the backend app, it talks to Nginx, which forwards requests internally.

### Why Use It?

* Security (backend port hidden)
* Load balancing
* SSL termination
* Performance optimization
* Centralized routing

### What We Did

Replaced this in Nginx:

```nginx
location / {
    try_files $uri $uri/ =404;
}
```

With:

```nginx
location / {
    proxy_pass http://127.0.0.1:5000;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
}
```

Now Nginx forwards traffic internally to Gunicorn.

---

## 2️⃣ Nginx as Frontend Server

Nginx handles:

* Port 80 traffic
* Client HTTP requests
* Reverse proxy routing
* Static content (if needed)

### Why Not Expose Flask Directly?

Flask development server:

* Not optimized for production
* Single-threaded
* No security hardening
* No proper request management

Nginx is optimized C-based high-performance server software.

---

## 3️⃣ Gunicorn as WSGI Server

Flask is a WSGI app.
Gunicorn acts as the production-grade WSGI server.

We installed:

```bash
pip install gunicorn
```

Started with:

```bash
gunicorn --bind 127.0.0.1:5000 app:app
```

### Why Gunicorn?

* Multi-worker support
* Production safe
* Handles concurrency
* Integrates with systemd
* Industry standard

---

## 4️⃣ systemd Services (Production Process Management)

Running Gunicorn manually is not production-ready.

We created:

```
/etc/systemd/system/webapp.service
```

Service file:

```
[Unit]
Description=Gunicorn instance to serve Flask webapp
After=network.target

[Service]
User=pi
Group=www-data
WorkingDirectory=/home/pi/webapp
Environment="PATH=/home/pi/webapp/venv/bin"
ExecStart=/home/pi/webapp/venv/bin/gunicorn --workers 2 --bind 127.0.0.1:5000 app:app

[Install]
WantedBy=multi-user.target
```

Then:

```bash
sudo systemctl daemon-reload
sudo systemctl start webapp
sudo systemctl enable webapp
```

### Why This Matters

* Auto-start on boot
* Runs in background
* Crash recovery
* Production process supervision

This is how real servers run applications.

---

## 5️⃣ Port Isolation (Security Layer)

Gunicorn binds to:

```
127.0.0.1:5000
```

Not:

```
0.0.0.0:5000
```

This means:

* Only local machine (Nginx) can access it
* It is NOT exposed to the network
* Clients cannot directly hit port 5000

This is internal-only service architecture.

Security by design.

---

## 6️⃣ Firewall Configuration (UFW)

Enabled firewall:

```bash
sudo ufw enable
```

Allowed only:

```bash
sudo ufw allow 22/tcp
sudo ufw allow 'Nginx Full'
```

Blocked everything else by default.

Result:

* Only SSH
* Only HTTP/HTTPS
* No accidental open services

This prevents lateral attacks.

---

## 7️⃣ Linux Service Management

Used:

```bash
systemctl status webapp
systemctl restart nginx
ss -tulnp
```

Learned:

* How to inspect running services
* How to check listening ports
* How to manage service lifecycle
* How to debug startup failures

This is real Linux system administration.

---

# ⚠ Issues Faced & How They Were Resolved

---

### Issue 1: Port 5000 Not Accessible

Cause:
Gunicorn was not running.

Resolution:
Created systemd service to manage Gunicorn.

---

### Issue 2: Nginx Showing Default Page

Cause:
Default `try_files` config was still active.

Resolution:
Replaced `location /` block with proxy configuration.

---

### Issue 3: Backend Stopping After Ctrl+C

Cause:
Manual Gunicorn execution tied to terminal session.

Resolution:
Moved to systemd-managed background service.

---

### Issue 4: Security Risk — Exposing 0.0.0.0

Initially tested:

```
--bind 0.0.0.0:5000
```

Fixed by binding to:

```
127.0.0.1:5000
```

Now backend is internal-only.

---

# 🔐 Security Improvements Implemented

* SSH key authentication
* Disabled password login
* Disabled root login
* Firewall enabled
* Internal-only backend port

---

# 🧱 DevOps-Level Skills Gained

* Reverse proxy architecture
* Process supervision
* Linux networking
* Service hardening
* Infrastructure layering
* Separation of concerns
* Edge deployment principles

---

# 📌 Future Improvements

* HTTPS (TLS)
* Docker containerization
* CI/CD pipeline
* PostgreSQL integration
* Logging & monitoring
* Multi-service deployment

---

# 🎯 Final Outcome

A Raspberry Pi running a production-style web stack:

* Stable
* Secure
* Auto-starting
* Network-isolated
* Reverse-proxied
* Firewall-protected

This project demonstrates practical DevOps fundamentals using low-cost edge hardware.
