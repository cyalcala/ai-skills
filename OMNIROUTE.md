# OmniRoute — operational notes

This documents the actual OmniRoute install/integration on this setup: what was
done, problems hit along the way and how they were fixed, and how to use it
day-to-day. See [README.md](README.md#optional-omniroute-ai-gateway---with-omniroute)
for the short version and the `setup.sh --with-omniroute` flag that automates
the install steps described here.

**No secrets live in this file or anywhere in this repo.** Provider API keys,
the OmniRoute admin password, and the storage encryption key all live outside
the repo in `~/.omniroute/` and OmniRoute's own database — never commit those.

## Status

| Component | State |
|---|---|
| OmniRoute | Installed (`npm install -g omniroute`), running as a daemon |
| Bind address | `127.0.0.1:20128` — loopback only, not exposed to the LAN |
| OpenCode | Wired via an additive `omniroute` provider in `opencode.jsonc` |
| Provider connections | OpenRouter connected and verified (`omniroute providers test openrouter` → OK) |
| Dashboard | `http://localhost:20128` (password-protected once you set one via `omniroute setup --password`) |

## Installation: what actually went wrong, and the fix

The first several install attempts failed for reasons that looked like network
or antivirus trouble but weren't. In order:

1. **Disk-full (root cause of everything).** The system drive was at 0 bytes
   free. Every failure mode — npm writes, curl downloads, BITS transfers —
   traced back to this. `npm cache clean`, clearing `%LOCALAPPDATA%\Temp`, and
   clearing `pip`/`yarn` caches recovered several GB; that alone unblocked
   most of the failures. **Check free disk space first** if an install is
   failing in ways that don't make sense.
2. **`ECONNRESET` on parallel fetches.** Once disk space was fixed, `npm
   install -g omniroute` still failed intermittently with the package
   registry connection resetting mid-download. The fix was serializing to a
   single connection: `--maxsockets=1 --fetch-retries=6
   --fetch-retry-mintimeout=20000 --fetch-timeout=1200000`. npm caches each
   successfully-fetched package, so a retry after a partial failure resumes
   rather than restarting — a bounded retry loop (`setup.sh`'s
   `install_omniroute()` tries 3 times) reliably finishes even on a flaky
   connection.
3. **Migration-safety abort on first `serve`.** After install, `omniroute
   serve` failed with `MigrationSafetyAbortError: Detected N pending
   migrations... migration tracking table was accidentally wiped`. This
   happened because an earlier read-only command (`omniroute doctor`) had
   partially initialized `~/.omniroute/storage.sqlite` without running
   migrations cleanly. Since it was a fresh install with zero real data, the
   fix was simply deleting `storage.sqlite*` and letting `serve` rebuild it
   from scratch. **Don't do this if the database has real data in it** — the
   abort exists specifically to prevent silent data loss; on a fresh/empty
   install it's safe.
4. **Port collision from a stale supervisor.** `omniroute serve` has its own
   crash-recovery supervisor (`--max-restarts`). Killing a server process
   directly (rather than via `omniroute stop`) can leave that supervisor
   alive, and it will respawn a new server on the same port a few seconds
   later — causing a *second* `serve` invocation to fail with `EADDRINUSE`
   against a process you thought you'd already stopped. Always use
   `omniroute stop` first, and verify with `netstat` / `Get-NetTCPConnection`
   that the port is actually free before starting again.

## Security: bind to loopback, not the LAN

**OmniRoute's default bind address is `0.0.0.0`** — an unauthenticated
OpenAI-compatible gateway exposed to every device on the local network. For a
single-machine setup there's no reason for that. Fixed by adding to
`~/.omniroute/.env`:

```
OMNIROUTE_SERVER_HOST=127.0.0.1
```

Verify with `netstat -ano | findstr 20128` (Windows) — the listener should
show `127.0.0.1:20128`, not `0.0.0.0:20128`.

## OpenCode integration

`omniroute setup-opencode` (the bundled auto-config command) is **broken in
3.8.48** — it throws `Cannot find package '@/shared'` on an unresolved
internal path alias. Worked around by writing the provider block into
`~/.config/opencode/opencode.jsonc` directly (this is exactly what
`setup.sh --with-omniroute` / `setup.ps1 -WithOmniroute` now automate):

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "omniroute": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "OmniRoute (local)",
      "options": { "baseURL": "http://localhost:20128/v1", "apiKey": "omniroute-local" },
      "models": {
        "auto/best-coding":    { "name": "OmniRoute · Best Coding" },
        "auto/best-reasoning": { "name": "OmniRoute · Best Reasoning" },
        "auto/cheap":          { "name": "OmniRoute · Cheapest" },
        "auto/best-free":      { "name": "OmniRoute · Best Free" }
      }
    }
  }
}
```

The `apiKey` value is a placeholder — a loopback-bound OmniRoute with no
admin auth configured ignores it. Existing config is always backed up first
(`opencode.jsonc.bak-<timestamp>`), never overwritten blind.

## Model hierarchy: what's actually reliable

OmniRoute exposes two kinds of model IDs: the `:free`-suffixed / `ddgw/*` free
routes, and the unrestricted `auto/*` combos (`auto/cheap`, `auto/best-coding`,
etc.) which prefer free but can fall through to a paid model.

**Tested live, same session, back to back:**

| Model | Result |
|---|---|
| `ddgw/gpt-4o-mini` (free) | `429` rate-limited after ~2 calls |
| `auto/coding:free` (free-locked combo) | `503` — pool of 54 candidates, 26 attempted, all exhausted |
| A free OpenRouter code model (`:free` suffix) | `502` — empty upstream response |
| Another free OpenRouter model | No response at all |
| **`auto/cheap`** (unrestricted) | **`200 OK`, cost $0.000062, first try** |

**Conclusion: don't build around the free-locked routes for anything you're
depending on.** Free tiers are inherently rate-limited and flaky across every
provider tested here — that's not a config problem, it's what "free" means.
The unrestricted `auto/*` combos are the actual reliable choice: they use free
capacity opportunistically and fall through to a paid model (fractions of a
cent per call — roughly 16,000 requests per dollar at the rate observed) only
when free is unavailable, so they don't hard-fail.

**Recommendation: default to `auto/cheap` or `auto/best-coding`.** Reach for
`:free`-suffixed models only for occasional, non-critical use where an
occasional failure is fine.

### Providers connected

Only 6 providers support direct API-key connection on this build: `openai`,
`anthropic`, `google`, `openrouter`, `groq`, `mistral`. **OpenRouter is the
highest-leverage first connection** — it re-exposes a large catalog of
upstream models (many providers, many labs) through one key, rather than
collecting keys one lab at a time. Groq is a reasonable second pick for
fast/cheap inference. Add a key with:

```powershell
omniroute setup --add-provider --provider <id> --api-key <key> --test-provider
```

Run that yourself, in your own terminal — never paste a real API key into a
chat with an AI assistant (including this one). If a key is ever pasted
somewhere it shouldn't be, treat it as compromised and rotate it immediately.

### Cost control

```powershell
omniroute cost --group-by model --period 7d      # see actual spend
omniroute usage budget                            # set a cap
```

Worth setting a budget before leaning on the paid-fallback path heavily.

## Custom combos (currently blocked)

`omniroute combo create` / `omniroute combo suggest` return `401
Authentication required` even with an admin password set via `omniroute setup
--password`. That password appears to authenticate the **web dashboard**
(browser session) only — the CLI needs a separately-issued OmniRoute API key
(`--api-key` flag / `OMNIROUTE_API_KEY` env var) for mutating admin
operations, which is a different credential from both the dashboard password
and any provider key. Likely obtainable from the dashboard's API-keys
settings page. Not yet resolved here — the built-in `auto/cheap` /
`auto/best-coding` combos already deliver the "prefer free, fall back
gracefully" behavior a custom combo would provide, so this hasn't been a
blocker in practice.

## Using Claude Code itself through OmniRoute

`omniroute setup-claude` generates per-model Claude Code profiles at
`~/.claude/profiles/<model>/settings.json`, e.g.:

```json
{
  "model": "auto/best-coding",
  "env": {
    "ANTHROPIC_BASE_URL": "http://localhost:20128",
    "ANTHROPIC_MODEL": "auto/best-coding",
    "CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY": "1"
  }
}
```

`ANTHROPIC_BASE_URL` redirects the Claude Code CLI to talk to local OmniRoute
instead of Anthropic's API. This means the *exact same* `claude` binary/UX can
run against an OmniRoute-routed model instead of your Anthropic usage — useful
as a fallback when Claude usage limits are hit. To use it, in a **new**
terminal (env vars are read at process start, so a running session can't
switch mid-conversation):

```powershell
omniroute setup-claude
$env:CLAUDE_CONFIG_DIR = "$HOME\.claude\profiles\auto-best-coding"
claude
```

## Quick reference

```powershell
omniroute serve --daemon --no-open --no-tray   # start (survives terminal close)
omniroute stop                                  # stop cleanly (avoids the supervisor-respawn port issue above)
omniroute health                                # is it up?
omniroute status                                # which CLI tools are wired in
omniroute keys list                              # connected provider keys (masked)
omniroute providers test <id>                    # verify a provider connection
```

Server does not currently autostart at boot — `omniroute autostart` exists
but its help text describes it as Linux/systemd-specific; untested on
Windows. After a reboot, run `omniroute serve --daemon` again manually.
