# 9Router farm — server setup (2026-12-15)

Endpoint: https://<router-host>/v1
Dashboard: https://<router-host>/dashboard
Service: `systemctl status 9router` (binds 127.0.0.1:20128 only)
Reverse proxy: Caddy, separate HTTPS subdomain, cert from Let's Encrypt
Version: 9router 0.6.2, Node 22.22.1

## State
- One Codex OAuth account migrated from the local machine (`crypt_…@icloud.com`).
- Combo `office`: cx/gpt-6.1-sol → gpt-6-sol → gpt-6-astra → gpt-6-luna → gpt-5.6-sol (fallback).
- Global account rotation: `fallbackStrategy=fill-first`, `stickyRoundRobinLimit=5`.
- `codexAutoPing` disabled (no synchronized pings at quota reset).
- Per-account uniqueness helper: `/root/9router-unique-account.sh <id> <priority> "models" [proxyUrl] [label]` — creates a dedicated strict proxy pool when a proxy URL is given and sets priority + per-account `enabledModels` (bare model names).
- `rtkEnabled=true`; `requireLogin=true`; `requireApiKey=true`.
- `cloudEnabled=false`, `tunnelEnabled=false`, `tunnelDashboardAccess=false`, observability off.
- MITM disabled (port 443 belongs to Caddy; do not enable without reconfiguring).
- `~/.9router` and `db/` chmod 700; DB files chmod 600.

## SSH
- Dedicated key `id_ed25519_9router_farm` installed for root; login:
  `ssh -i ~/.ssh/id_ed25519_9router_farm root@<server-ip>`
- Password auth disabled (`PasswordAuthentication no` in `sshd_config` and `50-cloud-init.conf`, plus drop-in `99-nopassword.conf`); verified key login works and password login is denied. Backups: `sshd_config.bak-9r`, `50-cloud-init.conf.bak-9r`.

## Verification
- `/v1/models` → 39 models, combo `office` present.
- Test completion via `model: office` returned `gpt-6.1-sol`, usage 2497 tokens.
- Caddy admin/sender routes untouched.

## Cloudflare relay test (2026-12-15)
- Worker `9r-farm-1` deployed at `https://<worker-url>`; proxy pool `<pool-id>` (type cloudflare, strictProxy=true).
- Worker itself works (verified via a direct fetch), but Codex answers **403** from Cloudflare egress IPs even after stripping `cf-*`/forwarding headers.
- Diagnosis: same account/token, same endpoint `https://chatgpt.com/backend-api/wham/usage` — direct from server **200**, via Worker **403** with body "Unable to load site … If you are using a VPN, try turning it off. [IP: 2a06:98c0:3600::103]". This is an IP-level block of Cloudflare egress, not a header problem; not fixable inside the Worker.
- Pool unbound from the account, model locks/backoff cleared, direct routing verified (returns OK). Worker and pool left deployed for other providers.
- Cloudflare API token file deleted from the server; rotate that token since it was shared in chat.

Secrets (dashboard password, API key, Cloudflare token) are intentionally not stored here — they were provided in chat.
