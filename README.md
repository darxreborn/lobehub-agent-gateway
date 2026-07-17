# lobehub-agent-gateway

Docker image for LobeHub's self-hosted **Agent Gateway** ([`agent-gateway-go`](https://github.com/lobehub/lobehub-gateway/tree/master/agent-gateway-go)),
the single-instance service that enables **Gateway Mode** on self-hosted LobeHub
(server-side agent runtime + WebSocket event stream, plus heterogeneous agents
like Claude Code / Codex on web).

Published to Docker Hub: **`darxreborn/lobehub-agent-gateway`**

- `:latest` — tracks upstream `master`
- `:sha-<short>` — pinned to a specific upstream commit

Platforms: `linux/amd64`, `linux/arm64`.

## Auto-update

GitHub Actions rebuilds automatically:

- **Every 6h** — watcher: builds only if upstream `master` moved (skips if that
  commit's image already exists on Docker Hub).
- **Weekly (Mon 05:00 UTC)** — forced rebuild to refresh the base image and deps.
- **On push** to `Dockerfile` / the workflow, and via manual `workflow_dispatch`.

## Run

```bash
docker run -d --name agent-gateway -p 8787:8787 \
  -e SERVICE_TOKEN=<long-random-secret> \
  -e LOBE_API_BASE_URL=https://your-lobehub.example \
  -e JWKS_PUBLIC_KEY='<same JWKS JSON as LobeHub JWKS_KEY>' \
  darxreborn/lobehub-agent-gateway:latest
```

Then on the LobeHub server:

```
AGENT_GATEWAY_URL=https://agent-gw.example        # public, browser-reachable, WS-enabled
AGENT_GATEWAY_SERVICE_TOKEN=<same SERVICE_TOKEN>
```

Enable in LobeHub: **Settings → Advanced → Labs → Gateway Mode** (hidden until
`AGENT_GATEWAY_URL` is set). The gateway needs WebSocket upgrade on `/ws` and no
short proxy timeouts.

| Env | Default | Notes |
| --- | --- | --- |
| `PORT` | `8787` | HTTP/WS listen port |
| `SERVICE_TOKEN` | **required** | Shared token; process refuses to start without it |
| `JWKS_PUBLIC_KEY` | — | RS256 JWKS; safe to pass the same JSON as LobeHub `JWKS_KEY` (private fields ignored) |
| `LOBE_API_BASE_URL` | `https://app.lobehub.com` | Point at your LobeHub instance |

> Single instance only — runtime state is in-memory and lost on restart.
