# Mealie

Recipe manager. Paste a link and it pulls out the ingredients and steps without all the blog text around them.

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 9925 → 9000 |

## Notes on the config

- Signups are off.
- AI features use **Gemini** through Google's OpenAI-compatible endpoint (`OPENAI_BASE_URL` + `gemini-2.0-flash`). Mealie thinks it's talking to OpenAI.
- `mem_limit: 512m` so it can't eat more than that.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
