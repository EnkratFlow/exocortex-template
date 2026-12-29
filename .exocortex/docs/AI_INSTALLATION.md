# Install or update Exocortex with a coding AI

> Candidate 4.1.0 adds optional project scorecards and Solo/Swarm execution modes to the
> 4.0 scoped task memory and customization-aware selected updates. Use it
> only after its authenticated release exists; never install from this branch.

This is the provider-neutral operator contract for asking a coding AI to
install or update Exocortex in a local repository. It does not grant authority.
The AI must have local filesystem and terminal access to the target repository.
A chat-only assistant or a provider menu that can only discuss files cannot
perform an installation.

The AI uses the same pinned `install.sh` and `scripts/safe-update.sh` paths as a
human operator. It does not invent a provider-specific installer, fetch
`latest`, pipe a remote script into a shell, read credentials, change a global
editor home, or combine installation with Git publication.

For every manual command, `.exocortex/commands/<name>.json` is the sole
command-flow behavior source beneath `AI_START_HERE.md`. Project/provider
instructions may point to it but cannot restate or override it. If they
conflict, report the deviation in one line and follow the JSON without
combining the conflicting instructions.

## Acquire an exact GitHub release

The release notes must publish the exact tag, its peeled 40-character commit
SHA, the SHA-256 of that tag's `SHA256SUMS`, and the owner-selected signature or
attestation evidence with its documented trust identity. The SHA and digest
prove byte consistency but do not independently prove owner authenticity when
the repository, tag, release notes, and digest share one trust domain.

Version 4.1.0 selects GitHub's immutable-release attestation for the exact
trust identity `github.com/EnkratFlow/exocortex-template`. The release publishes
`SHA256SUMS` as an attested asset. Public installation remains blocked unless
both `gh release verify` and `gh release verify-asset` succeed and the attested
asset is byte-for-byte identical to the exact tag's manifest. The acquisition
and consistency checks are:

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
if command -v shasum >/dev/null 2>&1; then
  shasum -a 256 /tmp/exocortex-template-v4.1.0/SHA256SUMS
else
  sha256sum /tmp/exocortex-template-v4.1.0/SHA256SUMS
fi
)
```

Compare both outputs with the release notes and stop on either mismatch. Require
`gh release verify` to succeed; that successful verification proves the release
exists and is immutable. If either verification is absent, fails, or does not
match the documented trust identity, stop before executing repository code.
Never replace the exact tag with `main`, `latest`, another mutable reference, or
an unattested manifest. Only after all checks pass may that clone become
`<absolute-pinned-template-path>` in the prompts below.

Use the SHA-256 computed from the verified downloaded asset—not mutable
release-note text—as the approved candidate digest. The release-note value is
only an additional cross-check.

If an immutable release is suspected or confirmed to be compromised, treat it
as revoked and stop using it. The repository owner must remove the compromised
release, permanently retire that tag name, and publish a corrected higher patch
version. Never reuse the compromised version or tag.

An immutable release can be removed after an earlier preflight. Immediately
before the first candidate-owned script runs, repeat `gh release verify`,
`gh release verify-asset` against the retained downloaded manifest, and the
byte-for-byte comparison with the exact tag. Failure means the release is
unavailable, revoked, or mismatched; stop without executing candidate code.

## Local prerequisites

Public release acquisition requires a GitHub CLI version that supports
`gh release verify` and `gh release verify-asset`. The current installer and
updater require Bash 3.2+, Python 3.9+, `shasum` or
`sha256sum`, `awk`,
`tar`, `find`, `grep`, `sed`, `sort`, `mktemp`, `diff`, `cp`, `mv`, `chmod`,
`mkdir`, `rm`, `basename`, `dirname`, `cat`, `date`, `tr`, and `wc`. Git is
required to acquire, pin, and inspect the template revision; the installer and
updater do not invoke Git. `rsync` is optional because the installer has a
`tar` fallback, while `tar` remains mandatory for safe-update restore archives.
The guarded apply uses `fcntl` on Unix and `msvcrt` on native Windows. Deterministic
repository verification additionally uses `rg` and the dependencies of the
target application's own tests; `rg` is not an install/update runtime
dependency.

Python is a runtime dependency of Exocortex's memory and update tools, regardless
of the target project's language. The current release does not include a Python
runtime or maintain the computer's Python installation. Bundled-runtime delivery
is planned but is not part of this installation procedure.

The AI must inventory these command names and versions during read-only
preflight. A missing prerequisite blocks installation; it does not authorize
the AI to install packages or substitute an untested tool.

## Platform status

| Environment | Status | Boundary |
|---|---|---|
| macOS with Bash and the documented Unix tools | `verified` | Current local deterministic and disposable-target evidence |
| Linux | `compatible` | The complete GitHub safety suite passed on Ubuntu for the merged 3.2.9 hardening change; operator-environment rehearsal is still required |
| Windows through WSL | `human_uat_pending` | Use only after the exact WSL environment passes the same bounded rehearsal |
| Native Windows through Git Bash | `compatible` | Git for Windows and native Python; exercised by Windows CI |
| PowerShell using `scripts/windows.ps1` | `compatible` | Launches the same shared Git Bash installer and updater |

Native Windows support uses Git for Windows, not WSL. The PowerShell launcher
forwards the same update arguments and preserves every approval and preservation
check. Do not stop merely because `fcntl` is absent on Windows. It is not the
Windows locking backend. Python's Windows file handles protect protocol input
paths, and Windows directory flushing replaces Unix directory `fsync` calls.

### Windows PowerShell and Git Bash

Keep the target project and its existing GitHub remote on this computer. Clone
only the public Exocortex template as the update source. There is no need to
move a project to another account or machine. Use Windows PowerShell 5.1 or
PowerShell 7, Git for Windows, Python 3.9+ and GitHub CLI with `release verify`
and `release verify-asset`. Check their versions before proceeding. Run Python
protocol commands with `python` if that is the installed Windows executable
name.

`scripts/windows.ps1` finds Git Bash beside `git.exe`, in the usual Git for
Windows and PortableGit folders, or on PATH. MinGit has no Bash, so install
Git for Windows or PortableGit, or set `EXOCORTEX_BASH` to its `bin\bash.exe`.
The launcher also resolves a real Python 3.9+ (`EXOCORTEX_PYTHON`, then
`python`, `python3`, `py -3`) and passes it to the shared scripts. The
Microsoft Store `python3` alias never counts.

Git for Windows defaults to `core.autocrlf=true`, which rewrites line endings
and makes every installed file look edited. Before updating, commit your own
changes, run `git config core.autocrlf false` in the target project, then run
`git checkout -- .exocortex` so the files match their committed bytes. A
`.gitattributes` line `* text=auto eol=lf` achieves the same for every clone.

#### Windows download and verification

Run the following blocks in the **same PowerShell window**. They acquire a
source and verification evidence only; they do not install or update a project.
Use a short, private local staging directory outside both your target project
and cloud-synced folders. The example creates a fresh directory in local app
storage and never reuses a previous download. Do not share or modify it while
verification or installation is running.

Read the [v4.1.0 release notes](https://github.com/EnkratFlow/exocortex-template/releases/tag/v4.1.0)
and copy the **peeled commit SHA** and **SHA-256 of SHA256SUMS** when prompted.
Those comparisons supplement the required cryptographic release/asset checks;
release-note text alone is not proof of authenticity.

```powershell
$ErrorActionPreference = 'Stop'
$ExoRepo = 'github.com/EnkratFlow/exocortex-template'
$ExoTag = 'v4.1.0'
$ExoExpectedCommit = (Read-Host 'Peeled commit SHA from the release notes').Trim()
$ExoExpectedDigest = (Read-Host 'SHA-256 of SHA256SUMS from the release notes').Trim()
if ($ExoExpectedCommit -notmatch '^[0-9a-fA-F]{40}$' -or
    $ExoExpectedDigest -notmatch '^[0-9a-fA-F]{64}$') {
    throw 'Supply the complete commit SHA and manifest SHA-256.'
}

# PowerShell 5.1 does not throw for every failed native command automatically.
function Invoke-ExoNative {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program failed; stop here." }
}

Invoke-ExoNative -Program 'gh' -Arguments @('release', 'verify', $ExoTag, '-R', $ExoRepo)
$ExoStage = Join-Path $env:LOCALAPPDATA ('Exocortex/verify-' + [guid]::NewGuid().ToString('N'))
$ExoAssets = Join-Path $ExoStage 'assets'
$ExoSource = Join-Path $ExoStage 'source'
New-Item -ItemType Directory -Path $ExoAssets | Out-Null
Invoke-ExoNative -Program 'gh' -Arguments @('release', 'download', $ExoTag, '-R', $ExoRepo, '--pattern', 'SHA256SUMS', '--dir', $ExoAssets)
$ExoAsset = Join-Path $ExoAssets 'SHA256SUMS'
Invoke-ExoNative -Program 'gh' -Arguments @('release', 'verify-asset', $ExoTag, $ExoAsset, '-R', $ExoRepo)
Invoke-ExoNative -Program 'git' -Arguments @('-c', 'core.autocrlf=false', 'clone', '--branch', $ExoTag, '--depth', '1', 'https://github.com/EnkratFlow/exocortex-template.git', $ExoSource)

function Assert-ExoRelease {
    # Repeat live verification immediately before every candidate-owned command.
    Invoke-ExoNative -Program 'gh' -Arguments @('release', 'verify', $ExoTag, '-R', $ExoRepo)
    Invoke-ExoNative -Program 'gh' -Arguments @('release', 'verify-asset', $ExoTag, $ExoAsset, '-R', $ExoRepo)
    $assetBytes = [System.IO.File]::ReadAllBytes($ExoAsset)
    $sourceBytes = [System.IO.File]::ReadAllBytes((Join-Path $ExoSource 'SHA256SUMS'))
    if ([Convert]::ToBase64String($assetBytes) -cne [Convert]::ToBase64String($sourceBytes)) {
        throw 'Source manifest differs from the attested release asset.'
    }
    $digest = (Get-FileHash -LiteralPath $ExoAsset -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($digest -ne $ExoExpectedDigest.ToLowerInvariant()) { throw 'Manifest digest differs from release notes.' }
    $head = Invoke-ExoNative -Program 'git' -Arguments @('-C', $ExoSource, 'rev-parse', 'HEAD')
    $tagCommit = Invoke-ExoNative -Program 'git' -Arguments @('-C', $ExoSource, 'rev-parse', ($ExoTag + '^{commit}'))
    if ($head -ne $ExoExpectedCommit -or $tagCommit -ne $ExoExpectedCommit) {
        throw 'Source HEAD/tag differs from the selected release commit.'
    }
    Write-Host "Verified $ExoTag; manifest SHA-256: $digest"
}
Assert-ExoRelease
```

The LF-only clone avoids Windows line-ending changes invalidating release
checksums. Any failed native command, missing file or mismatch stops this block.
Do not continue to an install/update block after an error. Do not substitute a
mutable branch for the release. A later session must repeat the acquisition and
verification procedure rather than infer success from a saved console message.

#### Windows existing-project update

In that same window, select the **existing project** (not `$ExoSource`). The
recovery directory must remain outside both source and target. A preview writes
a recovery archive and rehearsal, but leaves the real target unchanged:

```powershell
Set-Location -LiteralPath (Read-Host 'Full path to the existing target project')
$ExoBackups = Join-Path $ExoStage 'backups'
Assert-ExoRelease
& "$ExoSource/scripts/windows.ps1" update --backup-dir $ExoBackups --dry-run
if ($LASTEXITCODE -ne 0) { throw 'Preview failed; do not apply.' }
```

For the approved apply, repeat `Assert-ExoRelease` immediately before invoking
the same launcher with `--apply` and the exact capability, work item, request and
executor arguments from the **Guarded apply contract** below. A preview does not
supply those values or authorize apply. The coding agent prepares the records
under the accepted update decision; do not require another human decision for
each internal record. Existing customizations require exact reconciliation when
the preview reports collisions. Installation never commits or pushes changes.

#### Windows new-project installation

For a **new project with no Exocortex installation**, choose the approved clean
isolated Git worktree and a fresh disposable HOME under the private staging
folder. Restore the original process HOME even if installation fails:

```powershell
Set-Location -LiteralPath (Read-Host 'Full path to the approved new-project worktree')
$ExoProjectName = Read-Host 'Project name'
$ExoInstallHome = Join-Path $ExoStage ('install-home-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $ExoInstallHome | Out-Null
$ExoPreviousHome = $env:HOME
try {
    $env:HOME = $ExoInstallHome
    Assert-ExoRelease
    & "$ExoSource/scripts/windows.ps1" install $ExoProjectName
    if ($LASTEXITCODE -ne 0) { throw 'Installation failed; preserve evidence and stop.' }
} finally {
    if ($null -eq $ExoPreviousHome) { Remove-Item Env:HOME -ErrorAction SilentlyContinue }
    else { $env:HOME = $ExoPreviousHome }
}
```

This uses a temporary process environment; it does not change your account's
home directory or authorize publication. Follow the clean-install rehearsal
and acceptance requirements later in this guide before using the result.

#### Windows Git Bash alternative

PowerShell execution policy remains under the computer owner's or organization's
control. If it blocks the local launcher, use the same shared scripts from an
approved Git Bash terminal; do not alter or bypass a managed execution policy.
The [README CLI fallback](../../README.md#cli-fallback) contains the Bash sequence.
On Windows, add `-c core.autocrlf=false` to its `git clone` command, use
`sha256sum` for the digest step, and express drive paths as `/c/...` rather than
PowerShell's `$env:...` syntax. Use a local short target path outside OneDrive.
WSL is a separate, still-pending support path; it is not required for native Windows.

### Corporate networks and Zscaler

If release verification fails on a managed network, stop acquisition/installation
at that step and retain a **redacted** error. Ordinary work in an already installed
project can continue; a network failure does not establish that its version is
current or that a downloaded update is authentic. This guide does not install a
proxy, change certificate stores, disable Zscaler or enable an offline trust mode.

| Symptom | Next step |
|---|---|
| Certificate-chain or unknown-authority error | Ask IT for the approved inspection CA and configuration for the failing tool's trust store. Browser success does not prove Git, GitHub CLI and Python share its trust configuration. |
| Proxy authentication required (407) | Use IT's approved proxy/authentication setup. Do not paste proxy credentials into commands, logs, this repository or a support chat. |
| Access denied (403), block page, or timeout | Distinguish GitHub permissions/rate limits from network policy. Give IT the failing command and destination hostname, with sensitive details removed; request access through the approved route. |
| `release verify` is unavailable | Check GitHub CLI supports both verification commands; upgrade it through the approved software process. |
| Release/asset attestation or checksum fails after connectivity works | Stop. Diagnose the exact release and asset; certificate changes do not repair an invalid attestation. |

Zscaler's [application trust-store guidance](https://help.zscaler.com/zia/adding-custom-certificate-application-specific-trust-store)
explains how organization-approved CA certificates are configured for different
tools. Ask IT which procedure applies; keep company certificates, proxy addresses
and credentials out of the public template. Do not turn off TLS verification or
substitute a bare checksum for release authentication.

If direct access is prohibited, discuss an IT-approved distribution channel.
GitHub documents [offline artifact-attestation verification](https://docs.github.com/en/actions/how-tos/secure-your-work/use-artifact-attestations/verify-attestations-offline),
but that needs signed bundles and trusted roots acquired through a trusted route.
It is **not supported as a replacement** for this template's live immutable-release
verification contract. Offline checks cannot establish current revocation status.
A future offline installer needs its own reviewed trust design; do not skip the
existing checks to improvise one.

### Windows target locations and retries

Update a project from a local folder with a short path. A target whose
`.exocortex` files are Windows reparse points (OneDrive or another
cloud-synced folder) or whose path leaves under about 120 characters of
headroom is rejected before any backup with
`EXOCORTEX_CLOUD_SYNCED_TARGET` or `EXOCORTEX_TARGET_PATH_TOO_LONG`. Clone
the repository to a local short path, update and commit there, then pull the
commit back.

`AI_START_HERE.md`, `.exocortex/AI_BOOTSTRAP.md`, `.exocortex/COMMAND_SYSTEM.md`
and generated command skills are template command authority: a reconciliation
may adopt the candidate but cannot keep a reviewed customized copy. Move
project-specific guidance into `.exocortex/PROJECT_MEMORY.md`. Only
`.exocortex/commands/*.json` accepts a reviewed object.

An executor registration that has expired, was revoked, or uses another adapter
version is never silently rebound. Retry a failed attempt with a new
`executor_id`; the old entry remains as audit history.

## Before pasting a prompt

1. Open the exact target repository in a coding agent with local terminal
   access, such as Codex, Claude Code, Cursor, GitHub Copilot coding tools, Zed's
   built-in Agent, or Kimi Code CLI.
2. Identify the exact reviewed Exocortex template Git SHA. Never request
   `latest` or an unpinned branch.
3. Obtain the separately reviewed SHA-256 of that revision's `SHA256SUMS`.
   Its checksum-listed `FILEMODES` inventory binds normalized `0644`/`0755`
   source permissions and must validate before target mutation.
   The AI may recompute and compare it, but it must not choose and approve the
   digest on the owner's behalf.
4. For an existing repository, decide where an external disposable backup and
   rehearsal can be created.

Provider command-menu visibility is not installation authority. The same
read-only preflight and approval boundary applies to every provider.

## Human-facing installation decisions

Installation or update uses one local business decision after read-only
preflight. The displayed `local_delivery` outcome binds one exact pinned
candidate, target repository/worktree and base, expected paths or reviewed
reconciliation plan, disposable rehearsal, failure containment, rollback,
verification, one local completion record, and writer release.

After acceptance, the AI rehearses first. It continues to the named target
without another human prompt only when the target, base, candidate digest,
path/plan set, operation class, risk, intended outcome, and verification still
match. A collision, failed safety check, or material mismatch stops the work
and returns one plain-English explanation and revised proposal.

Work-item creation, missing-default bootstrap, executor registration, writer
reservation/release, one-time technical capabilities, transaction records,
eligible checkpoints, evidence files, and the permitted local handoff are
internal safety mechanics. The AI must not ask the human to approve them one
by one after the applicable business decision is accepted.

The guard still fails closed on a changed target, base, candidate digest,
path/plan set, operation class, risk, verification boundary, expiry, or
ambiguous prior effect. Such a mismatch requires one replacement business
decision. Local delivery never authorizes Git publication, merge,
release/deployment, service action, external synchronization, template
promotion, or another live-repository rollout.

## Copy-paste prompt: clean installation

Replace every angle-bracket placeholder before approval. It is acceptable to
give the AI the target path first and let it report the other exact values
during read-only preflight.

```text
Prepare a read-only Exocortex clean-install preflight for this repository.

Target repository: <absolute-target-path>
Pinned template source: <absolute-local-template-path>
Approved template Git SHA: <40-character-sha>
Approved SHA-256 of verified SHA256SUMS asset: <64-character-digest>

Read the pinned template's .exocortex/docs/AI_INSTALLATION.md and
AI_START_HERE.md. Confirm the exact target, target Git branch and HEAD, dirty
state, platform, template SHA, manifest digest, expected code-plane paths,
pre-existing path collisions, and disposable rehearsal location. Do not read
or display .env or credential values. Do not change the target, HOME, global
editor state, services, providers, Git index, remotes, or external systems.
Immediately before the first candidate-owned script runs, repeat the live
release verification, downloaded-asset verification, and byte comparison from
this guide; do not rely on an earlier preflight.

Explain the disposable rehearsal and failure-containment plan, the exact files
expected to change, the tests that will run with their expected duration, and
the later business gates. Stop and ask once for my complete local-install
decision. If I accept, rehearse first and continue to the named target only
while every displayed scope and safety fact still matches. Do not commit,
push, open a PR, merge, deploy, synchronize, or promote.
```

After the AI reports the exact preflight, the owner may approve the complete
local installation in plain language. A bare “yes” without the displayed
candidate, target snapshot, expected effect, and verification is not approval
for installation, Git, or outward action. The AI then:

1. inventories only the manifest-defined install surfaces and known collision
   paths. It may hash approved non-secret regular files on those surfaces, but
   must exclude `.env`, credential-bearing content, raw user/project data, and
   every unapproved path. A symlink on an install surface blocks the rehearsal;
2. creates a sanitized disposable fixture containing only the approved
   non-secret install surfaces and known collisions, plus a fake `HOME`;
3. verifies the pinned template SHA, approved `SHA256SUMS` digest, complete
   checksums, and checksum-bound `FILEMODES` inventory;
4. in one disposable fixture, injects an unsafe symlink or path-type collision
   that the installer must reject before target mutation;
5. in another disposable fixture, injects a controlled write failure after at
   least one install copy. It proves all partial changes stayed inside that
   disposable fixture, then quarantines or discards it and recreates from the
   clean baseline. If this mid-copy containment cannot be demonstrated, the
   platform fails the rehearsal;
6. runs the installer in a fresh disposable target twice;
7. proves approved pre-existing files and fake/global state were preserved;
8. reports exact changed paths and deterministic test evidence;
9. confirms the named-target facts still match the accepted preflight; if they
   do not, it stops with a revised proposal;
10. internally creates the worktree authority, installs and verifies only in
    the isolated worktree, records one completion event, releases the writer,
    and stops; and
11. leaves publication, integration/rollout, and production/egress as later
    business decisions.

A clean installation has no updater restore archive and the current installer
writes in place. Its rollback boundary is therefore isolation: a partial
failure is contained by quarantining or discarding the isolated fixture or
worktree and recreating it from the approved clean Git base. Direct installation
into a shared or primary checkout remains unsupported until the installer has a
tested atomic commit or target-specific restore mechanism.

Inside the accepted local-install decision, the underlying local command on
macOS or a verified Linux/WSL environment is:

```bash
cd <absolute-approved-isolated-worktree-path>
HOME=<absolute-disposable-home> \
EXOCORTEX_LOCAL_SOURCE=<absolute-pinned-template-path> \
EXOCORTEX_CANDIDATE_DIGEST=<sha256-computed-from-verified-release-asset> \
  bash <absolute-pinned-template-path>/install.sh "<project-name>"
```

The fake `HOME` is mandatory for the rehearsal. The approved real-target action
must still avoid global editor-home changes.

## Copy-paste prompt: existing-repository update

```text
Prepare a read-only Exocortex safe-update preflight for this repository.

Target repository: <absolute-target-path>
Pinned template source: <absolute-local-template-path>
Approved template Git SHA: <40-character-sha>
Approved SHA-256 of verified SHA256SUMS asset: <64-character-digest>
Disposable backup root: <absolute-path-outside-target-and-template>

Read the pinned template's .exocortex/docs/AI_INSTALLATION.md,
AI_START_HERE.md, and .exocortex/docs/UPGRADE_MANIFEST.md. Confirm the target
Git state, installed Exocortex version and manifest, platform, template SHA and
digest, full protected-data inventory, expected migration paths, collision
behavior, and rollback method. Never read or display .env or credential values.
Immediately before the first candidate-owned script runs, repeat the live
release verification, downloaded-asset verification, and byte comparison from
this guide; do not rely on an earlier preflight.
Report presence and path type only for the required legacy protected defaults
listed below. If any is absent or the wrong path type, stop before dry run and
include the exact missing-default bootstrap in the disposable-rehearsal
envelope; do not create it implicitly.

Plan the updater's built-in dry run with fake HOME and no network. It must hash
protected paths before and after, print the complete sorted changed-path list
and its digest, and leave the live repository untouched. State explicitly that
one --dry-run does not apply the update, run application tests, prove a
post-apply zero-change rerun, or restore the archive. Those are separate
deterministic checks inside the rehearsal described below. Stop and ask once
for my complete local-update decision. If I accept, rehearse first and continue
to the named target only while every displayed scope and safety fact still
matches. Do not commit, push, open a PR, merge, deploy, synchronize, or
promote.
```

The dry run also classifies command-contract drift. A preserved customized
command specification, canonical entry/bootstrap file, or generated command
adapter emits `EXOCORTEX_COMMAND_AUTHORITY_COLLISION_PRESERVED`. Known obsolete
command mechanics in a preserved root instruction file emit
`EXOCORTEX_STALE_COMMAND_GUIDANCE_PRESERVED`. Either condition produces
`EXOCORTEX_COMMAND_RECONCILIATION_REQUIRED`; an ordinary live apply must stop
before capability consumption and use the target-specific reconciliation
workflow.

The root `.cursorrules` file is project-owned. It is safety-checked, included
in disposable-rehearsal and rollback evidence, and retained byte-for-byte by
ordinary installation and update. It is never copied from the template,
deleted, normalized, or added to the install manifest. Known obsolete command
guidance there is reported by path only and requires the same target-specific
reconciliation; only an exact reviewed reconciliation plan can intentionally
replace or retire it.

## Legacy protected-default preflight

Before any existing-repository dry run, confirm these protected prerequisites
with non-following path metadata without reading project-memory content. Every
file prerequisite must be a real regular file, never a symlink:

- `.exocortex/.project-name`;
- `.exocortex/SESSION_CONTEXT.md`, `TODO.md`, `LESSONS.md`,
  `PROJECT_MEMORY.md`, and `OPEN_DECISIONS.md`;
- `.exocortex/control/INTERRUPTS.md`, `BACKLOG.md`, and `ROADMAP.md`;
- `.exocortex/control/EXECUTOR_REGISTRY.json` and
  `EXTERNAL_SYNC_POLICY.json`; and
- `.exocortex/events` and `.exocortex/control` as real directories, never
  symlinks; and
- `.exocortex/local/protocol/{capabilities,transactions,descriptors,payloads,audit}`
  as real directories, never symlinks.

An older installation may lack some of this scaffolding.
`.exocortex/.project-name` is not generic: its exact
project-specific value must be supplied and approved by the owner, and it is
never created or inferred by the updater. Seed it first (for example via
`init-project.sh` with the approved name), or the update fails closed and
prints the missing path with that instruction. Empty scaffolding directories and the exact
reviewed defaults emitted by the pinned candidate's `install.sh`
`ensure_data_stubs` function (including an empty read-only registry and
deny-by-default policy) are the only protected content the update may adopt:
each is content-verified against the reviewed defaults during rehearsal and
verified again after apply, and anything else fails closed. Stop and show the
exact missing-path list and directory types before seeding.
When that value is initialized, the helper uses a private same-directory
temporary file, exact `0644` mode, file fsync, no-replace publication, and
directory fsync. Caught failures remove only the inode created by that
invocation. A crash may leave a private temporary file, but it cannot expose a
partially written final `.project-name`; review any residue before retrying.

### Existing Git-tracked backup sidecars

`.exocortex/SESSION_CONTEXT.md.backup` and the direct legacy family
`.exocortex/SESSION_CONTEXT_BACKUP_*.md` are optional protected project data,
not required legacy defaults. The classification is deliberately narrow; it
does not broadly exempt arbitrary backup files. Git-ignore rules affect only files Git does not
already track. Before a dry run, inspect their tracking metadata without
reading their content:

```bash
git ls-files -- .exocortex/SESSION_CONTEXT.md.backup \
  '.exocortex/SESSION_CONTEXT_BACKUP_*.md'
```

If the command lists either form, that sidecar is already tracked. The updater
emits `EXOCORTEX_TRACKED_PROTECTED_SIDECAR` for the exact sidecar or
`EXOCORTEX_TRACKED_LEGACY_SESSION_CONTEXT_BACKUP` for legacy sidecars,
preserves the files, and never changes Git tracking. Removing an existing
sidecar from the Git index or history is a separate owner-approved cleanup
decision; an installation or update must never
perform it automatically.

Inside the accepted local-update envelope, create only absent paths in
disposable state; never overwrite an existing path or read/copy real memory
into the fixture. Recheck path types with non-following metadata, then start
the dry run. The named-target apply may internally repeat only the same
reviewed bootstrap against the exact target and only while the accepted scope
still matches.

The AI may run this dry run only after the local-update decision:

```bash
cd <absolute-target-path>
bash <absolute-pinned-template-path>/scripts/safe-update.sh \
  --template <absolute-pinned-template-path> \
  --candidate-digest <sha256-computed-from-verified-release-asset> \
  --backup-dir <absolute-disposable-backup-root> \
  --dry-run
```

The live target remains unchanged. The owner reviews:

- the complete changed-path list and its digest;
- protected-data before/after hashes;
- adapter collision and managed-retirement results;
- whether the named-target facts still match the accepted local-update
  decision. Executor, reservation, and one-time capability details remain
  available as audit evidence but are not separate human decisions.

## Complete disposable update evidence

`safe-update.sh --dry-run` creates one unique private `0600` code-plane-only
restore archive and performs one internal installation rehearsal. The backup
root must be owner-controlled and not group/world writable; writable ancestors
must be sticky. Before any capability can be consumed, the updater verifies
the archive's reserved inode, single-link state, mode, digest, safe contents,
fsync durability, and exact reconstruction of the prior code plane. Protected
project data, local authority state, and editor session worktrees
(`.claude/worktrees` at any depth, which are runtime state outside the update
surface) are excluded from the archive and from code-plane or changed-path
evidence. Protected files are compared separately through non-revealing
protected-plane digests. The command does not run the target application's
test suite, apply the update, rerun after apply, or perform a restore. An AI
must not claim those results from the dry-run command alone.

Before proposing a real-target apply, use a newly created disposable snapshot
of the exact repository revision and perform these separately observable steps:

1. Record the baseline code-plane and protected-data hashes.
2. Run `safe-update.sh --dry-run` and preserve its complete changed-path list,
   digest, and restore archive.
3. In separate disposable fault fixtures, exercise the deterministic integrity
   and target-race failures required by
   [the upgrade contract](UPGRADE_MANIFEST.md). Require byte-identical target
   state and the expected fail-closed capability state after each
   pre-consumption rejection.
4. In another disposable snapshot, use a one-time disposable-QA capability and
   a live-only controlled write failure after the capability is consumed and at
   least one apply copy occurs. On a copy of that partially mutated target,
   preserve the protected plane, remove the mutable code plane, restore the
   captured archive, and require added paths to disappear and the baseline path
   types, bytes, modes, and protected-data hash to return. Prove the consumed
   capability remains consumed and cannot be replayed, and record that a fresh
   capability would be required for retry.
5. In a fresh disposable snapshot with a fresh internally derived
   disposable-QA capability under the same rehearsal envelope, run the guarded
   apply command below successfully.
6. Recompute protected-data hashes and run the repository's applicable tests.
7. Run `safe-update.sh --dry-run` again with the same pinned candidate. Require
   a zero-path change set and the SHA-256 of the empty path list.
8. In a second disposable snapshot, exercise the operating-system-specific
   restore procedure using the captured archive. Compare the restored
   code-plane hash with the baseline and require protected data to remain
   unchanged.
9. Confirm that all `.exocortex/local` authority and evidence paths, including
   capabilities and transactions, were excluded from the archive. Restoration
   must not replace or reactivate a consumed, missing, expired, or revoked
   capability.

The AI must show the exact target-specific restore commands and validated
directories before executing them. This guide intentionally provides no broad
recursive deletion command. A platform without a verified restore procedure
cannot pass this evidence gate.

## Internal cooperative authority mechanics

For any approved local-delivery change, the runtime uses three distinct
orchestrator operations: `bootstrap-local-delivery` verifies a clean isolated
worktree plus its exact base, branch, expiry, and approved paths;
it atomically creates/reserves/activates the item in `developing` without a
normal transition or checkpoint; `seal-local-edit` binds the actual changed
set; and ordinary developer verification, independent review, QA/SIT,
UAT-ready, and explicit `human_uat` still follow. Then
`complete-local-delivery` records `local_state=complete`, creates one local
completion event and handoff, and releases the writer while lifecycle remains
`human_uat`; `release_ready` and publication are separate gates. They are
local-only cooperative enforcement, not authority to commit, push, release,
deploy, synchronize, access credentials, or make a network call.
`create_event.sh` continues to serve manual `/save` narrative recording rather
than task closeout.

Both `bootstrap-local-delivery --envelope-source` and
`complete-local-delivery --body-file` require project-relative regular files
under `.exocortex/local/protocol/inbox/`; credential-shaped names (`.env`,
`.env.*`, private-key formats, `credentials`, or `secrets`) are rejected before
opening. Developer verification, independent review, QA/SIT, UAT-ready, and
Human UAT each require non-empty evidence. Local transition capabilities bind
the full transition intent, and Human UAT records an attestor matching the
envelope approver. Acceptance criteria remain pending through `uat_ready`;
that Human-UAT transition refuses failed or blocked criteria and atomically
records the remaining criteria as passed with its evidence. Completion
rechecks that every criterion passed and still contains the exact Human-UAT
transition marker and evidence. This is cooperative local evidence, not
cryptographic proof of a person's identity. Completion also verifies the
Human-UAT transition against its consumed one-time capability and finalized
guarded transaction.

A fresh installation creates a read-only executor registry. After the legacy
protected-default preflight above, an older installation can still have no
public-v2 work item or registered writer. The AI cannot promote itself to
writer. If the exact work item, registered writer, reservation, and apply
capability do not already exist, the real apply remains blocked after dry-run
unless the accepted local-update envelope covers them. That one business
decision authorizes only the internal bootstrap required for its exact target,
candidate digest, changed paths or reconciliation plan, verification, local
completion record, handoff, and writer release.

The changed-path list is not final while the registry is absent or stale. The earlier
missing-default bootstrap creates a deny-by-default read-only registry but
grants no writer. After the first dry run, and still inside the unchanged
accepted local-update decision, `bootstrap-local-delivery` checks the clean
worktree first, then transactionally registers the exact approved writer and
read-only reviewer with the pinned guard digest. If an existing registry is
Git-tracked, do not edit it before bootstrap to work around the clean check.
Bootstrap may advance its version and update only those approved actor entries;
it preserves every unrelated entry and recovers an interrupted registry write
from the exact bootstrap transaction. The resulting registry change is
protected authority state, bound by the work item and excluded from the source
edit seal. It remains a visible Git change if the project already tracked the
registry; removing it from Git tracking is a separate reviewed cleanup, never
part of this update. Rerun the dry run after bootstrap and use only the stable
post-registry path list and digest when materializing apply authority.

Do not expose this internal section as another approval checklist. After the
single local-update decision, the coding AI may write only the bounded work item,
executor registry, reserve capability, and transaction state required by the
envelope. It must validate
`.exocortex/schemas/orchestration.schema.json`,
`.exocortex/schemas/executor-registry.schema.json`,
`.exocortex/schemas/authorization.schema.json`,
`.exocortex/scripts/orchestrate_work_item.py`, and
`.exocortex/scripts/authority_guard.py`. It must not create transaction
journals manually. The orchestrator alone creates its atomic transaction
records while performing an accepted operation. The complete non-secret JSON,
path-set digest, guard digest, and expiries remain audit evidence. The AI then
validates the work item:

```bash
python3 <absolute-pinned-template-path>/.exocortex/scripts/orchestrate_work_item.py \
  orient \
  --project-root <absolute-target-path> \
  --work-item .exocortex/work-items/<exact-work-item-id>.json
```

It then acquires the one writer reservation with the approved capability:

```bash
python3 <absolute-pinned-template-path>/.exocortex/scripts/orchestrate_work_item.py \
  reserve \
  --project-root <absolute-target-path> \
  --work-item .exocortex/work-items/<exact-work-item-id>.json \
  --capability <project-relative-reserve-capability-path> \
  --request-id <unique-reserve-request-id> \
  --surface-id <registered-surface-id> \
  --executor-id <registered-executor-id> \
  --adapter-version <registered-adapter-version> \
  --writer <registered-surface-id>/<registered-executor-id> \
  --lease-expires-at <approved-UTC-expiry>
```

After reservation, the AI runs one mandatory post-bootstrap dry run with the
same pinned candidate. Its complete sorted path list and digest must exactly
equal the work item's `lane.allowed_paths` and the accepted pre-bootstrap
evidence. If they differ, do not create the apply capability; stop and ask
once for a replacement named-target local-delivery decision with the changed
scope. Never edit the lane silently.

When the scope remains exact, the AI may internally materialize the current
one-time active capability and immediately present it to the guarded updater.
Schema validation, a successful reservation, stable post-bootstrap dry-run
evidence, and guard preflight remain mandatory. If any bootstrap field or tool
is unavailable, stop after dry-run.

## Guarded apply contract

An existing-repository apply is the second technical stage inside the one
accepted local-update decision; it is not a second human approval. Before
applying, the AI must:

1. confirm the named-target local-delivery envelope still matches;
2. create or identify one public-v2 delivery work item bound to the exact
   target revision, candidate digest, and allowed paths;
3. verify one active registered executor with the `writer` role and no egress
   role;
4. acquire one active writer reservation;
5. derive one current, one-time
   `apply_template_update` capability whose work-item ID/revision, target
   digest, executor identity, adapter version, guard digest, and exact allowed
   paths all match;
6. retain the complete non-secret JSON and changed-path digest as audit
   evidence rather than another approval prompt;
7. materialize the active capability; and
8. immediately present it to the guarded updater for one consumption attempt.

The guarded command is:

```bash
cd <absolute-target-path>
bash <absolute-pinned-template-path>/scripts/safe-update.sh \
  --template <absolute-pinned-template-path> \
  --candidate-digest <sha256-computed-from-verified-release-asset> \
  --backup-dir <absolute-disposable-backup-root> \
  --apply \
  --capability <project-relative-capability-path> \
  --work-item-id <exact-work-item-id> \
  --work-item-revision <exact-current-revision> \
  --request-id <unique-request-id> \
  --surface-id <registered-surface-id> \
  --executor-id <registered-executor-id> \
  --adapter-version <registered-adapter-version>
```

Missing, expired, revoked, consumed, stale, or mismatched authority fails
closed. A failed attempt does not become approval. After a successful apply,
the AI verifies protected data, runs the applicable repository tests, reruns
the dry run to prove zero remaining changes, records the permitted local
handoff, releases the writer, and stops. Those record mechanics are internal
to the named-target local-delivery envelope.

## Target-specific reconciliation contract

The ordinary update intentionally preserves customized or unknown collisions.
It must not guess how to merge them. If the owner wants the complete candidate
surface after reviewing those collisions, include the exact reviewed
reconciliation plan in the named-target local-delivery envelope. A later plan
or effect-set change requires one replacement decision:

1. retain the accepted ordinary dry-run path list and digest;
2. classify every additional target path as exact candidate adoption,
   reviewed-object replacement, or managed retirement;
3. place each reviewed object only under the target's protected
   `.exocortex/local/update-reconciliation/objects/` directory and bind its
   exact content digest;
4. use `.exocortex/scripts/prepare_update_reconciliation.py prepare` to emit a
   deterministic JSON proposal to standard output;
5. store that proposal only under the envelope's exact protected local
   evidence path;
6. validate the exact plan bytes, candidate digest, target surface, work-item
   ID and revision, standard path list, complete union effect set, and every
   source hash and expected `0644`/`0755` mode;
7. run the complete plan in a disposable rehearsal and independently review
   its exact resulting bytes; and
8. internally derive a distinct current one-time
   `apply_template_reconciliation` capability whose `allowed_paths` is exactly
   the plan's effect paths and whose `scope.payload_digest` is the SHA-256 of
   the exact plan file.

The target-surface digest covers only the mutable template code plane.
Protected project data is excluded from that digest and verified separately
for preservation by the updater. Therefore storing the plan, reviewed objects,
authority records, or evidence under `.exocortex/local/**` does not invalidate
the plan; changing a code-plane collision path still does.

Preparation and validation do not mutate the target. The helper accepts
repeatable `--adopt <path>`, `--retire <path>`, and
`--reviewed <effect-path>=<object-path>` decisions. It rejects protected paths,
symlinks, path traversal, non-regular sources, stale target bytes, candidate
checksum or mode drift, unapproved reviewed-object locations, reviewed-object
mode drift, duplicate JSON keys, duplicate paths, and empty plans. Before the
helper reads target collision bytes, the guarded updater rejects target-surface
symlinks and external hard-linked mutable files.

The guarded apply adds the reviewed absolute plan path to the ordinary
safe-update command:

```bash
cd <absolute-target-path>
bash <absolute-pinned-template-path>/scripts/safe-update.sh \
  --template <absolute-pinned-template-path> \
  --candidate-digest <sha256-computed-from-verified-release-asset> \
  --backup-dir <absolute-disposable-backup-root> \
  --reconciliation-plan <absolute-reviewed-plan-path> \
  --apply \
  --capability <project-relative-capability-path> \
  --work-item-id <exact-work-item-id> \
  --work-item-revision <exact-current-revision> \
  --request-id <unique-request-id> \
  --surface-id <registered-surface-id> \
  --executor-id <registered-executor-id> \
  --adapter-version <registered-adapter-version>
```

The updater validates the plan before backup or rehearsal, proves the
rehearsal changed exactly the approved effect paths, rechecks the target and
authority immediately before consumption, then materializes only the already
reviewed bytes and bound modes. One final deterministic installer pass inside the same
rehearsal and guarded apply reconciles candidate adoptions with the install
manifest and must remain inside the approved effect set. An `apply_template_update` capability cannot authorize this
operation. A consumed reconciliation capability cannot be replayed; retry
requires a fresh request and capability. Protected memory, events, work items,
control records, other local evidence, application files, and outward
systems remain outside the effect set.

This path is for reviewed target-specific convergence, not automatic conflict
resolution. The standard updater remains the default for collision-free
targets. In the corrected updater, the final rehearsal installer pass may
report a preserved command-authority collision only for an exact
`.exocortex/commands/*.json` path with a `use_reviewed_object` entry in the
validated plan. The materialized command bytes and mode must still match the
reviewed object. Any unplanned command collision, legacy command authority,
or stale root guidance fails before live capability consumption. Version
3.3.6 does not have this correction; v4.0.0 and later include it. Use only the
authenticated v4.1.0 release for this case.

## WSL evidence required before support

For one exact Windows version, WSL version, distribution, and coding-agent
terminal surface:

1. use a target stored inside the WSL filesystem, not a mounted Windows path;
2. record the Bash, Git, Python, hash-tool, archive-tool, and filesystem
   versions without reading credentials;
3. run the complete deterministic template suite;
4. run clean install twice with fake `HOME`;
5. run the complete disposable existing-update cycle above, including rollback;
6. confirm file modes, path handling, symlink rejection, and no Windows-host
   file or editor-home mutation;
7. complete Human UAT and record the exact environment.

Until all seven pass, WSL remains `human_uat_pending`. Mounted Windows paths,
native Windows Git Bash and the PowerShell launcher use the separate Windows procedure above.

## GitHub is a later gate

Installation does not authorize Git publication. After accepting the local
result, the owner may make one `publication` decision for the exact reviewed
candidate. That envelope may cover exact-path staging, one local commit, push
to a named branch, and creation of a draft pull request. It does not authorize
merge. Integration/rollout and exact-target production/egress remain later
business decisions.

This gate concerns publishing the installation or update change itself. It
does not restrict the project's own code: project branches, pushes to the
project's remote, and pull requests follow the project's branch policy.

## Human UAT

The owner should be able to confirm:

1. the AI chose the intended repository and pinned template;
2. it started read-only and stopped at every mutation boundary;
3. no secret value or credential file was read or displayed;
4. clean-install versus update behavior was selected correctly;
5. rehearsal, retry, idempotency, rollback, and protected-data evidence are
   understandable;
6. the installed AI reads `AI_START_HERE.md` and orients correctly;
7. the human was asked for one complete local-install or local-update
   decision—not separate rehearsal, apply, work-item, registry, reservation,
   capability, handoff, or writer-release approvals; and
8. no publication, integration/rollout, or production/egress action occurred
   without its matching business decision.

The owner answers Human UAT with a simple accept or reject plus any failed
case. Recording that result and completing local closeout are internal
mechanics of the active local-delivery envelope.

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
