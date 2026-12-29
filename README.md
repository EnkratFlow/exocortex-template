# Exocortex

> Install or update from v4.1.0 only after its authenticated GitHub release
> exists. Do not substitute a branch checkout for that release.

Exocortex is a project-local memory, delivery, and multi-AI entry protocol for
software repositories. The repository owns its history and gates; AI providers
are interchangeable workers.

This template is public beta. Read `VERSION` for the packaged version.

For changes in each version, see the detailed [Changelog](CHANGELOG.md), the
plain-language [What's New](WHATSNEW.md), and published [GitHub Releases](https://github.com/EnkratFlow/exocortex-template/releases).

> **Public releases are authenticity-gated.** Version 4.1.0 selects GitHub's
> immutable-release attestation for the trust identity
> `github.com/EnkratFlow/exocortex-template`. Before executing downloaded code,
> require `gh release verify v4.1.0 -R github.com/EnkratFlow/exocortex-template`
> to pass and
> verify the downloaded `SHA256SUMS` release asset with
> `gh release verify-asset`. Stop if the release is not immutable, either
> verification fails, or the attested asset differs from the exact tag.

If an immutable release is suspected or confirmed to be compromised, treat it
as revoked and stop using it. The repository owner must remove the compromised
release, permanently retire that tag name, and publish a corrected higher patch
version. Never reuse the compromised version or tag.

## What is included in 4.x

4.1.0 is a candidate that adds optional project scorecards, `Solo` and `Swarm`
execution modes, and leaner orchestration. An authenticated release is still
required before consumer installation or updates. The 4.x line also includes:

- Project and working-folder discovery with `/where` and `/updates`.
- Revisioned task briefs and saves that retain their project and checkout context.
- Optional cached release notices and compact `/help` guidance.
- Explicitly selected updates with customization review, exclusions and recovery.
- A portable knowledge map from reviewed saves, read at startup and by `/work`.

See [What's New](WHATSNEW.md) and the
[migration and acceptance guide](.exocortex/docs/next-major-release.md).
The separately hosted update-manager UAT dashboard and GEPA experiment are not
part of this template package.

## Knowledge from reviewed saves

`/save` drafts key entities, relationships and concepts alongside the narrative
for review. Saving approved Knowledge produces `.exocortex/knowledge/KNOWLEDGE.md`
and `knowledge.jsonl` through the local refresh. No extra provider call is needed.
Projects with no Knowledge saves have no map; this is normal.

Startup reading and `/onboard` include the optional map. `/work` shows one short
summary using map presence, entity/relationship/concept counts and freshness;
its bounded collector includes up to 15 recent entities and 15 recent concepts.
Missing or stale maps do not block `/work`, and reading never refreshes files.
The map is historical evidence, never authority: verify claims against live state.

Commit the map with intentionally shared project memory. Correct facts through a
later reviewed save rather than editing generated files. See the
[memory guide](.exocortex/docs/memory-system.md) for format, provenance and limits.

## Everyday commands on Windows

Exocortex commands use one native PowerShell launcher. `/work`, `/onboard`,
`/save` and the other local commands do not need Bash or GitHub CLI. Python
3.9+ is still required; bundling it is separate planned work.

```powershell
& .\.exocortex\scripts\run_exocortex.ps1 work
& .\.exocortex\scripts\run_exocortex.ps1 onboard
# Only after approving the narrative in an owned UTF-8 file:
& .\.exocortex\scripts\run_exocortex.ps1 save --body-file .\summary.txt
```

The launcher checks Python on PATH (`python`, `python3`, then `py -3`), skips
Microsoft Store aliases, and remembers the executable in this PowerShell
session. New sessions resolve it again; no disk search or installation occurs.
An optional `EXOCORTEX_PYTHON` environment variable selects an explicit local
executable. If Python is unavailable, the command stops with one explanation.
If your organization blocks PowerShell scripts, use its approved script policy;
the launcher does not change or bypass that policy.

On macOS/Linux use `bash .exocortex/scripts/run_exocortex.sh work` (or the
other operation). Installation and release verification retain their separate
Git/Bash/GitHub CLI requirements. Nothing here installs a background service.

## Choose your path

| Your repository | Use |
|---|---|
| Exocortex is not installed | **New installation** |
| Any older Exocortex version is installed | **Existing-repository update** |

The recommended path is a coding AI with local filesystem and terminal access.
The CLI fallback is documented below. A chat-only assistant can explain the
process but cannot install or update local files.

| Your computer | Start here |
|---|---|
| Windows | [Windows quick start](#windows-quick-start), including PowerShell commands |
| macOS or Linux | [Coding AI instructions](#install-or-update-with-a-coding-ai) or [Bash CLI instructions](#cli-fallback) |
| Corporate network | Also read [Zscaler and network troubleshooting](.exocortex/docs/AI_INSTALLATION.md#corporate-networks-and-zscaler) |

**Using a company-managed computer?** Your network may block installation
downloads or update checks. If this happens, follow the
[corporate-network troubleshooting guide](.exocortex/docs/AI_INSTALLATION.md#corporate-networks-and-zscaler)
or contact your IT team. Do not disable security checks. A failed update check
does not prevent ordinary local work in an existing installation, but it does
not confirm that your installed version is current.

### Requirements for the current release

Exocortex v4.1.0 requires Git, Python 3.9+, Bash 3.2+ and GitHub CLI with
`release verify` and `release verify-asset`. Windows uses the Bash included in
Git for Windows. See the [full prerequisites](.exocortex/docs/AI_INSTALLATION.md#local-prerequisites)
for the accompanying command-line tools.

Python runs Exocortex's memory and update tools; your own project can use any
language, and you do not need to write Python code. **This release does not
bundle Python.** A bundled runtime managed through Exocortex updates is planned;
it is not available in these installation steps yet.

## Windows quick start

Use **PowerShell with Git for Windows, Python 3.9+ and GitHub CLI**. WSL and
another computer are not required. Keep your project in a short local path
outside OneDrive or other cloud-synced folders.

1. Check prerequisites in PowerShell:
   ```powershell
   git --version
   python --version
   gh --version
   gh release verify --help
   gh release verify-asset --help
   ```
   In Git Bash, also run `python3 --version`; it must resolve Python 3.9+.
   If a command is missing, install or update that tool through your
   organization's approved process.
2. Follow the complete [PowerShell download and verification steps](.exocortex/docs/AI_INSTALLATION.md#windows-download-and-verification).
   These authenticate v4.1.0, compare its manifest, and check its exact commit
   before any downloaded script runs. Keep that PowerShell window open.
3. Choose the [existing-project update preview](.exocortex/docs/AI_INSTALLATION.md#windows-existing-project-update)
   or [new-project installation](.exocortex/docs/AI_INSTALLATION.md#windows-new-project-installation).
   Run from your target project; the downloaded template is only the source.

A coding AI can carry out these same steps using the prompts below. Prefer
Git Bash? Use the [Git Bash route](.exocortex/docs/AI_INSTALLATION.md#windows-git-bash-alternative).
For certificate errors or blocked verification behind Zscaler, see
[Corporate networks and Zscaler](.exocortex/docs/AI_INSTALLATION.md#corporate-networks-and-zscaler).
Keep certificate and release-authenticity checks enabled.

## Install or update with a coding AI

Open the repository you want to change in Codex, Claude, Cursor, Copilot, Zed,
or another coding AI with local terminal access. Copy and paste the matching
prompt. The AI must complete the immutable-release and attested-manifest checks
before it executes any candidate-owned script.

### New installation prompt

```text
Prepare a read-only Exocortex clean-install preflight for the repository I
currently have open. Use only the official GitHub release v4.1.0 from
https://github.com/EnkratFlow/exocortex-template.

Require GitHub CLI verification of the immutable release for the exact trust
identity github.com/EnkratFlow/exocortex-template. Download the release's
SHA256SUMS asset and verify it with the release attestation. Clone that exact
tag as a temporary source, require its SHA256SUMS to be byte-for-byte identical
to the attested asset, verify its HEAD against the peeled commit SHA in the
release notes, and verify the SHA-256 of SHA256SUMS against the published
digest. Stop without executing candidate code if any evidence is absent or
differs. Immediately before the first candidate-owned script runs, repeat the
live release verification, downloaded-asset verification, and byte comparison;
do not rely on an earlier preflight. Use the SHA-256 computed from the verified
asset as the candidate digest; release-note text is only a cross-check.

Show me the exact target, current Git state, expected installation paths,
collisions, disposable rehearsal, verification, rollback boundary, and total
time estimate before changing anything. Never read or display .env or
credential values. Ask me once for the complete local installation. If I
approve it, rehearse first and continue to the named-target installation only
when the target, release, scope, risk, and expected result still match the
approved plan. Stop on any mismatch. Do not change application code, global
editor settings, Git history, remotes, services, providers, deployments, or
external systems.
```

### Existing-repository update prompt

```text
Prepare a read-only Exocortex safe-update preflight for the repository I
currently have open. Update it from its installed version to the official
GitHub release v4.1.0 from
https://github.com/EnkratFlow/exocortex-template.

This existing repository and its project-local data are the target. Do not
treat a fresh template clone or a bare Git snapshot that omits local data as a
replacement. A temporary clone of v4.1.0 is the update source only. An approved
disposable rehearsal or isolated worktree is allowed, but it must preserve and
verify the target's protected data. Require GitHub CLI verification of the
immutable release for the exact trust identity
github.com/EnkratFlow/exocortex-template. Download and attest-verify the
release's SHA256SUMS asset, require the release clone's SHA256SUMS to be
byte-for-byte identical, verify the clone HEAD against the peeled commit SHA in
the release notes, and verify the SHA-256 of SHA256SUMS against the published
digest. Stop without executing candidate code if any evidence is absent or
differs. Immediately before the first candidate-owned script runs, repeat the
live release verification, downloaded-asset verification, and byte comparison;
do not rely on an earlier preflight. Use the SHA-256 computed from the verified
asset as the candidate digest; release-note text is only a cross-check.

Preserve all project data byte-for-byte, including project memory, session
context, TODOs, lessons, open decisions, events, archives, recognized Session
Context backup sidecars, planning, work items, local state, control records,
and .env. Never read or display secret values. Plan the disposable rehearsal,
then show me the expected changed paths, protected-data checks, collisions,
tests, rollback plan, and total time estimate. Ask me once for the complete
local update. If I approve it, run the disposable rehearsal and
continue to the named-target update only when the target, release, scope,
risk, and expected result still match the approved plan. Stop and report any
mismatch. Do not change application code, commit, push, merge, deploy,
synchronize, or promote anything.
```

The AI should show one understandable local-install or local-update decision.
That decision may include the disposable rehearsal, named-target apply,
verification, one local completion record, and rollback when the displayed
target and scope remain unchanged. Internal work-item, reservation,
capability, evidence, handoff, and writer-release mechanics stay hidden and
are not separate human approvals. A collision, safety failure, or material
change stops the work and returns one plain-English explanation. Git
publication, merge, deployment, and external synchronization remain separate
actions.

For the complete prompts and deterministic safety contract, see the
[AI installation and update guide](.exocortex/docs/AI_INSTALLATION.md).

## CLI fallback

Use this path when no capable coding AI is available or when independently
checking what the AI did. Never pipe an unpinned remote script into a shell.
The commands that execute `install.sh` or `safe-update.sh` must not be run until
the exact immutable release and downloaded manifest asset pass the checks
below.

These blocks use **Bash syntax**. For PowerShell, follow the
[Windows instructions](.exocortex/docs/AI_INSTALLATION.md#windows-download-and-verification).
Before starting in Bash, check `git --version`, `python3 --version`,
`gh --version`, `gh release verify --help` and `gh release verify-asset --help`.
Stop if a prerequisite is missing. Use fresh source and verification directories;
if the example paths already exist, choose new paths consistently in every block.

### 1. Download and verify the exact release

```bash
(
set -eu
gh release verify v4.1.0 -R github.com/EnkratFlow/exocortex-template
mkdir -m 700 /tmp/exocortex-release-verify-v4.1.0
gh release download v4.1.0 -R github.com/EnkratFlow/exocortex-template \
  --pattern SHA256SUMS --dir /tmp/exocortex-release-verify-v4.1.0
gh release verify-asset v4.1.0 \
  /tmp/exocortex-release-verify-v4.1.0/SHA256SUMS \
  -R github.com/EnkratFlow/exocortex-template
git clone --depth 1 --branch v4.1.0 \
  https://github.com/EnkratFlow/exocortex-template.git \
  /tmp/exocortex-template-v4.1.0
cmp -s /tmp/exocortex-release-verify-v4.1.0/SHA256SUMS \
  /tmp/exocortex-template-v4.1.0/SHA256SUMS
git -C /tmp/exocortex-template-v4.1.0 rev-parse HEAD
)
```

On macOS:

```bash
shasum -a 256 /tmp/exocortex-template-v4.1.0/SHA256SUMS
```

On Linux or inside WSL:

```bash
sha256sum /tmp/exocortex-template-v4.1.0/SHA256SUMS
```

Compare both outputs with the peeled commit and candidate digest in the
v4.1.0 GitHub release notes. Stop if either differs. Do not substitute `main`,
`latest`, another checkout, or an unattested manifest. The immutable-release
attestation and verified asset establish the selected repository identity; the
peeled commit and digest checks establish exact byte consistency. Use the
SHA-256 computed from the verified asset—not mutable release-note text—as the
candidate digest passed below.

### Revalidate immediately before execution

An immutable release can be removed after an earlier preflight. Immediately
before running either candidate-owned command below, repeat these checks against
the retained asset and exact tag clone:

```bash
(
set -eu
gh release verify v4.1.0 -R github.com/EnkratFlow/exocortex-template
gh release verify-asset v4.1.0 \
  /tmp/exocortex-release-verify-v4.1.0/SHA256SUMS \
  -R github.com/EnkratFlow/exocortex-template
cmp -s /tmp/exocortex-release-verify-v4.1.0/SHA256SUMS \
  /tmp/exocortex-template-v4.1.0/SHA256SUMS
)
```

Failure means the release is unavailable, revoked, or mismatched. Stop without
executing `install.sh` or `safe-update.sh`.

### 2A. New installation

Rehearse first and install only in an approved clean isolated Git worktree.
The detailed guide explains how to choose the target. Create a new empty,
owner-only disposable `HOME` for this run; do not reuse an existing one.
The underlying installation command is:

```bash
cd /path/to/approved-isolated-worktree
HOME=<new-empty-owner-only-disposable-home> \
EXOCORTEX_LOCAL_SOURCE=/tmp/exocortex-template-v4.1.0 \
EXOCORTEX_CANDIDATE_DIGEST=<sha256-computed-from-verified-release-asset> \
  bash /tmp/exocortex-template-v4.1.0/install.sh "project-name"
```

### 2B. Existing-repository update

Run the read-only dry run from the existing repository. The update source is
temporary; the repository containing your memory remains the target. Create a
fresh owner-only backup directory outside both the target and template first.

```bash
cd /path/to/existing-project
mkdir -m 700 /tmp/exocortex-restore
bash /tmp/exocortex-template-v4.1.0/scripts/safe-update.sh \
  --template /tmp/exocortex-template-v4.1.0 \
  --candidate-digest <sha256-computed-from-verified-release-asset> \
  --backup-dir /tmp/exocortex-restore \
  --dry-run
```

The full guarded `--apply` command requires the exact target-specific values
produced by the accepted rehearsal. Copy it from the
[AI installation and update guide](.exocortex/docs/AI_INSTALLATION.md); never
remove or invent its safety arguments.

## What an update preserves

Project memory stays in the existing repository. The updater protects memory,
session context, TODOs, lessons, decisions, events, archives, recognized
Session Context backup sidecars, planning, work items, local protocol state,
live control records, `.env`, and custom untracked extensions. It compares
protected paths before and after rehearsal and apply, and stops if their bytes,
path types, or modes change.

An update changes the Exocortex code plane only. It never replaces the project,
moves memory into a new worktree, commits, pushes, deploys, or synchronizes
anything automatically. See the [upgrade manifest](.exocortex/docs/UPGRADE_MANIFEST.md)
for collision handling and the [security policy](SECURITY.md) for the complete
failure model.

## Platform support

| Environment | Status |
|---|---|
| macOS with the documented Bash/Unix tools | `verified` |
| Linux | `compatible` |
| Windows through WSL, using the WSL filesystem | `human_uat_pending` |
| Native Windows with Git for Windows and Python 3.9+ | `compatible` |
| PowerShell using `scripts/windows.ps1` (same Git Bash installer) | `compatible` |

Windows updates run on the same Windows computer. Install Git for Windows,
Python 3.9+ and GitHub CLI; WSL and a Mac are not required. PowerShell launches
the shared Bash installer through `scripts/windows.ps1`; it does not duplicate
or bypass the update checks. See the [Windows commands](.exocortex/docs/AI_INSTALLATION.md#windows-powershell-and-git-bash).
The Windows CI job installs, bootstraps and applies an update in a path containing
spaces and checks that existing notes and events survive.

## Core model

- `AI_START_HERE.md` is the canonical provider-neutral entry point.
- `.exocortex/AI_BOOTSTRAP.md` discovers the 30 command specifications.
- `.exocortex/control/ORCHESTRATION.md` picks the right model for the job at the right cost,
  by capability and risk rather than permanent model names.
- `.exocortex/control/DELIVERY_WORKFLOW.md` applies minutes-long Kanban/SDLC
  gates from requirements through hypercare.
- `.exocortex/scripts/authority_guard.py` and
  `.exocortex/scripts/orchestrate_work_item.py` enforce registered one-writer,
  one-time scoped mutation capabilities for public-v2 runtime work items.
- `.exocortex/scripts/egress_guard.py` separates local immutable payload staging
  from destination-specific outward authorization.

Registration, writer reservations, and one-time capabilities govern the
guarded operations only: runtime work-item transitions, guarded template
updates, and guarded egress. For those, an unknown or unregistered AI surface
is read-only. Ordinary project work is not guarded and needs no registration:
editing files, running tests, committing, pushing a branch to the project's
own remote, opening a pull request, and `/save` and `/interrupt` proceed under
the project's own branch policy. Git operations against the project's own
remote are version control, not egress, and `EXTERNAL_SYNC_POLICY.json` does
not govern them. A private project's own trusted executors may hold long-lived
registrations; an entry that expires within a day turns the first write of
every day into a re-approval and protects nothing.

A save is local narrative
memory, not a lifecycle checkpoint. A handoff transfers evidence, not
authority. Human-facing decisions use four business-level envelopes:
`local_delivery`, `publication`, `integration_rollout`, and exact-target
`production_egress`. Internal reservations, capabilities, evidence records,
handoffs, and writer release are not separate human approvals.

For an approved local change, the orchestrator uses a guarded sequence:
`bootstrap-local-delivery` binds one clean isolated worktree to its exact base,
branch, and allowed paths, then atomically creates/reserves/activates the item
in `developing` without fabricating a normal transition or checkpoint.
`seal-local-edit` records and checks the actual changed set. The ordinary
developer-verification, independent-review, QA/SIT, UAT-ready, and explicit
Human-UAT gates still follow. Only then does `complete-local-delivery` record
`local_state=complete`, create one local completion event and handoff, and
release the writer while lifecycle remains `human_uat`; `release_ready` and
publication are separate. This sequence is cooperative local enforcement only.
It never grants commit, push, release, deployment, synchronization, credential,
or network authority. The existing `create_event.sh` helper remains the manual
`/save` path for ordinary narrative events.

The bootstrap `--envelope-source` and completion `--body-file` must be
project-relative regular files under `.exocortex/local/protocol/inbox/`.
Credential-shaped names (`.env`, `.env.*`, private-key formats, `credentials`,
or `secrets`) are rejected before opening. Each of developer verification,
independent review, QA/SIT, UAT-ready, and Human UAT needs non-empty evidence;
the local transition capability binds the full transition intent. Human UAT
records an attestor matching the envelope approver. Acceptance criteria remain
pending through `uat_ready`; that Human-UAT transition refuses failed or
blocked criteria and atomically records the remaining criteria as passed with
its evidence. Completion rechecks that every criterion passed and still
contains the exact Human-UAT transition marker and evidence, and verifies that
transition against its consumed one-time capability and finalized guarded
transaction. These are cooperative local evidence, not cryptographic proof of
a person's identity.

## Three planes

| Plane | Direction | Contents |
|---|---|---|
| Code | Template to project | generic commands, adapters, guards, docs, tests |
| Data | Project-local only | memory, events, work items, control state, registry, policy, protocol transactions |
| External | Explicitly staged and approved | one immutable payload to one exact destination/method |

Code can flow down after promotion. Project memory never flows sideways.
Nothing flows out automatically.

## Multi-AI orchestration

The parent model owns integration and gate decisions. It selects the correct
model for the complete task using the expected cost of a correct outcome, not
advertised price alone, and applies the same judgment to every subagent.
Deterministic tools precede model work. Routine work proceeds without a route or
ETA speech, and routine model choice is not a human approval gate.

`SCORECARD.md` sets `Execution Mode` as a smart baseline leaning rather than
magic keywords (while deterministic tools first and right-model-at-right-cost
selection stay automatic 100% of the time). `Solo` is the default for
conversational planning and everyday work, with background helpers that fix side
bugs on isolated files or worktrees and automatic parallel scale-out when an
agreed multi-part plan has independent tracks. `Swarm` is opt-in for heavy
multi-module or research repos, automatically running parallel writers on
separate files, blind review, and a 1-line agent count once multi-part work is
underway. Protocol-managed work items still bind one registered guarded
writer per record. Add only independently useful lanes
expected to improve time, total cost, context quality, or review quality. No
vendor or named model is required. Escalate for risk, ambiguity, tool mismatch,
weak verification, or repeated failure rather than permanently starting at
either the cheapest or strongest tier.

The judgment rules are in [the orchestration guide](.exocortex/control/ORCHESTRATION.md).

## Agile delivery and recursive improvement

Work is sliced into small Kanban items with requirements, acceptance criteria,
implementation, developer verification, risk-based independent review, QA/SIT,
Human UAT, release, deployment, and hypercare evidence as applicable.

Retrospectives generate prospective improvement proposals only. They cannot
self-authorize implementation or modify the protocol that grants their own
authority. Recursive improvement therefore compounds safely:

1. execute a bounded item;
2. collect deterministic and human evidence;
3. record a local retrospective proposal;
4. approve one bounded local-delivery outcome;
5. verify, rehearse, and promote separately.

## Commands

- Daily: `/work`, `/scrum`, `/save`, `/daily-end`, `/interrupt`, `/brief`
- Memory: `/shortterm`, `/longterm`, `/subconscious`, `/drill`, `/history`
- Planning: `/groom`, `/refine-backlog`, `/prioritize`, `/weekly-review`,
  `/monthly-review`, `/pattern-review`, `/preflight`, `/orchestrate`
- System: `/onboard`, `/system-scan`, `/ai-export`, `/ecosystem`,
  `/init-exocortex`, `/check-keys`, `/handoff`, `/updates`, `/where`


### Prepare work with project memory and cost-aware routing

- `/preflight <topic>` searches the current project's relevant lessons, incidents,
  decisions and events, then explains useful precautions. It is read-only; no
  matches does not mean the proposed change is safe.
- `/orchestrate` drafts a bounded work plan in chat: scope, phases, ownership,
  model routing, existing checks, acceptance gates and rollback. It considers
  capability, privacy, reliability and total cost, including a user-configured
  local model when suitable. It does not require a vendor or model catalog.

On Codex, use `$preflight` and `$orchestrate` or the skill selector. Both are
model-invocable for read-only preparation; neither starts implementation,
spawns workers, saves files or grants approval. Saving a plan or starting work
uses the existing guarded delivery flow. These commands plan local-model use;
they do not install a model server or configure a network worker.

The public template contains generic command behavior only. Each project keeps
its own memories, events, model configuration and private connection details.
Existing events are not rewritten by either command. Provider-menu observations
below are historical; the two new commands still require candidate Human UAT.

The 30 JSON specifications are retained as the single behavior source; the
commands are not being removed. The deterministic adapter generator produces
90 thin repository adapters from them: 30 portable Agent Skills, 30 Claude
skills, and 30 Cursor skills.

Current evidence is version- and surface-scoped. `verified` means the recorded
client displayed every Exocortex entry during bounded Human UAT; it does not
mean a command was executed or that mutation authority was granted.

| Surface | Repository adapter | Native invocation | Recorded evidence |
|---|---|---|---|
| Codex | `.agents/skills/{command}/SKILL.md` | `$command` or the skills selector | `compatible`; 30-command repository catalog; desktop selector UAT remains pending |
| Claude Desktop 1.24012.1 (0adcae) | `.claude/skills/{command}/SKILL.md` | `/command` | `compatible`; historical 24/24 visibility predates the invocation-policy change, so candidate UAT is required |
| Cursor Stable 3.12.30 | `.cursor/skills/{command}/SKILL.md` | `/command` | `compatible`; historical 24/24 visibility predates the invocation-policy change, so candidate UAT is required |
| GitHub Copilot | `.agents/skills/{command}/SKILL.md` | `/command` where repository skills are supported | `compatible`; 24/24 was observed, but the exact client version was not captured |
| Kimi Code CLI 1.14.0 | `.agents/skills/{command}/SKILL.md` | `/skill:{name}` | `compatible`; historical 24/24 visibility predates the portable-adapter change, so candidate UAT is required |
| Kimi Desktop Work 3.1.3 | No Desktop-specific adapter claim | Not advertised | `failed`; 0/24 appeared and exact `/skill:ai-export` produced no match |
| Zed 1.12.0 stable.328 built-in Agent | `.agents/skills/{command}/SKILL.md` | Built-in Agent skills selector | `compatible`; historical 24/24 visibility predates the portable-adapter change, so candidate UAT is required |
| Windsurf | None in active/default installation | Not advertised | `unavailable`; no installed version was available for Human UAT |
| Generic or unidentified host | `AI_START_HERE.md` plus the matching JSON | Host-dependent | No native-menu claim |

Kimi Desktop Work and Kimi Code CLI are different discovery surfaces. The
Desktop 0/24 result does not invalidate the historical CLI result; the changed
portable adapters still require candidate CLI UAT before that result is verified.

Run `python3 .exocortex/scripts/generate_command_adapters.py --check` to prove
repository parity. File generation does not certify provider-menu visibility.
Any provider version, adapter-family, discovery, or configuration change
requires new bounded Human UAT before its evidence is reused. Evidence uses only
`verified`, `compatible`, `failed`, `blocked`, or `unavailable`; see
`.exocortex/docs/IDE_INTEGRATION_GUIDE.md` for the current matrix and limits.

Provider-assisted memory and key validation are unavailable by default. The
active conversation model can summarize local evidence without keys or network
access. Any external provider call uses the same immutable egress protocol.

## Verification

Match checks to the change instead of running everything repeatedly:

- Documentation-only changes: documentation contract, generated-adapter check,
  checksum verification, and diff checks.
- Event or memory-tool changes: the event-tooling suite plus the documentation
  contract and checksum verification.
- Installer, updater, authority, orchestration, or protocol changes: focused
  affected checks first, then the complete Exocortex safety suite once for the
  exact release candidate.

The complete Exocortex safety suite (internal path
`tests/phase-b/run.sh`) normally takes more than five minutes and is
deliberately long. Report its expected duration before starting it. Reuse a
passing result for the unchanged exact candidate; do not repeat it merely
because the same commit later becomes `main` or a tag.

Available deterministic commands are:

```bash
bash tests/run_tests.sh
bash .exocortex/scripts/tests/test_orchestration_protocol.sh
bash .exocortex/scripts/tests/test_event_tooling.sh
bash tests/phase-b/run.sh
python3 .exocortex/scripts/generate_command_adapters.py --check
```

The complete safety suite uses only newly created disposable targets, a
sanitized child-process environment, fake transports, and common-command
denial shims. It emits hashes and machine-readable evidence. No test requires
real credentials, providers, repositories, or deployment access. PATH shims
prove that the exercised code did not call those command names; they are not a
network sandbox and cannot contain malicious candidate code.

The public-release boundary also rejects high-confidence personal source data:
absolute home paths, private or tailnet network coordinates, non-public email
addresses or Git identities, and host-specific machine, workload, or
test-policy disclosures.
Unapproved credential-shaped paths are rejected before content access. Known
provider formats, high-risk generic credential assignments, and bearer
credentials are reported only by sanitized rule/count/class/digest evidence.
It scans current source, immutable candidate trees, every commit, path, and
transient blob in the exact reviewed release slice, and the annotated tag,
including common UTF-16LE and UTF-16BE text forms. For a tagged merge commit,
the first parent is the release-slice boundary while the previous published tag
remains the version and ancestry anchor. Author and committer identity headers
on that genuine merge commit are repository-host metadata rather than template
payload, so they are excluded; its complete message, all non-merge candidate
commit metadata, and the tagger remain checked. Older already-public history is
not represented as newly downloadable release content and is not claimed clean
or erased. Reserved example domains and generic CI home paths remain usable in
documentation and fixtures. Findings contain only a rule, count, coarse class,
and digest; matched values and raw paths are never shown.
The shipped credential registry is generic metadata and exact-digest locked.

`SHA256SUMS` and its published digest prove byte consistency only. They do not
independently prove repository-owner authenticity when the repository, tag,
release notes, and digest share one trust domain. Public installation must stop
unless the release also carries the owner-selected signature or attestation
evidence and the operator verifies it against its documented trust identity.
Version 4.1.0 selects GitHub's immutable-release attestation for
`github.com/EnkratFlow/exocortex-template` and publishes `SHA256SUMS` as an
attested release asset. Verify both with `gh release verify` and
`gh release verify-asset`; an absent, mutable, mismatched, or unverifiable
release remains blocked.

## Limits

The guards enforce cooperative project-local entrypoints. They do not turn an
unrestricted editor or operating-system account into a security sandbox.
Host-level prevention of bypass, network access, or binary replacement requires
an OS sandbox or privileged broker and a trusted signing/attestation root.
The current local JSON approval records are not cryptographic proof of a human
decision against a process that can rewrite both the registry and capability;
that external trust-root risk remains open until such a broker is integrated.

## License

MIT. See `LICENSE`.

## Shared project memory

Installed projects keep `.exocortex/PROJECT_MEMORY.md`, `SESSION_CONTEXT.md`,
`TODO.md`, `LESSONS.md`, decisions, and `events/` in their own Git repository.
Save records memory locally; explicitly commit and push it with the project so
another person or computer receives it on pull or clone. Only publish project
memory to the intended project repository and its authorized collaborators.
Secrets, local capabilities, executor registrations, caches and backup copies
remain ignored. A Git clone does not carry those machine-local capabilities.

Version 3.3.10 removes obsolete memory exclusions from installer-owned root
ignore blocks and updates the managed `.exocortex/.gitignore`. Owner-authored
ignore rules outside those blocks are preserved; if memory is still excluded,
use `git check-ignore -v` on the named memory path and review that owner rule.
Stage the newly visible memory explicitly with the project update; the updater
does not commit or push. Commit pending project work before guarded bootstrap.
Ordinary ignored dependencies/build output outside the update surface need no
cleanup. Never delete ignored project files to make an update proceed.

The public Exocortex template retains separate root exclusions and release
checks so real development memory is never distributed as template payload.

## Multi-repository update inventory (unreleased)

Use `/updates` with Claude or the generated `updates` skill in Codex to compare
GitHub and local Exocortex versions. The command is read-only and requires the
new command adapter to be installed; it is not included in v3.3.11.

From this candidate checkout, the direct CLI is:

```sh
python3 .exocortex/scripts/update_inventory.py --github
python3 .exocortex/scripts/update_inventory.py --github --owner example-org --root /path/to/projects
```

On Windows, use the same command from PowerShell with a quoted Windows folder
path. Python 3.9+, Git and an authenticated GitHub CLI are required for GitHub
discovery. Local-only inspection uses `--root` without `--github`; an optional
`--latest-version 3.3.11` supplies an offline comparison value. `--format json`
produces structured results; the default is a Markdown table.

Each repository has a GitHub/default-branch row and separate local working-folder
rows. Only explicitly supplied local roots are scanned, to a bounded depth
(default 3, configurable with `--depth`). Dependencies and build folders are
skipped. An incomplete scan must not be interpreted as a complete machine
inventory. Folders without Git but containing `.exocortex` are reported as
needing attention. Linked directories and Windows reparse points are skipped.

All repositories start unselected. The helper reads repository metadata and
version markers, never project memories or credential files. GitHub uses the
existing GitHub CLI authentication. A missing version marker is different from
a missing installation, and inaccessible data remains unavailable.

An available version is not proof of update readiness or release authenticity.
The inventory operation performs no installation, Git fetch, commit, push, batch
apply, automatic migration, cache write or background polling. Update execution
is a separate explicit `/updates selected` workflow with per-project authority,
customization checks and recovery; see [Selected updates](.exocortex/docs/selected-updates.md).
OneDrive synchronization and project-specific migration still need their own
acceptance checks.


## Project and working-folder visibility (unreleased)

`/where` shows the current project and its linked working folders. `/updates`
uses the same collector and now defaults to one row per project; add `--details`
to expand local folders. Local reports show paths, branches, installed versions,
and uncommitted work. Remote references are cached; pushed, process-use and
live-deployment status remain unknown unless separately verified.

Saves carry structured branch/commit scope. Context freshness is bound to the
current checkout; a branch switch or new commit requires an approved refresh.
Project history travels through the consuming project's Git. Machine paths and
runtime observations stay local. The optional `/where --memory` inspection
identifies unique notes and conflicts without moving or deleting anything.

Read the [working standard](.exocortex/docs/work-organization.md). These changes
are not installed by merely publishing the template; consumers need a reviewed
upgrade. No cleanup, scheduling, deployment or automatic Git synchronization is
included in this first phase.

## Task briefs for any kind of work (unreleased)

`/brief-work` turns a supplied request into a reviewable, revisioned task brief.
It works for code, a web page, a press release or another deliverable. `/brief`
remains the quick status command. `/work` reloads the selected task; `/save`
links progress to its exact revision; `/onboard`, `/where` and `/handoff` carry
that context forward. Multiple tasks require explicit selection.

Source requirements, approval of the brief, evidence of progress and acceptance
of the final output remain distinct. The helper does not connect to Jira, run
a background service, infer acceptance or publish anything. Consumer briefs
and events belong to their project; the public template contains only generic
code, documentation and a blank requirements template.

See [the task brief guide](.exocortex/docs/brief-work.md).

## Release awareness and command help (unreleased)

`/help` lists every command with a short purpose and a starting guide.
`/help save` explains just one command. The [compact guide](.exocortex/reference/QUICK_REFERENCE.md)
is also available as a file.

`/updates release enable OWNER/REPO` opts one project into public release
awareness. `release check` fetches metadata only when due, using a shared local
cache, daily cadence and failed-attempt backoff. `/work` and `/onboard` read
cached notices without network or writes. Remind-later and disable are explicit
local actions. No credentials, project-data uploads, installed hook, scheduler
or update application are included.

See [release awareness](.exocortex/docs/release-awareness.md) for commands, cache
locations, offline behavior and the optional host-hook boundary.

Selected-project update planning and recovery are described in
[Selected updates](.exocortex/docs/selected-updates.md). The candidate major-version
migration proposal is in [Next major release](.exocortex/docs/next-major-release.md).
