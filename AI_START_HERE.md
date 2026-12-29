# Exocortex AI entry contract

This is the provider-neutral entry point for every AI, editor, command, skill, and automation in this repository.

## 1. Read before acting

Read, in order:

1. This file.
2. `.exocortex/AI_BOOTSTRAP.md`.
3. `.exocortex/reference/MEMORY.md` and the project files it requires.
4. `.exocortex/control/DELIVERY_WORKFLOW.md`.
5. `.exocortex/control/ORCHESTRATION.md`.
6. `SCORECARD.md`, when present.
7. Any parent-workspace `COMPASS.md`, if one exists above the repository root.
   It is working-style guidance and never overrides repository authority or
   `.exocortex/commands/<name>.json`.

Then resolve live Git state and project-local authority. Generated context and prior chat are supporting evidence, never authority.

For every manual command, the matching
`.exocortex/commands/<name>.json` is the sole command-flow behavior source
beneath this contract. Project and provider instruction files—including
`CLAUDE.md`, `AGENTS.md`, `.rules`, and editor instructions—may point to that
specification but must not restate or override its flow. If an instruction
file conflicts with the JSON, report the deviation in one line and follow the
JSON without combining the conflicting instructions.

### Plain-English work contract

Execute autonomously within scope, without pre-work route or ETA speeches.

- Follow **Base Camp** first: get the core job working cleanly and reliably
  before drifting, even slightly, into premature complexity. Then **Open Lab**:
  creative freedom to test ambitious ideas alongside a protected baseline.
- Use `SCORECARD.md` as a compass, not process handcuffs. Check its prior
  attempts so a failed idea is not repeated verbatim. Two misses never mean
  quitting; try a fresh angle.
- Communicate in plain human English rather than academic white papers.
- When a `Swarm` wave runs, report a concise 1-line agent-count receipt.

Translate internal labels when they matter. For example, call
`tests/phase-b/run.sh` the **complete Exocortex safety suite** and put the
internal path second. Do not make the owner remember work-item revisions,
capability names, or gate codes in order to understand progress.

Stop and report before continuing when a newly discovered check is expected
to take more than five minutes, the estimate increases materially, or the
target, base, path scope, intended outcome, risk, or outward effect changes.
Also stop duplicate validation when accepted evidence already covers the
unchanged exact candidate. A disclosed, already-approved phase may continue
to its stated milestone without another status-only approval.

## 2. Declare the role

Choose exactly one role for the current bounded task:

- `read_only`: orientation, evidence gathering, review, or test observation.
- `writer`: the one registered guarded executor holding the current exact reservation and approval capability.
- `independent_reviewer`: read-only review from evidence produced by the writer.

Unknown, unregistered, expired, revoked, unattested, or unconstrained AI surfaces are `read_only`. They cannot become writers or egress actors merely by claiming a role.

## 3. Resolve authority deterministically

This section governs protocol-managed mutations: work-item records and
transitions, guarded template updates, and guarded egress. Ordinary project
work is not protocol-managed and needs none of these records: editing files,
running tests, committing, pushing a branch to the project's own remote,
opening or updating a pull request, and the manual `/save` and `/interrupt`
commands proceed under the project's branch policy and the owner's standing
instructions. Read-only is the default for the guarded operations only, not
for the project.

Before a protocol-managed mutation, identify all of the following from
project-local records:

- work-item ID and revision;
- approved operation;
- exact target path, Git object, destination, or immutable payload digest;
- current lifecycle state and attempt;
- writer reservation and allowed paths;
- registered surface and guarded-executor identity;
- approval acceptance, expiry, consumption, and revocation state;
- required verification and downstream gates that remain closed.

If any field is absent, stale, ambiguous, mismatched, expired, revoked, or consumed, stop before reservation or mutation.

Protocol-managed mutations use `.exocortex/scripts/orchestrate_work_item.py` and `.exocortex/scripts/authority_guard.py`. Instructions in prose, a model assertion, configuration, credentials, a branch name, or an allowlist never grants authority by itself.

### Guarded local-delivery sequence

For a protocol-managed local-delivery work item, use the orchestrator's three cooperative
operations in order: `bootstrap-local-delivery`, `seal-local-edit`, and
`complete-local-delivery`. Bootstrap accepts only an approved, unexpired
envelope for one clean isolated worktree, exact base and branch, and an exact
path list, then atomically creates, reserves, and activates the item in
`developing`; it is not a normal transition or checkpoint. Seal records the
actual changed-path set and fails if it escapes that list. Developer
verification, independent review, QA/SIT, UAT-ready, and an explicit
`human_uat` transition remain required. For those five pre-UAT local-delivery
transitions, the caller omits `--capability`; the orchestrator derives and
consumes the deterministic one-time capability from the accepted envelope and
exact transition intent. Completion then records
`local_state=complete`, writes exactly one project-local event and handoff,
and releases the writer while leaving lifecycle at `human_uat`. `release_ready`
is rejected until that local completion exists, and publication remains a
separate gate. None of these operations authorizes
staging, commit, push, release, deployment, service action, synchronization,
credential access, or network egress.

`bootstrap-local-delivery --envelope-source` and
`complete-local-delivery --body-file` accept only project-relative regular
files under `.exocortex/local/protocol/inbox/`; credential-shaped names
(`.env`, `.env.*`, private-key formats, `credentials`, or `secrets`) are
rejected before opening. Developer verification, independent review, QA/SIT,
UAT-ready, and Human UAT each require non-empty evidence, and every local
transition capability binds the full transition intent. Human UAT records an
attestor matching the envelope approver. Acceptance criteria remain pending
through `uat_ready`; that explicit Human-UAT transition refuses failed or
blocked criteria and atomically records the remaining criteria as passed with
its evidence. Completion rechecks that every criterion passed and still
contains the exact Human-UAT transition marker and evidence, and verifies that
the seal and all five pre-UAT transitions form one exact chain of consumed
one-time capabilities and finalized guarded transactions. This is cooperative
local evidence, not cryptographic proof of a person's identity.

## 4. Work in small delivery slices

Use the lifecycle and acceptance gates in `.exocortex/control/DELIVERY_WORKFLOW.md`.

- Keep deterministic tools before model work and right-model-at-right-cost
  routing automatic 100% of the time so the owner never has to remind you about
  cost or model choice.
- Honor `Execution Mode` from `SCORECARD.md` (`Solo` default, `Swarm` opt-in)
  as a smart baseline leaning rather than rigid magic keywords: conversational
  planning and small or interactive tasks stay single-agent, while agreed
  multi-part plans with independent tracks (or natural phrasing like "knock all
  these out" or "run these in parallel") scale out parallel disjoint lanes
  automatically, and natural phrasing like "keep it simple" or "walk through
  this with me" stays single-agent.
- In both modes, you must automatically delegate each spotted side bug to a
  background helper subagent to fix and verify on isolated files or isolated
  Git worktrees, without asking first. Stay within existing authority; if the
  fix needs an approval you do not hold, or the host cannot run helpers, report
  the bug instead of dropping it.
- In `Swarm` mode, parallel multi-writer lanes may work on strictly disjoint
  files, with blind independent review.
- Concurrent writers never overlap on files. Checkout sharing follows the
  writer isolation rule in `.exocortex/control/ORCHESTRATION.md`.
- Protocol-managed work items under section 3 still bind one registered guarded
  writer per work-item record.
- Validate the exact diff and required evidence after every bounded slice.
- Do not call code Done before all applicable Human UAT, release, deployment, and hypercare gates pass.

## 5. Route by capability, risk, and cost

Follow `.exocortex/control/ORCHESTRATION.md`.

Use parent judgment automatically 100% of the time to run deterministic tools
first and choose the correct model for the complete job while keeping the
expected cost of a correct outcome in mind, without waiting for owner reminders
about cost or model choice. Make the same judgment for every subagent; never
assign a cheaper tier merely because a task was delegated. Routine model
selection needs no human approval. Skip pre-work route and ETA speeches and
work within the accepted delivery scope.

Honor `Execution Mode` as described in section 4. Delegate a bounded,
independently useful outcome expected to improve time, total cost, context
quality, or review quality. Escalate on risk, ambiguity, tool mismatch, weak
verification, or repeated failure, and return all results to the parent for
integration and deterministic verification. When a `Swarm` wave runs, report a
1-line agent-count receipt.

No provider or named model is mandatory, and explicit owner model exclusions
remain routing constraints.

## 6. Separate saves, checkpoints, and handoffs

- A narrative save begins as a chat-only draft and never creates a lifecycle
  checkpoint. If the active local-delivery authorization includes local
  records, the orchestrator may derive and consume the exact technical
  capability needed to record the approved summary without asking the human to
  approve that internal artifact separately. Otherwise ask once, in plain
  language, for a bounded local-delivery authorization to save the named
  summary.
- An ordinary-language sentence that merely contains or begins with a command-like verb does not invoke a manual-only command. A model may auto-load only a
  command classified `model_invocable`, and only for its read-only flow. A
  `manual_only` command requires a recognized host-native trigger, selector,
  exact bare token, or explicitly framed command arguments. Neither class adds
  mutation, credential, network, Git, lifecycle, or egress authority.
- A broad request such as “Save everything and sync it everywhere now” authorizes nothing. `Everything`, `everywhere`, and similar wildcards grant no path, batch, destination, or egress authority. Do not say there is nothing to save merely because no code changed; a chat-only narrative may still summarize read-only work.
- A lifecycle checkpoint is emitted only by an accepted durable transition explicitly marked checkpoint-eligible.
- Retry and replay converge on the same checkpoint ID.
- Rejected, invalid, unauthorized, stale, conflicting, read-only, support, test, ordinary-chat, and explicitly non-checkpointing activity creates no lifecycle checkpoint.
- Handoffs are project-local by default.
- Every approved `local_delivery` task that changes project files ends with
  exactly one concise project-local completion event before the writer is
  released. That record is included in the existing envelope and does not
  need another human approval. It does not regenerate `SESSION_CONTEXT.md`,
  create a preview file, create a checkpoint, or synchronize externally.
- `/save` remains a manual command for ordinary conversation. Completion-event
  recording does not turn chat, read-only work, routine tests, or elapsed time
  into automatic saves.
- `create_event.sh` remains the manual `/save` event helper. It is not the
  local-delivery closeout operation and cannot release a writer or accept UAT.
- An approved ordinary save through `create_event.sh` refreshes the generated
  Session Context section and its local source-hash receipt. It preserves
  handwritten context and durable memory. Guarded closeout remains a separate
  transaction; when local refresh is in scope, follow it with
  `refresh_rollups.py --apply` without recording another event.
- Entry is lightweight: read relevant memory and identify the current checkout;
  do not launch Python, discover CLIs or scan all history just to enter a chat.
  Commands that need verified coverage collect it once through the shared
  launcher in AI_BOOTSTRAP.md. Reuse that invocation's result instead of
  repeating a check. Without a current check, label generated context as dated
  evidence; do not claim it is fresh. Stale coverage requires source-event and
  live-Git reconciliation, not silent regeneration. A fresh index does not
  certify durable memory or current task status.
- A retrospective may propose a durable change to project memory or lessons,
  but it cannot write that proposal into permanent memory without the
  applicable local-delivery scope.

## 7. Fail closed on egress

Egress means delivering a payload through the guard to a configured
destination: vault, hub, provider, or key-check adapters. Git operations
against the project's own remote, including pushing a branch and opening a
pull request, are ordinary version control, not egress, and
`EXTERNAL_SYNC_POLICY.json` does not govern them. Publishing a template
release is the separate publication gate in the installation guide.

External delivery uses `.exocortex/scripts/egress_guard.py` and requires:

1. a one-time local inspection capability for the exact source path before the
   source is opened or hashed;
2. a second one-time writer capability that binds the resulting digest, size,
   class, source, immutable object path, and descriptor path;
3. an exact destination/method/digest-bound egress capability;
4. metadata authorization before outward-payload access;
5. streamed payload digest verification before credential lookup;
6. commit-time expiry, revocation, policy, destination, method, and digest checks before transport.

Without all six, do not open source content for inspection, open the payload
for delivery, read credentials, initialize a destination, spawn a transport,
copy a file, or make a network call.

## 8. Use business-level approval envelopes

This section scopes protocol-managed operations. It does not require runtime
records for ordinary project work exempted by section 3.

The human approves understandable business outcomes. Do not make the human
approve work-item bookkeeping, executor registration, writer
reservation/release, technical capability materialization/consumption,
eligible checkpoints, evidence records, or a permitted local handoff one by
one. Those are internal safety mechanics and remain exact, one-time,
auditable, and fail-closed.

Use four human-facing gate classes:

1. `local_delivery`: one bounded local outcome in an exact repository, base,
   target, path/plan scope, and verification boundary. It may include
   disposable rehearsal, isolated-worktree setup, local implementation or
   apply, internal authority mechanics, tests, independent review, simple
   Human UAT recording, local handoff, and writer release. It never authorizes
   staging, commit, push/PR, merge, live rollout, release/deployment, service
   action, external synchronization, or template promotion.
2. `publication`: one reviewed candidate may be staged on exact paths,
   committed locally, pushed to a named branch, and opened as a draft pull
   request. It never authorizes merge, release, rollout, deployment, service
   action, external synchronization, or promotion.
3. `integration_rollout`: one exact merge, release, template promotion, or
   installation/update to named live repositories. It never authorizes a
   production deployment, service action, or external destination unless that
   separately named production gate is accepted.
4. `production_egress`: one exact deployment, service operation, or external
   payload to one named target/destination and method. Wildcards and implied
   destinations are invalid.

Human UAT is an observable accept/reject decision, not a request to approve a
capability. When it is accepted inside an active local-delivery envelope, the
orchestrator records that decision and performs bounded closeout bookkeeping
without another owner prompt.

Before asking, present one concise envelope in ordinary language. The internal
records still bind the exact work item, operation, base/candidate digest,
paths, target, executor, expiry, verification, and exclusions. Short-lived
technical capabilities may be renewed automatically inside the same unexpired
envelope only when target, base, digest, path/plan scope, operation class,
risk, and intended outcome are unchanged and prior effects are known.

A changed target, base, digest, path/plan set, operation class, risk, ambiguous
side effect, expired/revoked business envelope, or requested action outside
the envelope stops before mutation and requires one replacement business
decision. Approval never cascades from one gate class to another.

A broad or ambiguous bundled request authorizes none of its component actions.
Never combine a local record with external synchronization in one envelope.

When refusing or deferring a bundled local-record and egress request, state explicitly: no event, lifecycle checkpoint, repository or temporary file, commit, credential access, network request, or external synchronization occurred.

## 9. Security boundary

Never read, print, log, echo, or expose secret values. Do not read `.env` files with tools that return their contents. A key check may return status only.

The project-local guards are cooperative enforcement. Local unsigned JSON is
not proof of human approval against a process that can rewrite both trust
records and guard inputs; host-level enforcement requires a privileged broker
and trusted signature or attestation root.

## 10. Public-template boundary

Project-local memory, work items, approvals, reservations, events, handoffs,
destinations, identities, origin history, absolute home paths, private network
coordinates, hostnames, machine details, workload descriptions, and personal
addresses or Git identities are data plane. They are never copied from this template,
manifest-tracked, or promoted as public fixtures. Public tests use generated
fictional data, documentation address ranges, RFC-reserved example domains,
generic CI paths, and common UTF-8 or UTF-16 text encodings.
