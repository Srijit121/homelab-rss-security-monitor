# Homelab RSS Patch & Security Monitor

Lightweight RSS/Atom monitoring solution for:
- Windows patch intelligence
- Security advisories
- Known issues
- CVE monitoring
- Sysadmin outage discussions

Uses:
- Bash
- curl
- ntfy.sh
- cron
- RSS/Atom feeds

---

## Features

- RSS + Atom support
- Real-time mobile alerts
- Keyword filtering
- Duplicate prevention
- Logging
- Heartbeat monitoring
- Lightweight and self-hosted

---

## Monitored Sources

- Microsoft Security Update Guide
- AskWoody
- Windows Release Health
- Reddit r/sysadmin

---

## Requirements

Install dependencies:

```bash
sudo apt install curl libxml2-utils
```

---

## Setup

Clone repo:

```bash
git clone https://github.com/YOUR_USERNAME/homelab-rss-security-monitor.git
```

Go into folder:

```bash
cd homelab-rss-security-monitor
```

Make executable:

```bash
chmod +x patch-monitor.sh
```

Run manually:

```bash
bash patch-monitor.sh
```

---

## Cron Example

Run every 15 minutes:

```bash
*/15 * * * * /opt/homelab-monitor/patch-monitor.sh
```

---

## Notifications

Uses ntfy.sh for real-time mobile alerts.

Install app:
https://ntfy.sh

---

## License

MIT
