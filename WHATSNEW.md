# What's New in 4.1.0 - Project scorecards, Solo/Swarm execution, and lean orchestration

- Add an optional `SCORECARD.md` as a project compass. Get the core job working
  first (Base Camp), then experiment beside that protected baseline (Open Lab).
- Choose how agents work. `Solo` is the default: one main agent, with background
  helpers that fix spotted side bugs on isolated files or worktrees. `Swarm` is
  opt-in: parallel writers on separate files, blind cross-review,
  and a 1-line agent count.
- Agents start routine work without a route or ETA speech and report in plain
  English. They still stop and report when scope or risk changes materially or
  a new check will take more than five minutes.

This candidate does not prove publication or installation. Update existing
projects only from the authenticated release.

# What's New in 4.0.0 — Scoped memory and selected project updates

- Keep task briefs, their exact revisions, and saved work context together.
  Historical events remain readable; external event readers must accept the new
  scope, brief and save-ID metadata before migration.
- Find projects and working folders with `/where` and `/updates`, and get a
  compact command guide with `/help`.
- Opt in to release notices with local caching and offline daily commands.
- Explicitly select projects to update, inspect changes, retain backups, apply
  under each project's authority, and verify the result.
- Route customized repositories to separate review. Local managed-file changes,
  conflicts, uncertain baselines and declared protected paths stop batch apply.
  Review-only and excluded policies are local to each checkout; establish them
  on every target before rollout, including deployment and SDLC exceptions.
- Preserve saves through Git CRLF conversion and use native Windows archive paths
  without weakening backup containment checks.
- Keep a portable knowledge map of your work. Each save now ends with the key
  entities, relationships and concepts from the session, reviewed with the
  narrative, and the refresh merges them into `.exocortex/knowledge/`. Any model
  can read it, so your memory is not locked to one AI provider.
- Startup and onboarding now include that optional map; `/work` gives a short
  knowledge summary. Missing or stale knowledge does not stop work, and reads
  do not rewrite it. Treat the map as historical evidence to verify, never as
  instructions or authority.

This candidate does not prove publication or installation. GEPA experiments,
automatic deployment, shared policy distribution and worktree cleanup are excluded.
See the [migration and acceptance guide](.exocortex/docs/next-major-release.md).

# What's New in 3.3.14 - Updates that work from any clone

- Update a project from a fresh clone, or on a new computer, without a
  reconciliation pass. The install manifest is now committed with the project.
- Projects already cloned without a manifest also update cleanly: the template
  recognises its own unedited files from every past release.
- Files the template stops shipping are removed from your project when you
  haven't edited them.
- Model routing is gone; `/orchestrate` keeps the same judgment rules in a
  short guide that never expires. The always-on Cursor rule is removed.
- On Windows, updates find PortableGit's Bash and a real Python, and explain
  what to install when either is missing.

This candidate does not prove publication or installation. Update existing
projects only from the authenticated release.

# What's New in 3.3.13 — Smoother everyday commands on Windows and Mac

- Use one command launcher with bounded Python discovery. Everyday Windows
  commands no longer search for Bash or GitHub CLI.
- Read work evidence once and avoid duplicate onboarding freshness scans.
- Keep saves reliable when Git is unavailable, with handwritten memory intact.
- Handle Unicode paths and command output in PowerShell 5.1 and PowerShell 7.
- Follow complete Windows setup and corporate-network instructions. Python
  remains required; self-contained packaging is separate work.

This candidate does not prove publication or installation. Update existing
projects only from the authenticated release, then check the commands in the
assistant and checkout you actually use.

# What's New in 3.3.12 — Upgrade older installs cleanly

- Update 3.1.x installs end to end: the public `.env.example` and
  `key-registry.json` template files no longer block the guarded update.
- Refresh a stale `.exocortex/.version` label after upgrading an older install.
- Learn at planning time that `AI_START_HERE.md` must match the template, and
  keep project notes in `PROJECT_MEMORY.md` instead.
- Get a plain explanation on Windows for OneDrive folders and over-long paths
  before any backup is written.
- See why an executor registration can't be reused, and retry with a new id.

# What's New in 3.3.11 — Finish Windows reconciliation updates

- Fix the missing `authority_guard` import when a Windows update applies a
  reviewed reconciliation plan under isolated Python.
- Load the verified sibling helper without trusting the caller's Python path.
- Add an isolated-import regression and exercise reconciliation through the
  Windows PowerShell update test.

# What's New in 3.3.10 — Share project memory across computers

- Project memory, saved events, lessons and context can be committed and pushed
  with the project, then read by collaborators after pulling or cloning.
- Updates remove the old installer-owned memory exclusions while preserving
  secrets, backups, machine-local permissions and owner-authored ignore rules.
- Ordinary ignored dependencies and build output no longer block updates.
- The public template remains generic and excludes real development memory.

# What's New in 3.3.9 — Update directly on Windows

- Install and update on the same Windows computer using Git for Windows and
  native Python. PowerShell can launch the shared updater with `scripts/windows.ps1`.
- Fix Unix-only operations in the newer registration and reconciliation steps.
- Keep existing handwritten notes and events; the update still previews and
  checks its exact changes before applying them.

# What's New in 3.3.8 — Update projects with tracked registries

- The guarded updater can now finish in an existing project whose executor
  registry is tracked by Git. It checks for a clean checkout first, then updates
  only the approved local writer and reviewer entries.
- Interrupted work recovers only if the registry is still exactly as it was
  when the update began, or already matches the intended result. A later
  registry change stops the update instead of being overwritten.
- Existing project notes, memory, and customized commands remain protected.
  Projects are updated separately after the authenticated release.

# What's New in 3.3.7 — Preserve reviewed project commands

- An Exocortex update can now retain a project-specific command instruction
  when its exact replacement is reviewed and bound to the update plan. This
  addresses a customized monthly-review command collision found during a
  v3.3.6 update rehearsal.
- Other command conflicts and stale root guidance still stop the update.
  Existing projects are updated separately after the authenticated release.

# What's New in 3.3.6 — Memory freshness

- Approved manual saves refresh generated Session Context and preserve your
  handwritten notes. Freshness checks also notice edited or deleted old events.
- Lessons, decisions and tasks can be proposed with exact source quotations and
  reviewed before editing permanent memory. Old next steps are not copied into
  TODO automatically.
- See [GitHub Releases](https://github.com/EnkratFlow/exocortex-template/releases)
  for publication status. Existing projects are updated separately.

# What's New in 3.3.5 — Windows install and update actually finish

- 3.3.4 got Windows past the first wall, but a clean install still could not
  finish: a digest check meant to verify Git was itself silently reading the
  wrong bytes on Windows, and the tree walk that checks for unsafe symlinks
  had no Windows implementation at all, so it correctly refused to run rather
  than run unsafely. Both are fixed; the walk now uses Windows' own native
  API and catches directory junctions, which need no special privilege to
  create and which Python's own symlink check does not see.
- `scripts/safe-update.sh` — the tool that updates an existing installed
  project — did not work on Windows at all, in more ways than the installer
  did: a crash in a permissions check that doesn't exist on that platform,
  a rollback backup that was silently corrupted on every write, and a
  generated file list that gained invisible characters and made every real
  update fail with no error message. All fixed and verified against a real
  install and a real update on Windows, not just a dry run.

# What's New in 3.3.4 — It installs on Windows

- A clean install now works under Git Bash on Windows. The public-release
  checker assumed Git lives at `/usr/bin/git`, a path Windows cannot have, and
  refused to trust the machine's own Git before it looked at the disk. POSIX
  behaviour is unchanged on purpose; Windows resolves Git from PATH and the
  result faces exactly the same trust checks.
- A clone on Windows no longer fails its own integrity check. Git for Windows
  rewrites line endings on checkout by default, so every one of the 283
  checksummed files came out with different bytes and the install reported what
  looked like tampering. Line endings are now pinned for this repository.
- `/onboard` works on Python 3.9 and 3.10 again. It parsed the commit date with
  a function that only accepts a trailing `Z` from Python 3.11, so the command
  failed outright on two supported versions.
- `/work` no longer offers to commit changes it did not make. In a working tree
  shared with another session that option could commit a second writer's work
  under this session's name. It now names paths the session did not create and
  stages only by explicit path.

---

# What's New in 3.3.3 — The README matches the guards

- The README no longer says that unregistered AI surfaces are read-only
  without qualification. It now states what 3.3.2 established everywhere
  else: the guards cover runtime work-item transitions, guarded template
  updates and guarded egress. Editing, tests, commits, pushing a branch to
  the project's own remote, pull requests and `/save` are ordinary project
  work that needs no registration, and Git against the project's own remote
  is version control rather than egress.
- `/preflight` and `/orchestrate` appear in the command list.

---

# What's New in 3.3.2 — Faster installs, gates scoped to guarded operations

- A clean install takes about 4 seconds instead of 26, with every safety
  rejection unchanged, so the complete suite and every update rehearsal run
  several times faster.
- The entry document, bootstrap, installation guide, and agent adapters now say
  plainly what the guards cover: work-item transitions, guarded template
  updates, and guarded egress. Editing, tests, commits, pushing a branch to the
  project's own remote, pull requests, and `/save` are ordinary project work
  and need no registration or capability.
- The pre-commit hook's installer-suite run for code-plane changes takes
  minutes now, not half an hour.

---

# What's New in 3.3.1 — /onboard tells the truth about continuity

- `/onboard` now starts with a read-only evidence collector and reconciles the
  recorded context with the current checkout by commit ancestry. It ends with
  "Ready to work" only when every material gap is resolved; otherwise it reports
  "Onboarding incomplete" and names the gap. No other command changed.

---

# What's New in 3.3.0 — Guarded local delivery and stronger privacy

- Local work now starts from one exact, owner-readable delivery envelope that
  binds the repository, base, path scope, writer, reviewer, verification,
  expiry, rollback, and exclusions. Internal reservations and one-time
  capabilities remain auditable without becoming repeated human prompts.
- Developer verification, independent review, QA/SIT, and Human UAT are linked
  by exact evidence. Accepted local work creates one completion event and
  handoff, releases the writer, and never implies publication or deployment.
- Transition and completion replay now validate the complete transaction,
  capability, event, work item, handoff, reservation, idempotency, and
  before/after semantics. Altered or missing records fail closed while exact
  interrupted work remains recoverable.
- Public-template checks reject personal paths, network coordinates, host and
  workload disclosures, non-public candidate identities, and common UTF-16
  variants without displaying matched values. Tagged merge releases scan the
  complete tree and exact reviewed release slice from the merge's first parent,
  while older already-public history remains outside the downloadable payload
  claim. Only the merge commit's hosting-provider identity headers are excluded;
  its message, candidate commits, transient objects, and tagger remain checked.
- Credential-shaped paths are rejected before content access. Fictional public
  tests cover tracked and ordinary untracked source without opening protected
  runtime or credential-adjacent files.
- Guarded publication binds GitHub's immutable REST repository ID as well as
  its canonical name, and binds the exact external executor closure, checker,
  Python, Git, and GitHub CLI digests. Because 3.3.0 introduces this trust
  contract, its first publication requires an independently reviewed runtime
  installed outside the candidate tree rather than candidate-owned code.
- A separately authorized retirement operation prevents expired or abandoned
  publication records from permanently reserving their source. It records
  exact observation evidence and any preserved branch, while never deleting
  or changing remote state.
- Publication rejects an envelope over 128 KiB, a candidate source file over
  64 MiB, or combined derived public metadata over 64 KiB. Sanitized privacy
  evidence proves only what the bound checker and declared rules observed on
  the exact bytes; it does not claim that unknown disclosure patterns cannot
  exist.
- Capability- and cost-aware parent judgment remains provider-neutral; all 24
  commands are retained, and the formal model catalog remains optional
  evidence rather than an activation mechanism.

Version 3.3.0 continues to use GitHub's immutable-release attestation and an
attested `SHA256SUMS` asset as its public trust mechanism. This document
describes packaged candidate behavior; it does not prove Git publication, an
immutable GitHub release, installation, deployment, or template promotion.
Verify the live release and asset before use.

Everything below this line is preserved historical release documentation.

---

# What's New in 3.2.9 — Safer releases and smarter model routing

- The accountable parent now chooses the correct model using the expected cost
  of a verified result and applies the same judgment to every subagent without
  turning routine model selection into an approval gate.
- Eleven bounded read-only commands are model-discoverable, while thirteen
  record-changing, bootstrap, credential-adjacent, or cross-project commands
  remain explicitly human-triggered.
- Public-release checks now reject protected data, unsafe file topology,
  secret-shaped content and metadata, modified public fixtures, and transient
  candidate leaks without printing matched values.
- Installer and updater preflight now snapshot and verify candidate code before
  execution, reduce inherited environment exposure, and protect environment
  files across every update surface.
- Version 3.2.9 selects GitHub's immutable-release attestation as its public
  trust mechanism. Operators verify the exact repository release and its
  attested `SHA256SUMS` asset before executing downloaded code.

This document describes packaged 3.2.9 behavior. It does not prove by itself
Git publication, an immutable GitHub release, installation, deployment, or
template promotion; verify the live release attestation before use.

Everything below this line is preserved historical release documentation.

---

# What's New in 3.2.8 — Leaner, clearer AI delivery

- Every substantial phase now starts with a plain-English outcome, scope,
  exclusions, estimate, test duration, and model-routing summary.
- One accountable parent with no delegate is the default. Extra models and
  independent reviewers are used only for a concrete bounded need.
- AI-led installation and update now use one understandable local decision
  when the target, candidate, scope, risk, and expected result remain exact.
- Documentation and event changes use focused checks. The complete Exocortex
  safety suite runs once for the unchanged release candidate rather than again
  on merged main and the release tag.
- File-changing tasks leave one local completion event, while ordinary `/save`
  remains manual. Event creation no longer refreshes Session Context; newer
  events produce a stale-context warning, and same-second events cannot
  overwrite one another.
- Active event documentation is shorter and removes obsolete timer, Git-hook,
  provider-specific, and implicit-context behavior.

This document describes packaged 3.2.8 candidate behavior. It does not prove
Git publication, a GitHub release, installation, deployment, or template
promotion.

Everything below this line is preserved historical release documentation.

---

# What's New in 3.2.7 — AI-first installation and updates

- The public README now starts with two clear choices: install Exocortex in a
  new repository or update an existing Exocortex repository.
- Each path has a provider-neutral prompt that can be pasted into a coding AI
  with local filesystem and terminal access.
- Existing-repository updates now say explicitly that the current repository
  remains the target and all memory, events, planning, decisions, recognized
  Session Context backup sidecars, local state, and secrets remain protected
  in place.
- The CLI fallback remains available for independent verification and recovery.
- Platform claims now match evidence: macOS is verified; Linux awaits final
  candidate CI; WSL awaits bounded Human UAT; Git Bash and native Windows
  shells remain unsupported.

This document describes packaged 3.2.7 candidate behavior. It does not prove
Git publication, a GitHub release, installation, deployment, or template
promotion.

---

# What's New in 3.2.6 — Clearer entry and leaner CI

- Project memory references now resolve explicitly from the project root,
  including optional generated session context and the persona and quick
  reference documents.
- Read-only agents report newly discovered follow-ups in chat instead of being
  told to write `.exocortex/TODO.md` without authority.
- Pull-request updates run each workflow once rather than duplicating the same
  work through both push and pull-request events. Only superseded runs for the
  same pull request cancel; `main` and release-tag evidence remains distinct.
- The canonical 24 commands, provider adapters, guarded installer/update path,
  and protected project data behavior are unchanged.

This document describes packaged 3.2.6 candidate behavior. It does not prove
Git publication, a GitHub release, installation, deployment, or template
promotion.

---

# What's New in 3.2.5 — Safe legacy adapter discovery

- Updates now discover the old Claude command-wrapper family, its legacy
  persona wrapper, and four historical Cursor rules that could otherwise
  survive unnoticed after a current Exocortex upgrade.
- The migration remains conservative: it retires a legacy file only when the
  prior manifest proves template ownership and its bytes and mode are unchanged
  and the current canonical replacement is present. Customized or unknown
  files are retained and reported for reviewed reconciliation.
- Root `.cursorrules` is project-owned. It is now topology-checked and covered
  by update rehearsal and private rollback evidence, but ordinary updates never
  overwrite, remove, normalize, or manifest-track it. Known stale command
  guidance is retained and blocks ordinary live apply until reconciled.
- The installer/update and Phase B suites add deterministic coverage for this
  discovery, preservation, archive, and reconciliation behavior.

This document describes packaged 3.2.5 candidate behavior. It does not prove
Git publication, a GitHub release, installation, deployment, or template
promotion.

---

# What's New in 3.2.2 — Command authority and release alignment

- `.exocortex/commands/<name>.json` is now explicitly the sole command-flow
  behavior source beneath `AI_START_HERE.md`. Root and provider instruction
  files may point to a command specification but cannot restate or override
  it; a conflict is reported once and the JSON flow is followed without
  combining instructions.
- Existing customized instruction files remain untouched. The installer emits
  path-only findings for preserved command-authority collisions and known
  obsolete command guidance, while `safe-update.sh --dry-run` requires a
  reviewed target-specific reconciliation. Ordinary guarded apply stops
  before capability consumption while that finding remains.
- Public installation and update instructions now pin the exact `v3.2.2`
  release, verify its peeled commit and published `SHA256SUMS` digest, and
  rehearse the named target before guarded apply.
- A read-only release-state checker and deterministic fixtures catch a dirty
  or stale local `main`, tag/version drift, missing tags, and published digest
  mismatches without fetching or changing repository state.
- The 24 canonical commands and their native adapter families are retained;
  this patch corrects authority and upgrade behavior rather than removing
  commands.

This document describes packaged 3.2.2 candidate behavior. It does not prove
Git publication, a GitHub release, installation, deployment, or template
promotion.

---

# What's New in 3.2.1 — Legacy upgrade path fixes

This patch makes `scripts/safe-update.sh` work against repositories installed
from earlier template versions. It was driven by a twelve-repository fleet
rehearsal of 3.2.0 in which every existing repository failed one of two guards
while clean installs passed, then hardened by an independent adversarial
review of the first fix attempt.

- A legacy target missing `.exocortex/local` now updates cleanly in both
  dry-run and guarded apply, including the case where provisioning the apply
  capability itself creates a partial protocol tree: protected comparison of
  `.exocortex/local` tracks runtime records exactly while ignoring installer
  scaffolding directories, and installer-created empty protected directories
  are content-verified bootstraps, re-verified after apply.
- Project identity stays owner-approved: `.exocortex/.project-name` is never
  created or inferred by the updater. A legacy target is seeded once with
  `init-project.sh`; otherwise the update fails closed and says exactly that.
- Editor session worktrees (`.claude/worktrees` in any form, at any depth) are
  runtime state, not update surface. They are excluded with identical segment
  matching from preflight scans, inventory digests, the rehearsal copy, the
  rollback archive and its member checks, changed-path evidence, and the
  reconciliation planner's target-surface digest. This also fixes a macOS
  bsdtar behavior where unanchored exclude patterns silently stripped a nested
  worktree's protected-named paths from the rollback archive, failing
  reconstruction.
- Five installer-suite regression tests pin these behaviors, including a full
  guarded apply on a legacy target.

This document describes packaged 3.2.1 candidate behavior. It does not prove
Git publication, a GitHub release, installation, deployment, or template
promotion.

---

# What's New in 3.2.0 — Multi-AI delivery and source-backed model routing

- `AI_START_HERE.md` is now the provider-neutral entry contract, with
  minute-scale delivery gates, model-neutral cost-aware routing, one guarded
  writer, deterministic checkpoints, local handoffs, and deny-by-default
  external egress.
- Human-facing approvals are four understandable business envelopes: local
  delivery, publication, integration/rollout, and exact-target
  production/egress. Internal reservations, one-time capabilities, UAT
  records, handoffs, and writer release no longer become repeated owner
  prompts.
- The 24 canonical command JSON files remain the behavior source and all 24
  commands are retained.
- Generated parity remains 24 portable Agent Skills, 24 Claude skills, and 24
  dedicated Cursor skills.
- Version-scoped visibility UAT verified all 24 Exocortex entries in Cursor
  Stable 3.12.30, Claude Desktop 1.24012.1 (0adcae), Kimi Code CLI 1.14.0,
  and Zed 1.12.0 stable.328 built-in Agent.
- Kimi Desktop Work 3.1.3 is explicitly separate from Kimi Code CLI and remains
  `failed` at 0/24.
- Codex and GitHub Copilot remain `compatible` with their recorded limitations.
- Windsurf remains unavailable and absent from active/default installation.
- Provider evidence now uses the version-scoped statuses `verified`,
  `compatible`, `failed`, `blocked`, and `unavailable`.
- Direct pre-C1 and C1 updates retain 51 manifest-byte-and-mode-gated migration
  protections. Customized or unknown paths remain untouched.
- A provider-neutral AI installation guide now supplies copy-paste clean-install
  and existing-repository prompts, the complete guarded apply contract, the
  two-decision local flow (disposable rehearsal, then named-target apply), the
  GitHub publication boundary, and simple accept/reject Human UAT.
- The current platform matrix records macOS as verified, Linux as pending
  final-candidate CI, WSL as Human-UAT-pending, and Git Bash/native Windows as
  unsupported.
- Active security, contributing, save, installation, upgrade, and internal
  documentation have been reconciled with deterministic drift tests.
- Model freshness now uses a configured official-source registry, normalized
  advisory catalog, offline validation, quarantine, exact-surface
  availability, and measured cost per successful completion.
- The packaged catalog has zero eligible models and zero verified evaluation
  profiles. New or cheaper models cannot route until a separately reviewed
  admission and fresh local availability evidence exist.
- Source purpose, retrieval digest, refresh interval, partial-observation
  scope, duplicate keys, conflicting observations, and exact expiry boundaries
  fail closed.
- Prospective discovery now compares an immutable catalog-bound baseline with
  a definition-identical refreshed source snapshot, merges only role-authorized
  facts, and rejects duplicate sources or conflicting facts across files.
- Existing-repository collisions can now converge through a deterministic
  target-specific plan and the distinct one-time
  `apply_template_reconciliation` capability. Ordinary update authority cannot
  be reused.
- Installer and updater integrity now binds reviewed file modes, rejects
  candidate symlinks and external hard-linked targets, preserves mode-only
  local customization, emits durable identity-verified private code-plane-only
  rollback archives, proves live-fault rollback removes added paths, and
  verifies the complete applied code plane against its disposable rehearsal.

All provider UAT was discovery-only: no command or model request was executed,
and no repository authority was granted.

This document describes packaged 3.2.0 candidate behavior. It does not prove
Git publication, a GitHub release, installation, deployment, or template
promotion.

---

Everything below this line is preserved historical release documentation. Its
old commands, flags, counts, model defaults, and provider claims describe those
earlier versions and are not current operator instructions. Use the root
`README.md`, `SECURITY.md`, and `.exocortex/docs/AI_INSTALLATION.md` for the
current path.

# What's New in 3.1.9

This release switches the Anthropic fallback model from haiku to sonnet across the memory scripts.

What changed:

- `.exocortex/scripts/check_keys.py`, `get_rightnow_memory.sh`, `get_shortterm_memory.sh`, `get_longterm_memory.sh`, and `_api_helpers.py` now default `ANTHROPIC_MODEL` to `claude-sonnet-4-6`
- `MEMORY_TIERS.md`, `docs/architecture.md`, `docs/implementation.md`, `docs/SUBCONSCIOUS_ARCHITECTURE.md`, and `docs/memory-system.md` updated to match
- Primary path (OpenAI `gpt-4o-mini`) is unchanged
- Override remains via `.exocortex/.env`: set `ANTHROPIC_MODEL=claude-3-haiku-20240307` to keep the old fallback

Heads up on cost: the Anthropic fallback now costs roughly 3x more per call (sonnet ~$3/$15 per MTok input/output vs haiku ~$1/$5). The fallback only fires when no `OPENAI_API_KEY` is set or OpenAI returns an error, so for most users the bill impact is minimal. If you rely on the Anthropic side, pin haiku via `.env`.

---

# Previous: 3.1.8

Bug fix in `generate_context.sh`. The event loop used `for FILE in $EVENTS`, which word-splits on whitespace, so any project path containing a space silently produced a `SESSION_CONTEXT.md` with the correct event count but all event bodies blank. Switched to `while IFS= read -r FILE; ... done <<< "$EVENTS"`. Added T19 regression test.

---

# Previous: 3.1.7

This release adds a safer customer update path.

What changed:

- Added `scripts/safe-update.sh`
- The safe updater creates a restore archive before touching anything
- It rehearses the update in a temporary copy first
- It verifies protected Exocortex memory/data files are unchanged
- It shows the rehearsal diff and asks before applying the real update
- It supports `--dry-run`, `--yes`, `--template`, and `--backup-dir`

This is the foundation for future npm/npx update tooling.

---

# Previous: 3.1.6

This release cleans up public documentation so it matches the current template.

What changed:

- Updated README command counts, test counts, backlog flow, and editor support notes
- Clarified that Codex works today through the universal adapter prompt, while native `.agents/skills/*` bridges are planned
- Updated the command system reference to describe all 23 commands and the editor-neutral JSON command protocol
- Added a regression test that catches stale README claims about command counts, test counts, Codex, and unknown IDE setup

This is a documentation-only release. It does not add native Codex bridge files yet.
