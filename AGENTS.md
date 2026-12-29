# AI agent instructions

Read `AI_START_HERE.md` before any other task instruction. It is the provider-neutral authority and delivery contract for this repository.

Then read `.exocortex/AI_BOOTSTRAP.md` and `.exocortex/reference/MEMORY.md` in the order they specify, followed by `SCORECARD.md` when present (and any parent-workspace `COMPASS.md` if one exists). Follow **Base Camp** before **Open Lab** without process handcuffs, keep deterministic tools first and right-model-at-right-cost routing automatic 100% of the time, honor `Execution Mode` as a smart baseline leaning rather than magic keywords (`Solo` default for conversational planning and everyday work plus automatic background bug-fix helpers on isolated files or worktrees, scaling out parallel disjoint writers, blind review, and a 1-line agent-count receipt on independent multi-part tracks or in `Swarm` repos), and communicate in plain human English rather than academic white papers.

For manual commands, `.exocortex/commands/<name>.json` is the sole command-flow behavior source. This file may point to that specification but cannot restate or override it; if they conflict, report the deviation and follow the JSON without combining instructions.

This file is a thin Codex-compatible adapter. It does not independently grant authority. Guarded operations (work-item transitions, guarded template updates, guarded egress) must pass the registered guarded-executor and exact capability checks described in `AI_START_HERE.md`. Ordinary project work, including edits, tests, commits, branch pushes to the project's own remote, pull requests, and `/save`, is not guarded and needs no registration.

Never read or expose secret values or `.env` contents.

## Resource-aware verification

Prefer focused checks while developing. Run the complete safety suite once for
an unchanged release candidate in CI or on an explicitly provisioned runner.
Never bind test policy to a private hostname, machine specification, workload,
or remembered capacity. If a heavy local run is necessary, inspect current
capacity, state its expected duration, and use only an authorized runner.
