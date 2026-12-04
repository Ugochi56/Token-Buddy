<p align="center">
  <img src="assets/token-buddy-banner.webp" alt="Token Buddy" width="720" />
</p>

<h1 align="center">Token Buddy</h1>

<p align="center">
  Adaptive token &amp; compute budgeting skill + colorful ASCII live CLI dashboard for <strong>Google Antigravity</strong>.
</p>

```text
  +--------------------------------------------------------------------+
  |   /\_/\   ANTIGRAVITY TOKEN BUDGET                                 |
  |  ( o.o )  [*] Healthy | 16/23 models ready                         |
  |   > ^ <   ~/.gemini                                                |
  +--------------------------------------------------------------------+
  | TODAY                 LAST 7 DAYS           ALL-TIME BURN          |
  | 3.7M tokens           56.3M tokens          125.7M (1.29B total)   |
  | 88% cached            88% cached            91% saved by cache     |
  +--------------------------------------------------------------------+
  | ACTIVE CHAT [LIVE] #d19d3580 (0s ago)  +6.1K now                   |
  | 8.5M uncached  |  268 steps  |  88% cached                         |
  |   Gemini Flash Worker Agy         3.5M  (176 steps)                |
  |   Gemini Pro Orchestrator Neon    2.6M  (33 steps)                 |
  +--------------------------------------------------------------------+
  | MODEL QUOTAS                                                       |
  | Gemini 4 Argon & Pro  [################]  100%  resets in 6d 23h   |
  | Flash / Neon / H2     [#########.......]   55%  resets in 1h 26m   |
  | Claude & GPT-OSS      [................]    0%  resets in 3d 8h    |
  +--------------------------------------------------------------------+
  | BEST MODEL FOR YOUR NEXT REQUEST                                   |
  | Quick question   ->  flash_lite                  | <= 400 tok      |
  | Small edit       ->  flash                       | <= 1.2K tok     |
  | Multi-file task  ->  Gemini 4 Hydrogen Medium    | <= 2.5K tok     |
  | Hard / complex   ->  Gemini 4 Argon High         | <= 4.5K tok     |
  +--------------------------------------------------------------------+
```

## Features

- **Native Antigravity Plugin (`/plugin`)**: Bundles the skill, always-on rules (`rules/AGENTS.md`), manifest (`plugin.json`), and logo into one clean unit — enable or disable in 1 click with zero manual `GEMINI.md` edits.
- **Quota-Aware Slash Command Advisor**: Proactively suggests `/compact`, `/plan`, `/grill-me`, `/learn`, and `/schedule` at the exact moments they save tokens, and checks live quotas before recommending heavy multi-agent modes (`/teamwork`, `/boost`, `/goal`).
- **Complexity Tiering (`T0`–`T3`) & `run_workflow` Fan-Out**: Routes 1–2 targeted scans to `flash_lite` / `flash` subagents and 5+ independent parallel targets to Antigravity's native `run_workflow`, keeping parent context lean.
- **Low-Data / Hotspot Mode**: Say *"I'm on hotspot"* or *"low-data mode"* to block unrequested web/package traffic, cap reads/logs, and shrink API payloads.
- **Auto-discovers `.gemini` & Live Burn**: Scans local transcripts (`0 KB` internet) for lifetime, 7-day, 24-hour, and active-chat burn alongside live model quota pools.
- **Colorful ASCII CLI Dashboard**: 24-bit TrueColor ANSI terminal UI with `--watch` live refresh, `--details` breakdown, and automatic `SAVINGS ALERTS`.

## Quick Install (1 Command — No Git Clone Needed)

Requires **Python 3.10+** (zero third-party packages).

### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/Ugochi56/Token-Buddy/main/install.ps1 | iex
```

### macOS / Linux
```bash
curl -fsSL https://raw.githubusercontent.com/Ugochi56/Token-Buddy/main/install.sh | sh
```

### Skill Only (`npx skills`)
```bash
npx skills add Ugochi56/Token-Buddy
```

The one-line installer automatically:
1. Locates your `.gemini` directory on Windows, macOS, or Linux.
2. Installs **Token Buddy v2** as a native plugin at `<gemini>/config/plugins/token-buddy/` (migrating any older v1 loose files cleanly).
3. Enables always-on token discipline via `rules/AGENTS.md` (toggleable anytime via `/plugin`).
4. Creates the `token-buddy` CLI command in `~/.local/bin/` and launches your dashboard immediately.

## CLI Dashboard Usage

```bash
# Single snapshot (full color ASCII)
token-buddy

# Live auto-refresh every 5 seconds
token-buddy --watch 5

# Include all-time per-model breakdown
token-buddy --details

# Plain text (no ANSI color)
token-buddy --no-color
```

Or run directly with Python:

```bash
python ~/.gemini/config/skills/token-buddy/scripts/dashboard.py --watch 5
```

## Other CLI Utilities

```bash
# Print detected .gemini paths (JSON)
python .agents/skills/token-buddy/scripts/locate_gemini.py

# Full JSON burn report (lifetime, 7d, 24h, per-model)
python .agents/skills/token-buddy/scripts/locate_gemini.py --burn

# Audit always-on rules, skills, plugins, and MCP prompt overhead
python .agents/skills/token-buddy/scripts/locate_gemini.py --audit
```
