# UpdateMyWildcardSSL

Fix for existing **AdminBolt** panel installations affected by an expired wildcard SSL certificate.

This script downloads renewed wildcard certificate files from GitHub and reloads the services that use them.

## What it does

1. Downloads `ca.pem`, `cert.pem`, `fullchain.pem`, and `privkey.pem` from [GitHub](https://github.com/AdminBolt/UpdateMyWildcardSSL) into `/etc/ssl/bolt/`
2. Reloads `bolt-nginx`, `dovecot`, `postfix`, and `rspamd`
3. Restarts `vsftpd` (does not support reload)

## Usage

Run on the server as root. No clone required:

```bash
curl -fsSL https://raw.githubusercontent.com/AdminBolt/UpdateMyWildcardSSL/refs/heads/main/update-ssl.sh | sudo bash
```

Or, if you already have this repo:

```bash
sudo ./update-ssl.sh
```

## Requirements

- Existing AdminBolt installation
- Root access
- `curl`
- Outbound HTTPS access to `raw.githubusercontent.com`
