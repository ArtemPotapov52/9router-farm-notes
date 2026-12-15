# 9router farm sources

Sanitized scripts/configs used to benchmark 9router and set up a GPT-only farm.
No credentials are included; set the environment variables below before running.

- `NINE_ROUTER_PASSWORD` — dashboard password
- `CONNECTION_ID` — provider connection UUID
- `CF_ACCOUNT_ID`, `CF_API_TOKEN` — Cloudflare relay deployment
- `COOKIE_FILE` — optional path to the dashboard cookie jar

Reports are in the root of this repo. `scripts/` contains benchmark/deploy helpers;
`configs/` contains the systemd unit and Caddy snippet.
