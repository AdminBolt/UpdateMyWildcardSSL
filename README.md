# UpdateMyWildcardSSL

Fix for existing **AdminBolt** panel installations affected by an expired wildcard SSL certificate.

This package deploys renewed wildcard certificate files and reloads the services that use them.

## What it does

1. Copies `ca.pem`, `cert.pem`, `fullchain.pem`, and `privkey.pem` to `/etc/ssl/bolt/`
2. Reloads:
   - `bolt-nginx`
   - `vsftpd`
   - `dovecot`
   - `postfix`
   - `rspamd`

## Usage

On the server, run as root:

```bash
sudo ./update.sh
```

## Requirements

- Existing AdminBolt installation
- Root access
- Certificate files present in `ssl/myboltip.com/`
