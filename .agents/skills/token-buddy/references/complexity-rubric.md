# Complexity Rubric, Quota Pressure, Workflows & Slash Commands

Read this reference only when a request is ambiguous between tiers or when
tuning multi-agent / quota-constrained routing.

## Quota Pressure Multipliers

| Pool Remaining | Pressure | Policy |
| :--- | :--- | :--- |
| **>= 60%** | `HEALTHY` (1.0x) | Standard tier routing; offload bulk scans to `flash_lite`/`flash` or `run_workflow`. |
| **25% – 59%** | `MODERATE` (0.7x) | Tighten output ceilings by 30%; prefer `flash`/`low` variants for T0–T2; warn before `/teamwork` or `/boost`. |
| **1% – 24%** | `LOW` (0.4x) | Conservation mode: force `flash_lite`/`flash` for all prep; shift heavy tasks to a `>=80%` pool; recommend `/compact`. |
| **0%** | `EXHAUSTED` (0.0x) | Never route to this pool; switch to an available pool and note `quota_resets`. |

## When to Use `invoke_subagent` vs `run_workflow`

- **Direct (0 subagents)**: T0 lookups, single-file edits, or Low-Data / Hotspot Mode for T0/T1.
- **`invoke_subagent`**:
  - `Model: "flash_lite"` — locating files, symbol/regex grep, summarizing logs, boilerplate.
  - `Model: "flash"` — reading 2–5 files (`TypeName: "research"`), diagnosing test failures.
- **`run_workflow`** (read the `run-workflow` skill first):
  - Use when a T2/T3 task splits into **5+ independent units** (e.g., auditing every service folder, multi-angle code review, batch bug triage across modules).
  - Fan out in `parallel(...)` using cheap workers, then aggregate into a single structured summary so raw files never enter the parent model's context.
  - Avoid `run_workflow` in Low-Data / Hotspot Mode unless explicitly requested.

## Slash Command Triggers (Token-Saving Playbook)

| Situation | Recommend | Why It Saves Tokens |
| :--- | :--- | :--- |
| Chat hits ~40 steps (~25 on hotspot), or before switching models | `/compact` | Prevents 150K–400K fresh-input cache-miss spikes |
| Ambiguous T3 architecture / big refactor | `/plan` or `/grill-me` | Aligns design cheaply before burning 40+ turns on rework |
| User corrects a recurring habit or project rule | `/learn` | Persists once instead of re-explaining in every future chat |
| User asks for multi-agent swarm / overnight run | `/teamwork`, `/boost`, `/goal` *(only if active pool >=40%)* | Prevents exhausting a low pool mid-run; steers to high-quota pool |
| User wants periodic quota/burn checks | `/schedule` | Runs clean one-shot checks instead of bloating an active chat |

## Subagent Prompt Template (Low-Token Return)

```text
Task: <specific question or scan>
Scope: <directory or file list>
Output rules:
- Max 10 bullet points.
- Cite exact `path:start-end` line numbers.
- Do NOT quote full functions or raw logs (>10 lines).
- State "NOT FOUND" if absent rather than speculating.
```
