# Changelog

All notable changes to this project will be documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [4.1.0] - 2026-12-29

Candidate only; publication and consumer installation are separate gates.

### Changed
- Read `SCORECARD.md` when present, plus any parent-workspace `COMPASS.md` as working-style guidance that never overrides repository authority or command specifications.
- Add `Base Camp` before `Open Lab` working guidance, and avoid repeating failed attempts verbatim.
- Add project `Execution Mode`: `Solo` (default) with background bug-fix helpers on isolated files or worktrees, and opt-in `Swarm` with parallel disjoint writers, blind cross-review and a 1-line agent-count receipt. Protocol-managed work items still bind one guarded writer per record.
- Remove the one-parent, no-delegate default and the pre-work route and ETA report. The stop-and-report rule for long checks and material scope or risk changes is unchanged.
- Move the release baseline to `v4.0.0`.

## [4.0.0] - 2026-10-12

Candidate only; publication and consumer installation are separate gates.

### Selected-project updates
- Add explicit machine-local update plans, per-project guarded apply, retained recovery evidence, and zero-change verification. Discovery never selects targets for mutation.
- Integrate with the 3.3.14 native command launchers and bounded daily context collection. Accept declared, unchanged public configuration examples during selected updates; modified examples still require separate review.
- Preserve saved narratives when Git inspection becomes unavailable during a save, including task-linked saves; report incomplete checkout verification while continuing to reject confirmed checkout or task changes.
- Introduce the 4.0 scoped event/task-selection contract; historical events remain readable, while external readers must accept the new metadata.
- Run selected updates from installed controllers without requiring the template repository manifest; keep public-example authorization bound to shipped digest data.
- Compare installed, local and incoming managed files before batch execution. Require individual review for customizations or uncertain baselines, and honor checkout-local review-only/excluded policies and protected deployment paths.
- Preserve idempotent saves across Git CRLF conversion without accepting edited event content. Resolve Git Bash archive paths before native Windows backup containment checks.


### Added

- Knowledge map from saves. `/save` drafts a reviewed Knowledge section (key
  entities, relationships and concepts) with the narrative, and the refresh merges
  every save's Knowledge into generated `.exocortex/knowledge/KNOWLEDGE.md` and
  `knowledge.jsonl`, each fact linked to its source events. Deterministic and
  provider-free; installers, updates and the public release check treat the folder
  as protected project memory.
- Optional knowledge-map reading during startup and onboarding. `/work` adds a
  bounded collector with presence, entity/relationship/concept counts, up to 15
  recent entities and concepts each, and map freshness. Its one-line summary
  treats the map as historical evidence, never authority; absent or stale maps
  do not block work and reads do not regenerate files.
- Opt-in public release awareness with a shared per-source machine cache, daily
  cadence, failure backoff, offline notices and version-specific reminders.
  Work/onboard read cached results only; no hooks or updates are applied.
- `/help` and a compact guide to all 30 canonical commands.

- Generic `/brief-work` lifecycle with immutable requirements revisions, explicit
  task selection, recorded requirements approval, revision-linked saves and
  evidence review. Supports software and content tasks without a Git dependency;
  retains `/brief` as quick status. No Jira integration or automatic publication.

- Shared offline project/checkout collector and `/where`, compact grouped `/updates`,
  branch-scoped saves, checkout-bound context freshness and optional memory
  preservation inspection. No automatic cleanup or deployment.

- Read-only `/updates` inventory: discover GitHub repositories, compare published
  and installed Exocortex versions, and group explicitly selected local worktrees
  beneath their repository. No update, batch apply or background polling occurs.

## [3.3.14] - 2026-10-06

### Fixed

- Commit `.exocortex/.install-manifest` with each project. It was ignored, so
  a fresh clone treated every file changed between releases as user-modified:
  a 3.3.12 clone left 38 files stale and blocked 25 on reconciliation.
- Ship `.exocortex/template-file-history.txt`, fingerprints of every installed
  file version the template has shipped. Matching files are stock even without
  a manifest, so existing clones update cleanly.
- Find Git Bash in Git for Windows and PortableGit locations or on PATH, never
  WSL's bash, and explain that MinGit has none. Resolve a real Python 3.9+ on
  Windows instead of the Microsoft Store alias and pass it to the installer
  and updater through `EXOCORTEX_PYTHON`.
- Clear inherited Git variables in the test suite so a pre-commit hook cannot
  redirect or re-identify fixture repositories.

### Changed

- Retire template files the template no longer ships when their bytes are
  unedited; keep and report edited copies.
- Replace the model-routing policy with `.exocortex/control/ORCHESTRATION.md`,
  the parent-judgment, delegation and cost rules only.

### Removed

- The expired model-routing catalog, source registry, their schemas,
  `model_registry.py` and the work-item `route` command. The catalog had no
  eligible models and could not select one.
- The always-on Cursor rule `.cursor/rules/plan-orchestrate.mdc`.

### Documentation

- Explain `core.autocrlf` for Windows consumer projects.

## [3.3.13] - 2026-10-03

### Fixed

- Route local commands through shared native PowerShell and POSIX launchers.
  Bound Python discovery, reuse the interpreter within a PowerShell session,
  and avoid disk searches or automatic runtime installation.
- Remove unnecessary Bash and GitHub CLI requirements from everyday Windows
  commands. Installation and update prerequisites remain unchanged.
- Collect `/work` evidence once and reuse `/onboard` freshness evidence; avoid
  blanket runtime and history scans at entry without hiding stale context.
- Preserve saved narratives when Git is unavailable or times out, maintain
  exact save/refresh exit status, and preserve handwritten memory.
- Handle Unicode paths, literal command arguments and captured output in
  native Windows PowerShell 5.1 and PowerShell 7.
- Clarify ordinary local edits and saves versus guarded update, lifecycle and
  external-delivery operations; retain the existing guarded boundaries.

### Documentation

- Complete the Windows quick start and corporate-network troubleshooting;
  release authenticity checks still require an approved connection.

## [3.3.12] - 2026-10-01

### Fixed

- Allow the two public, data-free template files `.exocortex/.env.example` and
  `.exocortex/key-registry.json` in a local-delivery lane. Previously any release
  that changed them blocked every older install with `sensitive_allowed_path`.
  Every other credential-shaped path is still refused.
- Refresh an untracked bare semantic-version `.exocortex/.version` left by 3.1.x
  installs instead of preserving a stale label after a complete upgrade. Owner
  content that is not a bare version stays preserved.
- Reject a reviewed object for command authority other than
  `.exocortex/commands/*.json` (for example `AI_START_HERE.md`) while planning,
  with guidance to adopt the candidate and keep project notes in
  `.exocortex/PROJECT_MEMORY.md`, instead of failing after a full rehearsal.
- On native Windows, stop before any backup when the target is cloud-synced
  (reparse points) or its path is too long for protocol state, with a plain
  explanation (`EXOCORTEX_CLOUD_SYNCED_TARGET`, `EXOCORTEX_TARGET_PATH_TOO_LONG`).
- Name the cause of `registry_actor_conflict` and direct retries to a new
  executor id; existing identities are never silently rebound.

## [3.3.11] - 2026-09-30

### Fixed

- Fix Windows reconciliation apply failing with `ModuleNotFoundError:
  authority_guard` when the updater runs its helper under Python isolated mode.
  Load the directory-flush implementation from the verified candidate's sibling
  file without changing `sys.path` or trusting caller-directory imports.
- Add an isolated-process regression with a shadow module in the working
  directory, and exercise guarded reconciliation through the native Windows
  PowerShell integration test (also run on Ubuntu).

## [3.3.10] - 2026-09-30

### Fixed

- Allow ordinary ignored project dependencies, build output and documents outside
  the Exocortex update surface without blocking guarded updates.
- Restore Git sharing of installed project memory, events, lessons and context;
  migrate installer-owned legacy ignore rules while preserving owner rules.
- Keep secrets, backups and machine-local authority state excluded. Public
  template memory exclusions and release privacy checks remain in place.
- Test an existing-install update with ignored project folders, then commit,
  push and clone into a second checkout to verify shared memory arrives intact.


## [3.3.9] - 2026-09-30

### Fixed

- Restore native Windows guarded updates: resolve Git for Windows, read local
  protocol inputs with Windows handles, preserve binary bytes, and flush
  directories using the Windows API.
- Make reviewed reconciliation file writes portable to Windows.
- Add a PowerShell launcher for the shared installer and updater, plus Windows
  integration coverage for installation, registration, update and memory preservation.
- Correct outdated instructions that blocked Windows because of `fcntl`.

## [3.3.8] - 2026-09-30

This patch lets guarded local-delivery bootstrap update a clean checkout whose
executor registry is already tracked by Git. Installation into existing
projects remains a separate, named update after authenticated publication.

### Fixed

- After checking the clean worktree, reconcile only the approved writer and
  read-only reviewer in the tracked executor registry. Preserve unrelated
  registrations, bind the original and resulting registry digests for safe
  recovery, and keep the registry outside the approved source-edit seal.
- Refuse interrupted-bootstrap recovery if the registry changed after the
  transaction began.

## [3.3.7] - 2026-09-29

This patch packages the reviewed-command updater correction merged in PR #40.
Installation into existing projects remains a separate, named update.

### Fixed

- Allow the guarded updater to preserve a project-customized command JSON only
  when an exact reviewed reconciliation plan binds that command's path, bytes,
  and mode and the disposable rehearsal produces that reviewed result. Unplanned
  command collisions, legacy command authority, and stale root guidance still
  stop the update before live capability consumption.
- Normalize reviewed-command and backup fixture modes so the complete safety
  suite passes under differing CI runner umasks.

## [3.3.6] - 2026-09-29

This entry records the 3.3.6 change set. Publication status and date are on
[GitHub Releases](https://github.com/EnkratFlow/exocortex-template/releases);
installation into existing projects is a separate step.

### Added and fixed

- Preserve empty optional checker argument arrays on Bash 3.2 during install
  and update; the existing unbound-array failure prevented local rehearsal.

- Refresh generated Session Context after approved manual event saves. Preserve
  handwritten content and existing backups; report saved-event/refresh-failure
  separately so retries do not duplicate events.
- Detect additions, edits and deletions using event content hashes, with
  read-only checks at session entry and in work, preflight and onboarding.
- Add source-bound durable-memory proposal previews. No model calls,
  automatic permanent-memory edits or cross-project upgrades happen by default.

## [3.3.5] - 2026-09-16

### Fixed

- **3.3.4's Windows fix was not enough to finish a clean install.** It
  resolved Git from PATH inside the checker's sanitized subprocess, but the
  digest-pinning read that verifies the resolved executable used `os.open()`
  without `O_BINARY`. Windows text mode stopped that read at the first
  `0x1A` byte in the binary, always producing a wrong checksum and rejecting
  a genuine Git. `install.sh` now resolves Git in the unsandboxed shell,
  where the real PATH is still intact, and hands the checker an explicit
  `--git-executable` pinned by digest; the digest read itself is now binary-safe.
- **The source-tree walk had no Windows implementation at all.** It relies on
  `os.O_NOFOLLOW`/`O_DIRECTORY`/`dir_fd`, none of which exist on Windows, so
  the checker failed closed with `SAFE_TOPOLOGY_UNSUPPORTED` rather than run
  unsafely. It now walks the tree on Windows using the NT native API
  (`NtCreateFile` with `RootDirectory`, `NtQueryDirectoryFile`), checking the
  raw `FILE_ATTRIBUTE_REPARSE_POINT` bit rather than Python's own
  `os.path.islink()`, which does not detect a directory junction — a
  reparse point that needs no elevated privilege to create.
- **`FILEMODES` could never match on Windows.** Its executable-bit comparison
  assumes POSIX mode bits; Windows synthesizes `0o666`/`0o444` from the
  read-only attribute alone and has no bit for it. The comparison is now
  skipped only on Windows; every other check (regular file, not a symlink,
  digest match) still runs there.
- **A generated file list silently gained Windows line endings.** Two
  separate places generate a plain-text list from a Python script's
  redirected stdout (`install.sh`'s legacy-retirements list,
  `safe-update.sh`'s rehearsal changed-paths list); `print()`'s default
  translation rewrites `\n` to `\r\n` on Windows even when writing to a
  file, not a console. In `install.sh` this defeated an empty-field check
  and corrupted a path. In `safe-update.sh` it was the root cause of every
  real `--apply` silently exiting 2: each `--target-path` built from the
  list carried an invisible `\r` that never matched the capability's clean
  `allowed_paths`, and the failure was never wrapped in an error message.
  Both are now written with explicit `\n` only.
- **`scripts/safe-update.sh` had every install.sh defect above, plus more.**
  It never passed `--git-executable` either (now fixed, and threaded through
  to its own `install.sh` rehearsal, which runs under an already-sanitized
  environment via a new `EXOCORTEX_GIT_EXECUTABLE` override). The backup
  directory's ownership check called `os.geteuid()`, which does not exist on
  Windows — a hard crash, not a wrong value — and its symlink check also
  missed directory junctions. Four rollback-archive identity checks asserted
  an exact `0o600` mode Windows can never produce. The rollback archive
  itself, a gzip tarball, was silently corrupted on every write from the
  same missing-`O_BINARY` defect. The post-publish durability flush cannot
  open a directory with `os.open()` on Windows at all; it now uses
  `CreateFileW` with `FILE_FLAG_BACKUP_SEMANTICS` and `FlushFileBuffers`
  (which itself requires `GENERIC_WRITE`, not just `GENERIC_READ`, or it is
  access-denied).
- **`authority_guard.py` could not even import on Windows.** It imported
  `fcntl` unconditionally; Windows has no such module. It now uses
  `msvcrt.locking()` there for the equivalent exclusive lock, and its own
  file-hashing helper is now binary-safe for the same reason as the checker's
  digest read above.

## [3.3.4] - 2026-09-14

### Fixed

- **A clean install could not run on Windows.** `check-public-release.py`
  defaulted to the literal `Path("/usr/bin/git")` on every platform, and
  `install.sh` invokes the checker without `--git-executable`. Under Windows
  Python that string has no drive letter, so it is not absolute and
  `configure_git_executable()` rejected it as `GIT_COMMAND_UNTRUSTED` before
  it looked at the disk. The install stopped with "template source violates
  the public-release boundary" on a machine whose Git was fine. The default is
  now resolved per platform. POSIX keeps the fixed absolute path deliberately;
  Windows resolves Git from PATH and the result is held to the same checks as
  any operator-supplied path. With no Git on PATH the fallback stays
  non-absolute, so the failure is loud rather than failing open.
- **A genuine clone failed its own integrity check on Windows.** Git for
  Windows defaults to `core.autocrlf=true`, which rewrites LF to CRLF on
  checkout. Every file here is checksummed, so a clean clone of v3.3.3 failed
  all 283 manifest files and presented as tampering rather than as a
  configuration difference. A new `.gitattributes` pins `eol=lf`. It is
  checksummed like every other committed file and is not installed into
  consumer projects, so it imposes no line-ending policy on them.
- **`/onboard` crashed on Python 3.9 and 3.10.** `onboard_evidence.py` parsed
  the HEAD commit date with `datetime.fromisoformat`, which only accepts a
  trailing `Z` from Python 3.11. This template supports Python 3.9+, and the
  three sibling scripts already normalised that spelling.
- **The candidate self-scan required a Git work tree it was not always given.**
  `test_public_release.py` materialises the candidate through
  `git ls-files --exclude-standard`, so in a work tree without Git metadata the
  file list came back unfiltered and protected runtime data was reported. The
  self-scan now runs only when a work tree is present.

### Changed

- **`/work` no longer offers a blanket "Commit uncommitted first".** In a
  working tree shared with another session that option could commit a second
  writer's work. The git-state step now names paths the session did not
  create, the option reads "Commit this session's own changes first", and
  staging is by explicit path with `git add -A` and `git add .` forbidden.

## [3.3.3] - 2026-09-11

### Changed

- **README states the scope of the guards.** 3.3.2 scoped registration,
  writer reservations and one-time capabilities to the guarded operations in
  `AI_START_HERE.md`, `AI_BOOTSTRAP.md`, the installation guide and the
  provider adapters, but the README still carried the unqualified sentence
  "Unknown or unregistered AI surfaces are read-only". Agents reading the
  README refused ordinary work in private projects on that basis. The Core
  model section now states that the guards govern runtime work-item
  transitions, guarded template updates and guarded egress only; that
  editing, tests, commits, branch pushes to the project's own remote, pull
  requests, `/save` and `/interrupt` are not guarded and need no
  registration; that Git operations against the project's own remote are
  version control rather than egress; and that a private project's own
  trusted executors may hold long-lived registrations.
- The command list gains `/preflight` and `/orchestrate`, which 3.3.1
  documented below the list but never added to its categories.

## [3.3.2] - 2026-09-10

### Changed

- **Installer speed.** One clean install takes about 4 seconds instead of 26
  on the same machine, and the complete safety suite and every update
  rehearsal shorten accordingly. The read-only preflight validates every
  target path in one process with the same rules and messages as the shell
  walk; the in-place walk before each write caches ancestor directories
  verified during the run; integrity verification hashes the manifest in one
  process with an exact per-file fallback; per-copy hashing and mode probing
  are replaced by a builtin lookup of the reviewed digest and bound mode, a
  byte comparison after the copy, and one batched verification of mode,
  regular-file status, and link count before the manifest is finalized; the
  hard-link check still runs before any in-place overwrite; manifest records
  are appended with last-digest-wins finalization. Every rejection and its
  message are unchanged.
- **Guarded operations are scoped explicitly.** `AI_START_HERE.md`,
  `AI_BOOTSTRAP.md`, the installation guide, and the Claude, Codex, and
  Copilot adapters now state that executor registration, writer reservations,
  and one-time capabilities apply to work-item transitions, guarded template
  updates, and guarded egress only. Ordinary project work (edits, tests,
  commits, branch pushes to the project's own remote, pull requests, `/save`,
  `/interrupt`) is not guarded and needs no registration. Git operations
  against the project's own remote are not egress and are not governed by
  `EXTERNAL_SYNC_POLICY.json`. Long-lived registrations are recommended for a
  private project's own trusted executors; daily expiry protects nothing.
- **Pre-commit hook.** Policy unchanged: code-plane changes still run the
  staged installer suite from the frozen index snapshot, which now takes
  minutes rather than half an hour because of the installer change.
- Phase-b evidence includes a per-line timing log beside each suite log.

## [3.3.1] - 2026-09-08

### Added

- Generic `/preflight` for read-only preparation from project-local lessons,
  incidents and decisions, and `/orchestrate` for chat-first bounded planning
  with capability- and cost-aware routing, including suitable local models.
- Six generated command adapters; the registry now contains 26 commands and
  78 adapters. Both new commands are model-invocable only for their read-only
  flows. Saving, implementation and worker dispatch retain separate gates.
- Updated command documentation and existing adapter compatibility expectations.
  Provider-menu Human UAT for the new commands remains pending.

### Changed

- **`/onboard` completion contract.** Onboarding now begins with a read-only
  evidence collector (`.exocortex/scripts/onboard_evidence.py`) that reports
  the checkout's identity (root, branch or detached HEAD, commit, working
  tree, installed Exocortex version and the file it came from), what the
  generated context and recent events actually cover by recorded commit
  ancestry, every commit after that coverage with its changed paths, checkout-
  local uncommitted changes, discrepancies and truncation. The command then
  requires the newer events to be read and the substantive commits' diffs or
  current implementations inspected (commit titles alone are insufficient),
  and its report separates local implementation, recorded claims and what was
  verified during onboarding. `Ready to work. What do you need?` is permitted
  only when every material gap is resolved; otherwise the report ends with
  `Onboarding incomplete:` and the specific gap. Memory-read errors are
  recorded as gaps instead of being continued past. Provider skills remain
  generated thin adapters. Covered by `tests/test_onboard_contract.py`.
- CONTRIBUTING: release candidates are merged with a merge commit only. A
  squash or rebase merge places the merging account's identity inside the
  closeout's scanned range and fails the public-boundary check.

## [3.3.0] - 2026-09-05

### Security

- **Public-template privacy boundary** — current source, immutable candidate
  trees, every commit, transient blob and path in the exact reviewed release
  slice, merge messages, and annotated tag
  objects now reject high-confidence personal host, home-path, private-network,
  tailnet-hostname, non-public-email, and personal Git-identity disclosures
  in common UTF-8 and UTF-16 text forms without rendering matched values.
  Generic credential-registry metadata is exact-digest locked so local
  customization cannot silently enter a public candidate.
- **Provider adapter cleanup** — replaced private machine capacity and workload
  notes with a generic resource-aware verification policy.

### Added

- **Guarded local-delivery envelopes** — a single bounded local business
  decision can bind the exact repository, base, worktree, path set, writer,
  reviewer, verification plan, expiry, rollback, and exclusions without
  turning internal reservations or one-time capabilities into repeated human
  prompts.

### Changed

- **Evidence-bound delivery lifecycle** — developer verification, independent
  review, QA/SIT, and Human UAT now carry exact transition provenance. Human
  UAT records the owner decision against the sealed candidate, and guarded
  completion creates one local event and handoff before releasing the writer.
- **Credential-blind source handling** — local protocol inputs and public
  candidate materialization reject credential-shaped paths before content
  access while still accounting for ordinary untracked source and ignored
  non-sensitive source dirt.

### Fixed

- **Release-slice closeout** — a tagged merge now uses its first parent as the
  reviewed candidate boundary while retaining the previous published tag as
  the version and ancestry anchor. Hosting-provider identity headers on the
  merge commit are excluded from template-payload scanning; its message,
  non-merge candidate identities, transient objects, complete tree, and tagger
  remain checked. Older already-public history is neither reclassified as a
  new release payload nor claimed clean.
- **Tamper-resistant recovery and replay** — duplicate-key JSON, wrong-root
  envelopes, altered transition or completion journals, forged gate evidence,
  missing completion records, and mismatched capabilities now fail closed.
  Exact interrupted operations remain recoverable and exact completed requests
  remain idempotent without rewriting durable state.

## [3.2.9] - 2026-08-08

### Changed

- **Judgment-led model routing** — the accountable parent selects the correct
  model using expected cost through a verified result, applies the same rule to
  every subagent, reports route and ETA without requesting routine approval,
  and treats the formal catalog as optional empirical evidence.
- **Command invocation policy** — 11 read-only orientation and analysis
  commands are model-discoverable; 13 commands involving records, planning,
  credential-adjacent checks, bootstrap, or cross-project boundaries remain
  explicitly human-triggered. All 72 adapters remain thin and non-authorizing.
- **Living project status** — added a linked current-status page separating the
  published baseline, local candidate, verification state, blockers, and next
  work.

### Security

- **Public release boundary** — a metadata-only checker denies protected
  project data, environment files, secret-shaped material, and transient blobs
  added then deleted within a candidate range without printing matched content.
- **Installer/update environment reduction** — candidate-owned validation runs
  with an explicit sanitized environment, and the installer rejects forbidden
  tracked or untracked source data before target mutation.
- **Release and CI hardening** — pull requests always produce the required
  safety check, third-party Actions are pinned to immutable commits, and
  release closeout requires an annotated exact-main tag plus a reviewed
  baseline range.
- **Verifiable release authenticity** — public installation now requires the
  GitHub immutable-release attestation for the exact
  `EnkratFlow/exocortex-template` release and an attested `SHA256SUMS` release
  asset before any downloaded installer or updater is executed.
- **Real tag-event verification** — the quick GitHub workflow now fetches the
  exact remote annotated tag object into an isolated ref namespace before
  validating it, covering GitHub checkout's peeled-tag event shape without
  weakening the direct-tag or baseline checks.

## [3.2.8] - 2026-08-05

### Changed

- **Plain-English execution contract** — agents now state the outcome, scope,
  exclusions, estimate, checks, and model routing before substantial work, and
  pause when a new long test, material estimate increase, or scope/risk change
  appears.
- **Lean cost-aware orchestration** — one accountable parent with no delegate
  is the default; delegation and independent review are added only for a
  concrete bounded need.
- **Right-sized verification** — documentation and event changes use focused
  checks, while the complete Exocortex safety suite runs once for an unchanged
  exact candidate instead of repeating on pull request, merged main, and tag.
- **One-decision AI installation/update** — one plain-language local-delivery
  decision can cover rehearsal, named-target apply, verification, completion
  record, and rollback while the displayed target and scope remain unchanged.

### Fixed

- **Recursive local memory** — approved file-changing tasks require one local
  completion event; `/save` remains manual for ordinary chat, newer events
  produce an explicit stale-Session-Context warning, and event recording no
  longer accepts or performs Session Context refresh authority. Refresh is a
  separate guarded protected-memory operation.
- **Append-only event collisions** — two events created in the same second now
  receive distinct filenames instead of overwriting the first event.
- **Stale event guidance** — removed obsolete automatic timers, Git-hook event
  creation, provider-specific behavior duplication, and implicit context
  regeneration from active documentation.

### Tests

- Added focused coverage for event uniqueness, event-helper context-refresh
  denial, explicit separate context refresh, freshness warnings, right-sized CI triggers, and
  the plain-English documentation contract.

## [3.2.7] - 2026-08-04

### Changed
- **AI-first public setup** — the README now starts with separate copy-paste
  prompts for a new installation and an existing-repository update instead of
  mixing those workflows with the advanced safety contract.
- **Memory-preserving update guidance** — the existing-repository prompt says
  explicitly that the current repository remains the target, a release clone
  is source-only, and project memory and local data must remain byte-for-byte
  unchanged.
- **Manual fallback and platform truth** — concise macOS, Linux, and WSL
  verification commands remain available, while Git Bash and native Windows
  shells remain clearly unsupported rather than being advertised without
  evidence.

### Tests
- Updated the active documentation contract to keep the public README concise
  while retaining all detailed installer, updater, collision, rollback, and
  platform invariants in the authoritative installation guide.

## [3.2.6] - 2026-08-03

### Fixed
- **Project-root memory references** — required project memory, session,
  decision, lesson, persona, and quick-reference paths now resolve explicitly
  from the project root. Optional generated session context is labeled as
  optional.
- **Authority-aware follow-up capture** — read-only work reports newly found
  tasks in chat and updates `.exocortex/TODO.md` only when the current task
  authorizes that local write.
- **Cost-aware CI triggers** — feature branches no longer run duplicate push
  and pull-request suites. Superseded runs cancel only within the same pull
  request, while `main` and version-tag runs use unique groups and retain their
  own evidence.

### Tests
- Revalidated generated command adapters, documentation and release-state
  contracts, complete checksums and file modes, and workflow structure. The
  complete Phase B suite remains the required GitHub CI gate before merge.

## [3.2.5] - 2026-08-01

### Fixed
- **Legacy adapter discovery** — updates now recognize 24 old Claude command
  wrappers, its legacy persona wrapper, and four obsolete Cursor rule files.
  Manifest-owned, byte-and-mode-matching files retire only after their current
  canonical replacement has been installed; customized or unknown files remain
  in place with a path-only collision finding.
- **Project-owned Cursor rules** — root `.cursorrules` is now safety-checked,
  included in update rehearsal and rollback evidence, and scanned for known
  obsolete command mechanics. Ordinary updates never copy, delete, normalize,
  or manifest-track it; an exact reviewed reconciliation is required to change
  it.

### Tests
- Added regression coverage for legacy Claude and Cursor retirement ordering,
  project-owned root Cursor guidance preservation, archival, and
  reconciliation-plan binding.

## [3.2.4] - 2026-08-01

Patch release closing a legacy session-context backup filename gap found while
preparing the first real existing-repository update.

### Fixed
- **Legacy backup-family protection** — the direct
  `.exocortex/SESSION_CONTEXT_BACKUP_*.md` family is now protected project
  data everywhere the exact `.backup` sidecar is protected: installation,
  manifests, update rehearsal, integrity inventories, reconciliation, and
  private restore archives. This does not broadly exempt arbitrary backup
  files.
- **Tracked legacy-sidecar warning** — the updater preserves already-tracked
  legacy sidecars and reports the condition without changing Git tracking.

### Tests
- Added legacy source/target preservation, manifest, tracking-warning,
  reconciliation-rejection, code-plane, and restore-archive regression
  coverage.

## [3.2.3] - 2026-08-01

Patch release closing a project-memory backup sidecar gap found during a
disposable existing-repository upgrade rehearsal.

### Fixed
- **Exact session-context backup protection** —
  `.exocortex/SESSION_CONTEXT.md.backup` is now protected project data. The
  installer never copies or manifest-tracks it; the safe updater excludes it
  from rehearsal, code-plane inventory, reconciliation, and private restore
  archives; and the reconciliation planner rejects it as an effect path.
- **Checksum and Git-ignore parity** — public checksum CI and the installed
  `.exocortex/.gitignore` use the same exact sidecar classification, preventing
  a later code-plane mismatch or accidental new Git tracking.
- **Tracked-sidecar warning** — when a project already tracks that optional
  sidecar, the updater reports the condition and preserves it. It never
  auto-untracks files or rewrites Git history.

### Tests
- Added source-sidecar, target-preservation, manifest, Git-ignore,
  reconciliation-rejection, and restore-archive regression coverage.
- Re-ran the full installer/update suite, Phase B protocol tests, and a
  disposable downstream-project reconciliation rehearsal with protected-data
  and archive checks.

## [3.2.2] - 2026-07-31

Patch release preventing project instruction files and customized command
surfaces from silently overriding the canonical Exocortex command contracts.

### Added
- **Explicit command-spec precedence** — `AI_START_HERE.md`, the bootstrap and
  command-system references, and the installed provider instruction adapters
  now state that `.exocortex/commands/<name>.json` is the sole command-flow
  behavior source beneath the entry contract. A conflicting project
  instruction is reported once and is never combined with the JSON flow.
- **Deterministic command-drift findings** — preserved customized authority
  paths and known stale root-instruction patterns are reported by path only.
  Dry runs surface `EXOCORTEX_COMMAND_RECONCILIATION_REQUIRED`; ordinary
  guarded apply stops before consuming its one-time capability until a
  reviewed target-specific reconciliation clears the finding.
- **Release-state closeout check** — `scripts/check-release-state.sh` verifies,
  without network access or repository mutation, that clean local `main`,
  cached `origin/main`, `v<VERSION>`, tag ancestry, packaged version, and the
  published `SHA256SUMS` digest agree.

### Changed
- **Exact public update source** — active installation and update guidance now
  pins `v3.2.2`, verifies the peeled release commit and published candidate
  digest, rehearses with `safe-update.sh --dry-run`, and keeps guarded apply a
  separate named-target action.
- **Release closeout procedure** — contributors must preserve a dirty primary
  checkout, fast-forward a clean local `main`, publish the exact release
  evidence, run the read-only closeout check, and verify a fresh tag clone.

### Tests
- Added command-authority collision, stale-guidance preservation,
  idempotency, pre-consumption denial, exact-tag documentation, tag/version
  CI, and read-only release-state regression coverage.

## [3.2.1] - 2026-07-29

Patch release fixing the existing-repository upgrade path, discovered during a
twelve-repository fleet rehearsal of 3.2.0. Clean installs were unaffected.

### Fixed
- **Legacy protected-scaffolding adoption, dry-run and apply** — a target
  predating `.exocortex/local` no longer fails `safe-update.sh` with
  "protected data changed in rehearsal", including the apply case where
  provisioning the apply capability itself creates a partial
  `.exocortex/local/protocol` tree: protected comparison of `.exocortex/local`
  now tracks runtime records (files) exactly while ignoring installer
  scaffolding directories, and empty protected directories adopted from the
  reviewed installer are content-verified bootstraps treated as absent in
  digest evidence and re-verified after apply. `.exocortex/.project-name` is
  deliberately NOT bootstrapped: project identity is owner-approved, never
  inferred (per `UPGRADE_MANIFEST.md`), so a legacy target must be seeded once
  with `init-project.sh` and the updater fails closed with that exact
  instruction otherwise.
- **Runtime editor worktrees excluded from the update surface at any depth** —
  `.claude/worktrees` (editor session state, whether a directory, file, or
  symlink, at any nesting depth) previously tripped the update-surface symlink
  guard, and on macOS bsdtar's unanchored `--exclude` patterns stripped a
  nested worktree's protected-named paths from the rollback archive while the
  root-anchored code-plane digest still counted them, failing archive
  reconstruction. The exclusion is now segment-matched identically across
  preflight scans, inventory digests, the rehearsal copy, the rollback archive
  and its member safety check, changed-path evidence, and the reconciliation
  planner's target-surface digest, so no form or depth of session worktree can
  block, skew, or leak into update evidence.

### Added
- Installer-suite regression tests: legacy scaffolding bootstraps in dry-run;
  a guarded apply succeeds on a legacy target whose capability created a
  partial protocol tree; a missing `.project-name` fails closed with the
  seeding instruction; symlinked and nested worktrees are absent from all
  rollback evidence; a non-directory `.claude/worktrees` never reaches the
  changed-path evidence.

## [3.2.0] - 2026-07-27

Historical release entries below preserve what earlier versions shipped. Their
installation commands and support claims are not current instructions; the
root `README.md`, `SECURITY.md`, and
`.exocortex/docs/AI_INSTALLATION.md` are authoritative.

This entry describes the packaged local release candidate. It does not prove
that a Git commit, tag, GitHub release, deployment, or template promotion
exists.

### Added
- **Provider-neutral entry and delivery protocol** — added
  `AI_START_HERE.md`, minute-scale Kanban/SDLC gates, model-neutral
  capability/risk/cost routing, public-v2 work items, one-writer authority,
  checkpoint/handoff separation, and deny-by-default external egress.
- **AI-guided installation and update** — added copy-paste clean-install and
  existing-repository prompts for coding agents with local filesystem and
  terminal access. The AI must pin and verify the template and rehearse before
  one named-target local apply.
- **Business-level approval envelopes** — human-facing decisions are now
  local delivery, publication, integration/rollout, and exact-target
  production/egress. Work-item bookkeeping, writer reservations, one-time
  technical capabilities, UAT recording, local handoffs, and writer release
  remain fail-closed internal mechanics instead of repeated owner prompts.
- **Safe existing-repository migration** — added complete protected-data
  inventory, hard-link denial, durable identity-verified private code-plane-only
  restore archives, complete changed-path evidence, guarded apply, retry,
  idempotency, exact post-apply rehearsal parity, live-fault rollback, and
  one-target-at-a-time rules.
- **Platform evidence matrix** — macOS is verified; Linux requires
  final-candidate CI; WSL requires Human UAT; Git Bash and native Windows remain
  unsupported.
- **Documentation contract tests** — active documentation now fails
  deterministically on obsolete manual-copy, credential-creation,
  remote-pipe-install, save-as-checkpoint, stale test-count, wrong upgrade-link,
  unsupported-platform, implicit-approval, or bundled-publication guidance.
- **Source-backed model registry** — added configured-official-source
  inventory, normalized advisory catalog, offline discovery validation,
  quarantine, exact-surface availability, source freshness and purpose checks,
  prospective baseline-versus-refreshed snapshot comparison, role-authorized
  fact merging, and digest-bound measured cost-per-success routing.
- **Target-specific update reconciliation** — added deterministic
  non-mutating plan preparation and the distinct one-time
  `apply_template_reconciliation` path for reviewed candidate adoption,
  reviewed objects, and managed retirements after ordinary update collisions.

### Changed
- **Provider-native command parity** — the 72 generated command adapters are
  now 24 portable Agent Skills, 24 Claude skills, and 24 dedicated Cursor
  skills. All remain thin, manual-only pointers to the canonical JSON commands.
- **Accepted provider visibility evidence** — Cursor Stable 3.12.30, Claude
  Desktop 1.24012.1 (0adcae), Kimi Code CLI 1.14.0, and Zed 1.12.0 stable.328
  built-in Agent each passed version-scoped native visibility UAT for all 24
  Exocortex entries. No command was executed during those checks.
- **Kimi surface distinction** — Kimi Desktop Work 3.1.3 is recorded separately
  as `failed` at 0/24. That result does not invalidate the verified Kimi Code
  CLI result.
- **Remaining evidence limits** — Codex and GitHub Copilot remain `compatible`;
  Codex selector UAT is pending and the passing Copilot client version was not
  captured. Cursor 3.6.21's earlier portable-adapter failure remains historical
  version-and-family evidence.
- **Windsurf status** — removed Windsurf from active/default support and
  installation because no installed version was available for Human UAT.
  Older Windsurf entries below remain historical release records.
- **Routing admission** — the packaged catalog contains public candidate facts
  only: zero eligible models and zero verified evaluation profiles. Admission
  requires a separately reviewed catalog update and fresh project-local
  current-surface availability evidence.

### Migration
- Preserved 26 earlier Cursor/GitHub retirement mappings and added 25 Windsurf
  retirements. Removal requires prior manifest ownership, byte equality, and
  the reviewed legacy text mode; customized or unknown files remain with
  `EXOCORTEX_ADAPTER_COLLISION_PRESERVED`.

### Tests
- Added deterministic provider-matrix, frontmatter, generated-path,
  pre-C1/C1 direct-update, collision-preservation, manifest-uniqueness, and
  idempotency coverage.
- Added source digest/purpose/freshness, partial observation, duplicate-key,
  cross-observation conflict, expiry-boundary, availability-version,
  quarantine, reconciliation-plan, and one-time exact-effect coverage.
- Added checksum-bound file-mode, source-topology, restrictive-umask,
  mid-copy fault containment, private archive, exact rollback, and pre- and
  post-consumption race coverage.

[3.3.0]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.3.0
[3.2.9]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.9
[3.2.8]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.8
[3.2.2]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.2
[3.2.7]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.7
[3.2.6]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.6
[3.2.5]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.5
[3.2.4]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.4
[3.2.3]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.3
[3.2.1]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.1
[3.2.0]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.2.0

## [3.1.9] - 2026-05-18

### Changed
- **Default Anthropic fallback model** — `.exocortex/scripts/check_keys.py`, `get_rightnow_memory.sh`, `get_shortterm_memory.sh`, `get_longterm_memory.sh`, and `_api_helpers.py` now default the Anthropic fallback to `claude-sonnet-4-6` instead of `claude-3-haiku-20240307`. The primary provider path (OpenAI `gpt-4o-mini`) is unchanged. Users who want the prior fallback can pin `ANTHROPIC_MODEL=claude-3-haiku-20240307` in `.exocortex/.env`.
- **Documentation** — `MEMORY_TIERS.md`, `docs/architecture.md`, `docs/implementation.md`, `docs/SUBCONSCIOUS_ARCHITECTURE.md`, and `docs/memory-system.md` now describe sonnet as the fallback.

### Upgrade Notes
- The Anthropic fallback costs roughly 3x more per call than the previous haiku default (sonnet ~$3/$15 per MTok input/output vs haiku ~$1/$5). The fallback only fires when no `OPENAI_API_KEY` is set or OpenAI returns an error. If you rely heavily on it, pin `ANTHROPIC_MODEL=claude-3-haiku-20240307` in `.exocortex/.env` to retain the prior cost profile.

[3.1.9]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.9

## [3.1.8] - 2026-05-12

### Fixed
- **`generate_context.sh` paths-with-spaces bug** — the event loop used `for FILE in $EVENTS` which word-splits on whitespace, so project paths containing a space (e.g. `My Project/.exocortex/events/...`) silently produced an empty SESSION_CONTEXT (event count correct, all event bodies blank). Switched to `while IFS= read -r FILE; ... done <<< "$EVENTS"` so spaced paths survive intact.

### Tests
- Added T19: installs into a project at a path containing spaces, writes an event with a canary string, runs `generate_context.sh`, and asserts the canary appears in `SESSION_CONTEXT.md`. Regression coverage for the word-split bug.

[3.1.8]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.8

## [3.1.7] - 2026-05-02

### Added
- **Safe update script** - added `scripts/safe-update.sh`, a customer-safe updater that creates a restore archive, rehearses the update in a temporary copy, verifies protected memory/data files are unchanged, shows the diff summary, and asks before applying the real update.

### Tests
- Added coverage that the safe updater can run in dry-run mode, creates a backup, preserves real project files, and does not apply changes without approval.

[3.1.7]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.7

## [3.1.6] - 2026-05-02

### Changed
- **README accuracy** - updated command counts, test-suite expectations, backlog flow, editor support, and Codex support wording.
- **Command system reference** - refreshed `.exocortex/COMMAND_SYSTEM.md` so it describes all 23 commands, editor-neutral JSON execution, backlog flow, and current adapter reality.

### Tests
- Added coverage that prevents stale README claims about "20 Workflow Commands", old 8-test output, missing Codex guidance, or missing unknown-IDE setup guidance from returning.

[3.1.6]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.6

## [3.1.5] - 2026-05-02

### Changed
- **Plan-orchestrate branching guidance** - softened the new branching/rollback section so it is recommended for production or team code-shipping phases, while solo/local/trivial work can stay on the current branch when that matches the user's workflow.
- **Plan-orchestrate testing guidance** - changed strict completion language into recommended acceptance criteria, with practical wording for coverage tooling, smoke checks, UI checks, and skipped layers.

### Tests
- Added coverage that prevents the public template from reintroducing hard direct-to-main bans, mandatory subagent push assumptions, or hard UI E2E requirements.

[3.1.5]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.5

## [3.1.4] - 2026-04-30

### Added
- **Other IDE adapter guidance** - added `.exocortex/docs/IDE_INTEGRATION_GUIDE.md` with a universal adapter prompt for Codex, Zed, VS Code, Cursor, Claude, Windsurf, and unknown AI-capable editors.
- **Installer onboarding output** - `install.sh` now prints the practical other-IDE setup instructions directly in the terminal instead of only pointing users to documentation.

### Tests
- Added coverage proving the IDE guide exists, installs into fresh projects, and the installer prints the copy-paste adapter prompt.

[3.1.4]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.4

## [3.1.3] - 2026-04-30

### Fixed
- **Save bridge cleanup** - removed the legacy "ask one question" save flow from the Claude save bridge. The bridge now delegates to `.exocortex/commands/save.json`, keeping the JSON command as the source of truth.
- **Save documentation cleanup** - updated `SNIPPETS.md` and `EVENT_SYSTEM_USAGE.md` so they describe the current autonomous event-based `/save` flow.

### Tests
- Added a regression test that fails if active save docs or bridge files reintroduce the legacy focus prompt.

[3.1.3]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.3

## [3.1.2] — 2026-04-30

### Fixed
- **`/ai-export` is now project-generic** — removed downstream-project-specific file names from `.exocortex/commands/ai-export.json`. The command now discovers the current project structure and exports evidence-backed architecture from files that actually exist in the installed repo.
- **Installer data-plane boundary hardened** — `install.sh` no longer copies or manifest-tracks project memory/state files from the public template. Existing user data remains untouched, and fresh installs receive blank local stubs where needed.
- **Public template data cleaned** — removed live template session context and release checkpoint events from the public install surface; only the example event remains.

### Security
- **User data preservation is now enforced by tests** — added coverage proving Exocortex data-plane files are not tracked in `.exocortex/.install-manifest`, reducing the risk that future template updates overwrite local memory, events, todos, lessons, or project state.
- **Template privacy guard added** — added coverage that prevents live session context or real event markdown files from shipping in the public template.

### Upgrade Notes
- If you installed a version where `/ai-export` mentioned project-specific files, rerun the installer from your project root after this release:
  use the exact pinned local release procedure documented in
  `.exocortex/docs/AI_INSTALLATION.md`. The former remote pipe-to-shell command
  is intentionally retired.
- The update preserves user-modified files and never overwrites `.exocortex/events/`, `.exocortex/SESSION_CONTEXT.md`, `.exocortex/TODO.md`, `.exocortex/LESSONS.md`, or `.exocortex/PROJECT_MEMORY.md`.

[3.1.2]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.2

## [3.1.1] — 2026-04-22

### Added
- **Model pins section** in `.cursor/rules/plan-orchestrate.mdc` — single source of truth table mapping named pins (`<ORCHESTRATOR>`, `<SCAFFOLDER>`, `<EXECUTOR>`, `<UI_IMPLEMENTER>`, `<TEST_WRITER>`, `<SAVE_FORMATTER>`, `<DOC_DRAFTER>`, `<DEEP_REVIEWER>`) to current model slugs. Bump a model in one place; every reference downstream picks it up. The Step 3 routing table is now an explicit duplicate view; the pin table wins on drift.

### Changed
- **Step 5b `/save` prompt template strengthened** — replaced the brief "Do NOT include any metadata block" guidance with a `CRITICAL FORMATTING RULES` block that enumerates every forbidden field (`<!-- Event Metadata -->`, `timestamp:`, `machine:`, `editor:`, `project:`, `branch:`), pins the file's first line to the `# Phase checkpoint —` header, and lists the five required sections explicitly. Materially reduces duplicate-metadata events when the haiku save subagent drafts an event body.
- **Step 5b `Task` example** now references `model=<SAVE_FORMATTER>` (with an inline current-value reminder) instead of the literal model slug, so future haiku-tier bumps need a single edit at the top of the rule.

[3.1.1]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.1

## [3.1.0] — 2026-04-22

### Added
- **Plan-orchestrate rule** (`.cursor/rules/plan-orchestrate.mdc`) — a global Cursor rule that decomposes plan-class work into named phases, delegates each phase to the cheapest model that can do the job (composer-2-fast for mechanical edits, gpt-5.3-codex for tests/feature code, claude-4.5-haiku-thinking for docs, claude-4.6-sonnet-medium-thinking for tricky debugging), and keeps Opus for orchestration and review. Typical cost saving: 3-5x versus all-Opus.
- **Auto-save phase hook** (`.cursor/hooks.json` + `.cursor/hooks/auto-save-phase.sh`) — a `subagentStop` hook that detects a phase subagent (description matches `Phase N: ...` or `phase-N-...`) and injects a follow-up message telling the parent agent to run `/save` before the next phase. Non-phase subagents are silently ignored.
- **`VERSION` file** at the repo root — single source of truth for the template version. `install.sh` reads it to show `<old> → <new>` during updates and writes `.exocortex/.version` so future runs can compare.
- **`WHATSNEW.md` print block** in `install.sh` — if the template ships a `WHATSNEW.md`, the installer prints it after a successful install/update so users see what's new immediately.
- **`EXOCORTEX_LOCAL_SOURCE` env var** — when set to a local template directory, `install.sh` copies from that directory instead of cloning. Useful for offline installs, vendoring, and the batch updater.
- **Batch updater** (`scripts/update-all-repos.sh`) — walks a root directory, finds every `.exocortex/`-bearing project, optionally prompts before each (`--yes` to skip prompts, `--dry-run` to list only), skips dirty git trees, and runs `install.sh` per repo using `EXOCORTEX_LOCAL_SOURCE`. Useful for keeping many projects on the same template version.
- **Tests T09 and T10** in `tests/run_tests.sh` — T09 verifies hooks are copied and executable on fresh install; T10 verifies a user-modified hook script is never overwritten on re-install.

### Changed
- **`install.sh` `.cursor/` handling** — now copies `.cursor/hooks/` (manifest-aware merge) and `.cursor/hooks.json` (manifest-aware single-file merge), and runs `chmod +x` on every `.sh` under `.cursor/hooks/` after the merge.
- **Optional global install** — `install.sh` now prompts during fresh installs whether to copy `plan-orchestrate.mdc` and the hook files into `~/.cursor/` so they apply to non-exocortex projects too. Skipped silently if the global rule is already installed or stdin isn't a TTY.
- **Test helper `tests/helpers.sh::run_install`** — snapshot now layers HEAD → staged → unstaged → untracked-but-not-gitignored so new files added in the working tree (but not yet `git add`ed) are visible to the test suite. Required for shipping new files like the hooks.
- **`.github/workflows/checksums.yml`** — `paths:` trigger and `sha256sum` invocation now include `.cursor/hooks/**`, `.cursor/hooks.json`, and `VERSION` so integrity coverage stays in sync with what `install.sh` actually copies.

### Security
- Integrity check in `install.sh` (added in a previous release, expanded here) now verifies the new hook files against `SHA256SUMS` before any copy step runs.

[3.1.0]: https://github.com/EnkratFlow/exocortex-template/releases/tag/v3.1.0
