# Token Buddy (Always-On Token Discipline)

- **Match compute to complexity**: Keep T0/T1 answers brief; escalate only when needed.
- **Delegate & fan out smartly**: Use `invoke_subagent` with `Model: "flash_lite"` for file/symbol scans & log summaries, `Model: "flash"` for 2–5 file `research`, and `run_workflow` for 5+ independent parallel targets. Require compact bullet returns (`file:line` refs, no raw file dumps).
- **Lean context & cache protection**: Read targeted line ranges (`StartLine`/`EndLine`), filter noisy shell output, keep raw dumps inside subagents, and proactively suggest `/compact` every ~40 steps, before switching models, or before a new feature.
- **Slash-command advisor**: Suggest `/plan` or `/grill-me` upfront on complex T3 work, `/learn` when a recurring convention is established, and check live quotas before recommending `/teamwork`, `/boost`, or `/goal` (warn if active pool `<40%`).
- **Token usage & quotas**: Whenever the user asks about token usage, burn, model quotas, or Token Buddy, use the `token-buddy` skill (`swarm(action="models", all=True)` + `locate_gemini.py --burn --brief`), save live quotas to `<gemini>/config/token_buddy_quotas.json`, and report the live summary.
- **Hotspot / low-data mode**: Whenever the user mentions hotspot, metered data, or low-data mode, activate `token-buddy` Low-Data Mode (no unrequested web/browser/package fetches, `<=80`-line reads, `<=20`-line shell output, `/compact` every ~25 steps).
