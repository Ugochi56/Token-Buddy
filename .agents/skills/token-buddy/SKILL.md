---
name: token-buddy
description: >-
  Token Buddy: adaptive token and compute budgeting for Antigravity. Use when
  optimizing token usage, checking accessible models and remaining model quotas,
  measuring lifetime/recent token burn from local transcripts, locating a user's
  .gemini config directory across OSes, routing sub-tasks to cheaper subagent
  models (flash_lite/flash) or run_workflow fan-outs, recommending Antigravity
  slash commands (/compact, /plan, /grill-me, /learn, /teamwork, /boost, /goal),
  or activating Low-Data / Hotspot Mode.
---

# Token Buddy

Match model tier, context size, Antigravity workflows, and compute spend to
**request complexity**, **live remaining quota**, and **network constraints**.

## 1. Detect Models, Quotas & Lifetime Burn

Run these two steps when budgeting a session or reporting usage:

1. **Live accessible models & remaining quota**: Call `swarm` with
   `action: "models", all: true`. Models sharing the same percentage and reset
   time share a quota pool.
2. **Local `.gemini` discovery & burn**: Run
   [locate_gemini.py](./scripts/locate_gemini.py) (auto-detects `.gemini` on
   Windows/macOS/Linux; `0 KB` internet):

```bash
# Compact 1-line burn summary (default in chats to save tokens/bandwidth)
python scripts/locate_gemini.py --burn --brief

# Combine live swarm quotas JSON with local burn for a per-request routing plan
python scripts/locate_gemini.py --plan --quotas-file <quotas.json>

# Audit static prompt overhead (rules, skills, plugins, MCPs)
python scripts/locate_gemini.py --audit

# Launch the colorful ASCII CLI dashboard (add --watch 5 for live refresh)
python scripts/dashboard.py
```

When you fetch live quotas via `swarm(action="models", all=True)`, save the JSON
to `<gemini>/config/token_buddy_quotas.json` so `dashboard.py` displays live
quota pools and routing recommendations automatically. Lead usage reports with
the plain-English `summary` line from `--burn --brief` / `--plan`.

## 2. Classify Request Complexity & Apply Quota Pressure

Classify each request (`T0`–`T3`) and scale spend by the active pool's
remaining quota (`HEALTHY >=60%` = 1.0x, `MODERATE 25–59%` = 0.7x,
`LOW 1–24%` = 0.4x, `EXHAUSTED 0%` = switch pool):

| Tier | Request Type | Delegation Strategy | Context & Tool Budget | Output Ceiling (1.0x) |
| :--- | :--- | :--- | :--- | :--- |
| **T0 Trivial** | Lookup, syntax Q, typo fix, 1-step cmd | Direct (0–1 tool) or `flash_lite` | Target lines only; no broad scans | <=400 tok (1–5 lines) |
| **T1 Scoped** | 1–2 file edit, focused bug fix | `flash_lite` scan; `flash` read | Line ranges; truncate shell output | <=1,200 tok (diff/brief) |
| **T2 Multi-file** | 2–5 file feature, refactor, test triage | `flash` `research` subagent (or `run_workflow` for 5+ modules) | Offload raw reads; compressed notes | <=2,500 tok |
| **T3 Complex** | Architecture, race/security bug, large audit | `run_workflow` fan-out (`flash_lite`/`flash`) -> `inherit`/`pro` core | Recommend `/plan` or `/grill-me` first | <=4,500 tok |

Escalate one tier only if a lower tier fails verification. See
[complexity-rubric.md](./references/complexity-rubric.md) for detailed patterns.

## 3. Subagent Tiering & `run_workflow` Fan-Out

- **1–2 targeted scans**: Use `invoke_subagent` with `Model: "flash_lite"`
  (file discovery, grep/symbol scans, log summaries, boilerplate) or
  `Model: "flash"` (multi-file comprehension, test triage). Reserve `inherit` /
  `pro` strictly for core synthesis and T3 reasoning.
- **5+ independent targets (bulk fan-out)**: Instead of serial parent-model
  turns, use `run_workflow` (follow the `run-workflow` skill) to fan out over
  files, modules, or review angles in parallel with cheap workers and aggregate
  into one compact report.
- **Return-Contract Discipline**: Every subagent/workflow worker MUST return
  compressed bullets (`file:line` refs; no raw file dumps) so parent context
  stays lean.

## 4. Quota-Aware Slash Command Advisor

Recommend the right Antigravity `/` command when it saves tokens (the user runs
`/` commands directly):

- **`/compact`**: Suggest every ~40 steps (~25 on hotspot), before switching
  models (prevents cache-miss spikes), or before pivoting to a new feature.
- **`/plan` / `/grill-me`**: Suggest upfront on T3 or ambiguous design tasks so
  requirements are locked before burning turns on rework.
- **`/learn`**: Suggest when the user corrects the agent or states a recurring
  convention, preventing repeated rediscovery across chats.
- **`/teamwork`, `/boost`, `/goal` Guard**: Before heavy multi-agent modes,
  check live quotas; if the active pool is `<40%`, warn the user and recommend
  switching to a `>=80%` pool first.
- **`/schedule`**: Suggest for recurring burn/quota digests instead of manual
  polling in long chats.

## 5. Low-Data / Hotspot Mode (Save Internet Bandwidth)

Activate whenever the user mentions **hotspot, metered data, or low-data mode**
(`dashboard.py` & `locate_gemini.py` already use `0 KB` internet):

- **No unrequested network traffic**: Never run `search_web`, `browser`
  subagent, remote fetches, or package installs (`npm`/`pip`/`uv`) unless asked.
- **Minimize API round-trips**: Batch tool calls into one turn; handle T0/T1
  directly without spawning subagents or `run_workflow` fan-outs.
- **Shrink payloads**: Cap `read_file` to `<=80` lines, shell output to `<=20`
  lines, use `--burn --brief`, skip images/screenshots unless needed, and
  suggest `/compact` every ~25 steps.
