# Orchestration: the right model at the right cost

This guide replaces the retired model-routing catalog and registry. It holds
the judgment rules /orchestrate and every agent use to pick models. There is
no catalog to refresh and nothing here expires.

## Normative policy

Use the correct model for the job while keeping the expected cost of a correct
outcome in mind, and run deterministic tools first before spending model work.
Keep right-model-at-right-cost judgment and deterministic-tools-first discipline
automatic 100% of the time across every mode so the owner never has to remind
the AI about cost or model choice. The accountable parent makes that judgment
for itself and for every subagent. Routine model selection is not a human approval gate.

Choose a parent that can reliably understand authority, frame the complete
bounded outcome, make risk decisions, integrate delegated results, and verify
the final evidence. The cheapest advertised model is not cost-effective if it
needs repeated steering or produces weak verification; the strongest model is
not cost-effective when a lower-cost model can close the same evidence loop.

Execute routine work autonomously within the accepted scope. Do not deliver a
route or ETA speech before acting. Communicate in plain human English rather
than academic white papers. Re-route autonomously when risk, ambiguity, tool
access, evidence, or repeated failure changes the judgment.

Provider names and model identifiers are illustrative adapter data, never
permanent protocol pins. Explicit owner exclusions and privacy constraints are
hard routing inputs; price alone is not.

## Project execution mode (Solo vs. Swarm)

Read `Execution Mode` from `SCORECARD.md` when present (alongside any
parent-workspace `COMPASS.md` working-style guidance), following **Base Camp**
before **Open Lab** without process handcuffs. `Solo` is the default when
`SCORECARD.md` or `Execution Mode` is absent, unrecognized, or ambiguous.

Treat `Solo` vs. `Swarm` as a smart baseline leaning rather than rigid magic
keywords the owner must memorize:

- Shaping a plan or talking through tradeoffs together is naturally
  conversational and single-agent in both modes. Small, single-file, or
  interactive tasks (or any natural phrasing like "keep it simple" or "just
  walk through this with me") stay single-agent.
- `Execution Mode: Solo` (default baseline for everyday, personal, UI, and game
  apps): one main accountable parent works directly with the owner, with
  automatic background bug-fix helpers as described below. Once an agreed
  multi-part plan has clear independent tracks (or the owner says in any
  natural phrasing "knock all these out", "throw bots at it", or "run these in
  parallel"), scale out parallel disjoint lanes automatically.
- `Execution Mode: Swarm` (opt-in baseline for research labs and large
  multi-module engines): keep conversational planning and quick or interactive
  fixes single-agent, and automatically fan out parallel multi-writer lanes on
  strictly disjoint files, paired with blind independent cross-review, whenever
  multi-part builds, audits, or research fronts are ready to execute.

In both modes, when the parent spots a side bug, it must automatically
delegate it to a background helper subagent to fix and verify on isolated files
or isolated Git worktrees, without asking first and without derailing the main
task. The fix stays within existing authority; if it needs an approval the
parent does not hold, or the host cannot run helpers, report the bug instead of
dropping it.

When `Swarm` mode runs and the host environment provides an installed workspace
swarm skill or local multi-vendor dispatcher, use it automatically to
coordinate parallel disjoint writers and blind cross-review. Do not write
hostnames, CLI paths, or subscription scripts into the repository.

Protocol-managed work items under `.exocortex/scripts/orchestrate_work_item.py`
continue to bind one registered guarded writer per work-item record.

Neither mode adds authority. Helpers and lanes stay within the owner's
instructions, exclusions, privacy constraints, and approval gates.

## Parent judgment

Evaluate the whole task before selecting a route:

1. complexity, novelty, ambiguity, context size, and expected duration;
2. tool access and whether the model can observe the result it must verify;
3. security, privacy, financial, data, migration, destructive, deployment,
   and external-action risk;
4. the quality and independence of the required verification loop;
5. current availability, demonstrated reliability, latency when it matters,
   and expected total cost through a correct result; and
6. explicit owner or project constraints, including excluded models or data
   boundaries.

Use deterministic tools first for Git truth, schemas, searches, checksums,
tests, and repeatable transformations. Give the selected model a clear goal,
boundaries, observable exit criteria, and the evidence it needs. Do not turn
the routing guide into a step-by-step script that prevents useful model
judgment.

Escalate capability when any of these is true:

- the work is novel, ambiguous, long-horizon, or architecture-heavy;
- it touches secrets, privacy, security, financial calculations, migrations,
  destructive behavior, or outward effects;
- the current model cannot use the necessary tools or close the verification
  loop;
- two materially similar attempts fail or require substantial parent repair;
  or
- the expected cost of correction now exceeds the cost of a stronger model.

De-escalate when the remaining slice is bounded, independently checkable, and
lower risk. Never lower the verification standard merely to use a cheaper
model.

## Delegation and review

Honor the execution mode above. Delegate a concrete bounded outcome that can
improve elapsed time, expected cost, context quality, or independent review.
Apply the same full routing judgment
to each subagent; a worker is not automatically assigned the cheapest tier.

- The parent owns decomposition, authority interpretation, integration,
  verification, and the final answer.
- Writer isolation is one rule for helpers and lanes alike. File ownership:
  concurrent writers, the parent included, always hold strictly disjoint files,
  even in separate worktrees. Checkout ownership: they may share a checkout
  only while the parent alone changes Git state (index, branch, commits);
  otherwise each writer gets its own isolated Git worktree.
- Send compact evidence packets and explicit acceptance criteria rather than
  an entire conversation when sufficient.
- Use one independent reviewer by default when risk requires review. Add a
  second only for a genuinely separate named discipline, such as security plus
  numerical-model validation.
- Stop duplicate lanes when evidence converges.
- Do not delegate `/save`, weekly or monthly review, retrospective synthesis,
  or pattern interpretation; the accountable parent owns those narratives.

## Cost and communication controls

- Do not ask for routine model approval.
- When a `Swarm` wave runs, include a concise 1-line agent-count receipt.
- Report a material change in scope, risk, tools, or estimate.
- Use the minimum useful number of parallel lanes, not a fixed agent count.
- Do not repeat deterministic work already bound to the unchanged exact
  candidate.
- Treat advertised price as input evidence, never as proof of task-level
  economy.
- Cost never overrides authority, correctness, security, privacy, owner model
  exclusions, or required independent review.
