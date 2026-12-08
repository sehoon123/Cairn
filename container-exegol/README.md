# Exegol-based cairn worker container

Build context for a cairn worker image based on [Exegol](https://docs.exegol.com/)
(free tier) instead of the Kali-based `container/Dockerfile`.

## Build

```bash
docker pull nwodtuhs/exegol:free
docker build -t cairn-worker-exegol:test .
```

Then point `dispatch.yaml` at it:

```yaml
container:
  image: "cairn-worker-exegol:test"
```

## What the layer adds on top of `nwodtuhs/exegol:free`

- `ENTRYPOINT []` — resets Exegol's wrapper entrypoint so the dispatcher's
  `["sleep", "infinity"]` command works.
- Side-by-side Node 22 at `/opt/node22` — pi 0.73 requires Node 20+ (regex `/v`
  flag) but the image ships Node 18 for its own tools; installing a separate
  runtime keeps Exegol's node untouched. `/etc/profile.d/00-node22.sh` makes
  login shells (`/bin/sh -lc`, which the dispatcher uses) resolve it first.
- `@mariozechner/pi-coding-agent` installed with `--prefix /opt/node22`.
- Task workspace at `/root/workspace` (git-initialized, `AGENTS.md`, `.agents/`).
- **Tool index injection**: `APPEND_SYSTEM.md` is baked into the worker's
  agent dir (`/tmp/cairn-pi/<worker>/`). pi appends it to the system prompt of
  every worker session regardless of `--no-context-files`, so workers know
  which tools exist without exploring. `/etc/profile.d/cairn-agent-dir.sh`
  copies it into any new worker agent dir automatically.

## Files

| File | Purpose |
|---|---|
| `Dockerfile` | Image build |
| `APPEND_SYSTEM.md` | Tool name list injected into worker system prompts |
| `gen-append-system.py` | Regenerate `APPEND_SYSTEM.md` from the Exegol tool CSV |
| `cairn-agent-dir.sh` | profile.d hook keeping agent dirs supplied with the index |
| `AGENTS.md`, `.agents/` | Workspace reference docs (not auto-loaded) |
| `tool-audit.sh` | One-shot audit: check every `/opt/tools` entry is runnable |
| `tools_aliases.txt` | Dump of Exegol's zsh tool aliases (exact invocation map) |

## Switching to Exegol Pro

Change `FROM nwodtuhs/exegol:free` to the Pro image and regenerate
`APPEND_SYSTEM.md` from the Pro tool CSV (`python gen-append-system.py <csv>`).
Everything else stays the same.
