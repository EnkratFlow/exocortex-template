#!/usr/bin/env python3
"""Deterministic contract checks for active installation documentation."""

from __future__ import annotations

import ast
import json
import re
import stat
import sys
from pathlib import Path


ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
FAILURES: list[str] = []


def read(relative: str) -> str:
    path = ROOT / relative
    if not path.is_file():
        FAILURES.append(f"missing required documentation: {relative}")
        return ""
    return path.read_text(encoding="utf-8")


def require(relative: str, *needles: str) -> None:
    text = read(relative)
    for needle in needles:
        if needle not in text:
            FAILURES.append(f"{relative}: missing required text: {needle}")


def require_compact(relative: str, *needles: str) -> None:
    text = " ".join(read(relative).split())
    for needle in needles:
        compact_needle = " ".join(needle.split())
        if compact_needle not in text:
            FAILURES.append(
                f"{relative}: missing required normalized text: {compact_needle}"
            )


def forbid(relative: str, *patterns: str) -> None:
    text = read(relative)
    for pattern in patterns:
        if re.search(pattern, text, flags=re.IGNORECASE | re.MULTILINE):
            FAILURES.append(f"{relative}: forbidden active guidance matched: {pattern}")


PACKAGED_VERSION = read("VERSION").strip()
if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", PACKAGED_VERSION):
    FAILURES.append(f"VERSION: expected SemVer, found {PACKAGED_VERSION!r}")


require(
    ".exocortex/docs/AI_INSTALLATION.md",
    "Copy-paste prompt: clean installation",
    "Copy-paste prompt: existing-repository update",
    "Guarded apply contract",
    "Human-facing installation decisions",
    "Internal cooperative authority mechanics",
    ".exocortex/schemas/orchestration.schema.json",
    ".exocortex/schemas/executor-registry.schema.json",
    ".exocortex/schemas/authorization.schema.json",
    "orchestrate_work_item.py",
    "reserve",
    "Complete disposable update evidence",
    "Legacy protected-default preflight",
    "missing-default bootstrap",
    "never overwrite an existing",
    "non-following path metadata",
    "real regular file, never a symlink",
    "`ensure_data_stubs` function",
    "project-specific value must be supplied and approved",
    "`.exocortex/events` and `.exocortex/control`",
    "one --dry-run does not apply the update",
    "WSL evidence required before support",
    "GitHub is a later gate",
    "Bash 3.2+, Python 3.9+, `shasum` or\n`sha256sum`",
    "`mkdir`, `rm`, `basename`, `dirname`, `cat`",
    "`fcntl` on Unix and `msvcrt` on native Windows",
    "record mechanics are internal",
    "PowerShell using `scripts/windows.ps1`",
    "human_uat_pending",
    "one local business decision",
    "inventories only the manifest-defined install surfaces",
    "controlled write failure",
    "shared or primary checkout",
    "rollback boundary is therefore isolation",
    "not separate human decisions",
    "changed-path list is not final",
    "set -eu",
    "mandatory post-bootstrap dry",
    "Never edit the lane",
    "The orchestrator alone",
    "capability is consumed",
    "remains consumed and cannot be replayed",
    "internally materialize the current",
    "separate disposable fault fixtures",
    "--capability <project-relative-capability-path>",
    "--work-item-revision <exact-current-revision>",
    "Never read or display .env or credential values",
    "Target-specific reconciliation contract",
    "apply_template_reconciliation",
    "`scope.payload_digest`",
    "Protected project data is excluded from that digest and verified separately",
    "duplicate JSON keys",
    "An `apply_template_update` capability cannot authorize this",
    "checksum-bound `FILEMODES`",
    "expected `0644`/`0755` mode",
    "unique private `0600` code-plane-only",
    "all `.exocortex/local` authority and evidence paths",
    "one `publication` decision",
    "simple accept or reject",
    "Existing Git-tracked backup sidecars",
    "Git-ignore rules affect only files Git does not\nalready track",
    "EXOCORTEX_TRACKED_PROTECTED_SIDECAR",
    "EXOCORTEX_TRACKED_LEGACY_SESSION_CONTEXT_BACKUP",
    "SESSION_CONTEXT_BACKUP_*.md",
    "never\nperform it automatically",
)
require(
    "README.md",
    "Choose your path",
    "Install or update with a coding AI",
    "New installation prompt",
    "Existing-repository update prompt",
    "CLI fallback",
    "What an update preserves",
    "Project memory stays in the existing repository",
    "Platform support",
    ".exocortex/docs/AI_INSTALLATION.md",
    ".exocortex/docs/UPGRADE_MANIFEST.md",
    "| Linux | `compatible` |",
    "human_uat_pending",
    "Native Windows with Git for Windows and Python 3.9+",
    "clean isolated Git worktree",
    "the orchestration guide",
    "historical CLI result",
    "candidate CLI UAT",
    "four business-level envelopes",
    "not separate human approvals",
    f"--branch v{PACKAGED_VERSION}",
    f"exocortex-template-v{PACKAGED_VERSION}",
    "safe-update.sh",
    "--dry-run",
    "Windows updates run on the same Windows computer.",
    "prove byte consistency only",
    "not a\nnetwork sandbox",
    "Public releases are authenticity-gated",
    f"gh release verify v{PACKAGED_VERSION} -R github.com/EnkratFlow/exocortex-template",
    f"gh release verify-asset v{PACKAGED_VERSION}",
    "github.com/EnkratFlow/exocortex-template",
    "Stop without executing candidate code",
    "attested release asset",
    "permanently retire that tag name",
    "do not rely on an earlier preflight",
    "sha256-computed-from-verified-release-asset",
)
require_compact(
    "README.md",
    "Do not treat a fresh template clone or a bare Git snapshot that omits local data as a replacement",
    "An approved disposable rehearsal or isolated worktree is allowed",
    "Preserve all project data byte-for-byte",
    "recognized Session Context backup sidecars",
    "An update changes the Exocortex code plane only",
    "It never replaces the project, moves memory into a new worktree",
    "Git publication, merge, deployment, and external synchronization remain separate actions",
)
require_compact(
    "AI_START_HERE.md",
    "absolute home paths, private network coordinates, hostnames, machine details, workload descriptions, and personal addresses or Git identities are data plane",
)
require_compact(
    "README.md",
    "absolute home paths, private or tailnet network coordinates, non-public email addresses or Git identities, and host-specific machine, workload, or test-policy disclosures",
    "Findings contain only a rule, count, coarse class, and digest",
    "credential registry is generic metadata and exact-digest locked",
)
for adapter in ("AGENTS.md", "CLAUDE.md"):
    require_compact(
        adapter,
        "Resource-aware verification",
        "Never bind test policy to a private hostname, machine specification, workload, or remembered capacity",
        "use only an authorized runner",
    )
    forbid(adapter, r"performance[^\n]*full test suites")
require_compact(
    ".exocortex/docs/status.md",
    "using CI or an explicitly provisioned runner",
    "current capacity and authority support the complete run",
)
require(
    ".exocortex/docs/AI_INSTALLATION.md",
    f"--branch v{PACKAGED_VERSION}",
    f"exocortex-template-v{PACKAGED_VERSION}",
    "EXOCORTEX_COMMAND_AUTHORITY_COLLISION_PRESERVED",
    "EXOCORTEX_STALE_COMMAND_GUIDANCE_PRESERVED",
    "EXOCORTEX_COMMAND_RECONCILIATION_REQUIRED",
    "do not independently prove owner authenticity",
    f"gh release verify v{PACKAGED_VERSION} -R github.com/EnkratFlow/exocortex-template",
    f"gh release verify-asset v{PACKAGED_VERSION}",
    "Public installation remains blocked unless",
    "permanently retire that tag name",
    "do not rely on an earlier preflight",
    "sha256-computed-from-verified-release-asset",
    "set -eu",
)
require_compact(
    ".exocortex/docs/AI_INSTALLATION.md",
    "peeled 40-character commit SHA",
)

for platform_doc in (
    ".exocortex/docs/getting-started.md",
    ".exocortex/docs/implementation.md",
    ".exocortex/docs/UPGRADE_MANIFEST.md",
):
    require(platform_doc, "Linux is compatible", "bounded rehearsal")
    forbid(platform_doc, r"Linux .*pending .*candidate.*CI")

for command_authority_doc in (
    "AI_START_HERE.md",
    ".exocortex/AI_BOOTSTRAP.md",
    ".exocortex/COMMAND_SYSTEM.md",
    "CLAUDE.md",
    "AGENTS.md",
):
    require_compact(
        command_authority_doc,
        "sole command-flow behavior source",
        "without combining",
    )
require(
    "AI_START_HERE.md",
    "Use four human-facing gate classes",
    "`local_delivery`",
    "`publication`",
    "`integration_rollout`",
    "`production_egress`",
    "Human UAT is an observable accept/reject decision",
    "internal safety mechanics",
    "Plain-English work contract",
    "more than five minutes",
    "exactly one concise project-local completion event",
    "`/save` remains a manual command",
    "does not regenerate `SESSION_CONTEXT.md`",
    "Acceptance criteria remain pending",
    "Completion rechecks that every criterion passed",
)
require(
    ".exocortex/control/DELIVERY_WORKFLOW.md",
    "Human-facing approval envelopes",
    "not each require a new human approval",
    "Plain-English work contract",
    "expected to take more than five minutes",
    "exactly one\n    concise project-local completion event",
    "task completion fails unless every criterion still carries that exact Human-UAT transition marker and evidence",
)
require(
    ".exocortex/docs/user-guide.md",
    "Approve understandable business outcomes",
    "Do not\napprove work-item bookkeeping",
)
forbid(
    ".exocortex/docs/AI_INSTALLATION.md",
    r"Stop for my exact bootstrap approval",
    r"receive a new exact apply approval",
    r"separately approved record mutations",
    r"Push and pull-request creation require another explicit approval",
)
require(
    ".exocortex/control/ORCHESTRATION.md",
    "Use the correct model for the job",
    "expected cost of a correct\noutcome",
    "Routine model selection is not a human approval gate",
    "same full routing judgment\nto each subagent",
    "second only for a genuinely separate named discipline",
    "nothing here expires",
)

# Solo/Swarm execution contract shared by the entry, control, and adapter docs.
for execution_doc in (
    "AI_START_HERE.md",
    ".exocortex/control/ORCHESTRATION.md",
    ".exocortex/control/DELIVERY_WORKFLOW.md",
    "AGENTS.md",
    "CLAUDE.md",
    ".rules",
):
    require_compact(
        execution_doc,
        "SCORECARD.md",
        "COMPASS.md",
        "Base Camp",
        "Open Lab",
        "Execution Mode",
        "Solo",
        "Swarm",
        "1-line agent-count receipt",
    )
    forbid(
        execution_doc,
        r"one\s+(?:accountable\s+)?parent\s+and\s+no\s+delegate\s+by\s+default",
        r"Report\s+route\s+and\s+ETA\s+before\s+substantial\s+phases",
        r"announce\s+the\s+parent,\s+any\s+delegated\s+lanes,\s+the\s+reason\s+for\s+the\s+route,\s+and\s+an\s+ETA",
    )
require_compact(
    "AI_START_HERE.md",
    "you must automatically delegate each spotted side bug to a background helper subagent to fix and verify on isolated files or isolated Git worktrees",
    "Stay within existing authority",
    "strictly disjoint files, with blind independent review",
    "Concurrent writers never overlap on files",
    "one registered guarded writer per work-item record",
)
require_compact(
    ".exocortex/control/ORCHESTRATION.md",
    "it must automatically delegate it to a background helper subagent to fix and verify on isolated files or isolated Git worktrees",
    "The fix stays within existing authority",
    "strictly disjoint files, paired with blind independent cross-review",
    "always hold strictly disjoint files, even in separate worktrees",
    "share a checkout only while the parent alone changes Git state",
    "one registered guarded writer per work-item record",
)
require_compact(
    ".exocortex/control/DELIVERY_WORKFLOW.md",
    "spotted side bugs must go automatically to background bug-fix helpers on isolated files or worktrees",
    "within existing authority",
    "disjoint writers with blind review",
)
for adapter in ("AGENTS.md", "CLAUDE.md", ".rules"):
    require_compact(
        adapter,
        "automatic background bug-fix helpers on isolated files or worktrees",
        "parallel disjoint writers, blind review",
        "Ordinary project work" if adapter != ".rules" else "ordinary project work",
    )
require_compact(
    ".exocortex/control/ORCHESTRATION.md",
    "`Solo` is the default when `SCORECARD.md` or `Execution Mode` is absent, unrecognized, or ambiguous.",
    "automatic 100% of the time",
    "smart baseline leaning rather than rigid magic keywords",
)
require_compact(
    "AI_START_HERE.md",
    "automatic 100% of the time",
    "smart baseline leaning rather than rigid magic keywords",
)
require(
    "init-project.sh",
    "smart baseline leaning, not rigid magic keywords",
    "automatic 100% of the time",
)
require_compact(
    ".exocortex/commands/orchestrate.json",
    "Honor Execution Mode from SCORECARD.md as defined in ORCHESTRATION.md",
)
require("init-project.sh", "Execution Mode:", "Base Camp")
require(
    ".exocortex/docs/UPGRADE_MANIFEST.md",
    "Preserve reviewed source executable bits",
    "unreported mode-only mutations",
    "Candidate modes come only from",
    "55 replacement-backed paths",
    "project-owned and ordinary updates retain it",
    "Archive only the code plane",
    "reviewed legacy text mode `0644`",
    "complete non-protected code-plane path types",
    "it cannot remove an existing Git index entry",
)
require(
    "SECURITY.md",
    "unique private `0600` code-plane-only restore",
    "Reject every candidate-source symlink",
    "external hard-linked mutable",
    "presence, bytes, and mode",
)
require(
    "CONTRIBUTING.md",
    "candidate and target symlink/path safety",
    "hard-link\n  denial",
    "exact in-place code-plane rollback",
)
require(
    ".exocortex/README.md",
    "docs/AI_INSTALLATION.md",
    "../CONTRIBUTING.md",
    "Deny-by-default egress",
    "primary checkout is unsupported",
)
require(
    ".exocortex/docs/getting-started.md",
    ".exocortex/docs/AI_INSTALLATION.md",
    "WSL requires",
    "clean isolated Git worktree",
    "legacy protected-default preflight",
)
require(
    ".exocortex/docs/user-guide.md",
    ".exocortex/docs/UPGRADE_MANIFEST.md",
    ".exocortex/docs/AI_INSTALLATION.md",
    "primary checkout is unsupported",
    "legacy protected-default",
)
require(
    ".exocortex/docs/implementation.md",
    "--adapter-version <registered-adapter-version>",
    "native Windows shells are unsupported",
    "clean isolated Git worktree",
    "legacy protected-default preflight",
    "HOME=<absolute-disposable-home>",
)
require(
    ".exocortex/docs/IDE_INTEGRATION_GUIDE.md",
    "Installation capability is separate",
    ".exocortex/docs/AI_INSTALLATION.md",
    "cumulative migration inventory is 80 paths",
    "26 prior Cursor/GitHub",
    "24 Claude command wrappers",
    "Root `.cursorrules` is not a retirement path",
)
require(
    "init-project.sh",
    "never normalizes or broadens permissions",
    "intentionally non-executable compatibility helpers remain untouched",
)
forbid(
    "init-project.sh",
    r"\bchmod\b",
    r"find\s+\.exocortex/scripts",
)
require(
    ".exocortex/docs/UPGRADE_MANIFEST.md",
    ".exocortex/docs/AI_INSTALLATION.md",
    "WSL remains Human-UAT-pending",
    "legacy protected defaults",
    "Existing paths are never overwritten",
    "project-specific value supplied and approved",
    "`events`, `control`",
    "apply_template_reconciliation",
)
require(
    "SECURITY.md",
    "Never pipe a remote installer into a shell",
    "Installation does not require an API key",
    "Native Windows is unsupported",
)
require(
    "CONTRIBUTING.md",
    "Every applicable deterministic group\nmust pass",
    "active documentation and AI-installation contract drift",
    "Preserve the documented runtime baseline",
    "Other code-plane changes get `bash tests/run_tests.sh`",
    "never runs the complete\nExocortex safety suite",
    "scripts/check-release-state.sh",
    "peeled commit SHA",
    "published-digest",
    "complete Exocortex safety suite",
    "once for that exact candidate",
    "disposable targets",
)
require(
    ".exocortex/docs/EVENT_SYSTEM_USAGE.md",
    "It remains manual for\nordinary chat",
    "exactly one\nconcise completion event",
    "saves the approved event and refreshes only the generated",
    "MEMORY_FRESHNESS_WARNING",
    "Handwritten context\nand durable memory are preserved",
)
require(
    ".exocortex/docs/event-system.md",
    "Read-only work, tests, elapsed time, failed attempts, branch changes, and Git\n  hooks do not create events automatically",
    "does not accept context-refresh authority",
    "bash .exocortex/scripts/generate_context.sh",
    "freshness warning",
)
forbid(
    ".exocortex/docs/event-system.md",
    r"create_event\.sh[^\n]*--refresh-context",
)
require(
    "README.md",
    "one understandable local-install or local-update decision",
    "Match checks to the change",
    "complete Exocortex safety suite",
    "more than five minutes",
)

full_workflow = read(".github/workflows/test.yml")
for needle in (
    "name: Complete Exocortex safety suite",
    "pull_request:",
    "workflow_dispatch:",
    "name: Run complete Exocortex safety suite",
    "actions/checkout@11d5960a326750d5838078e36cf38b85af677262",
    "actions/upload-artifact@ea165f8d65b6e75b540449e92b4886f43607fa02",
):
    if needle not in full_workflow:
        FAILURES.append(f".github/workflows/test.yml: missing required text: {needle}")
if re.search(r"^\s{2}push:\s*$", full_workflow, flags=re.MULTILINE):
    FAILURES.append(
        ".github/workflows/test.yml: complete safety suite must not rerun on main or tags"
    )
if "paths-ignore:" in full_workflow:
    FAILURES.append(
        ".github/workflows/test.yml: every pull request must produce the required phase-b check"
    )

require(
    ".github/workflows/checksums.yml",
    "name: Quick Exocortex verification",
    "Verify active documentation contract",
    "Verify generated provider adapters",
    "branches: [main]",
    "tags: ['v*']",
    "fetch-depth: 0",
    "actions/checkout@11d5960a326750d5838078e36cf38b85af677262",
    "Enforce public release boundary",
    "scripts/check-public-release.py",
    "PUSH_BASE_UNAVAILABLE",
    "TAG_BASELINE_TAG_UNAVAILABLE",
    "TAG_BASELINE_DIRECT_TARGET_INVALID",
    "TAG_BASELINE_COMMIT_MISMATCH",
    "TAG_BASELINE_NOT_ANCESTOR",
    ".exocortex/release-baseline.json",
)
require(
    "scripts/check-public-release.py",
    "ABSOLUTE_HOME_PATH",
    "WINDOWS_HOME_PATH",
    "TAILNET_HOSTNAME",
    "HOST_BOUND_TEST_POLICY",
    "HOST_HARDWARE_DISCLOSURE",
    "LOCAL_WORKLOAD_DISCLOSURE",
    "NON_PUBLIC_EMAIL",
    "PRIVATE_NETWORK_IPV4",
    "CGNAT_NETWORK_IPV4",
    "PRIVATE_NETWORK_IPV6",
    "NON_PUBLIC_GIT_IDENTITY",
    ".exocortex/key-registry.json",
)

require(
    "SECURITY.md",
    "GitHub private vulnerability\nreporting is not currently enabled",
    "prove byte consistency, not repository-owner\n  authenticity",
    "do not prevent filesystem\n  or network access",
)
require(
    "CHANGELOG.md",
    "AI-guided installation and update",
    "Provider-neutral entry and delivery protocol",
    "Historical release entries below preserve",
    "Preserved 26 earlier Cursor/GitHub retirement mappings",
    "durable identity-verified private code-plane-only\n  restore archives",
    "reviewed legacy text mode",
    "Public-template privacy boundary",
    "Generic credential-registry metadata is exact-digest locked",
)
require(
    "WHATSNEW.md",
    "commands are retained",
    "provider-neutral AI installation guide",
    "Everything below this line is preserved historical release documentation",
    "zero eligible models",
    "apply_template_reconciliation",
    "retain 51 manifest-byte-and-mode-gated migration",
    "durable identity-verified private code-plane-only\n  rollback archives",
)

forbid(
    ".exocortex/README.md",
    r"cp\s+templates/\*",
    r"OPENAI_API_KEY\s*=\s*sk-",
)
forbid(
    "SECURITY.md",
    r"`curl\s*\|\s*bash`\s+is\s+convenient",
    r"installer\s+clones\s+from\s+GitHub",
)
forbid(
    "CONTRIBUTING.md",
    r"\ball\s+8\s+tests\b",
    r"\b8\s+tests\s+passing\b",
    r"what\s+the\s+8\s+tests\s+cover",
    r"hook\s+runs\s+the\s+full\s+test\s+suite",
)

# Guarded local delivery is deliberately credential-blind and network-blind.
# Test-only fault controls are the only environment reads allowed in this
# orchestrator; adding a credential lookup must fail this focused contract.
orchestrator_source = read(".exocortex/scripts/orchestrate_work_item.py")
try:
    orchestrator_tree = ast.parse(orchestrator_source)
except SyntaxError as exc:
    FAILURES.append(f"orchestrate_work_item.py: invalid Python syntax: {exc}")
else:
    allowed_test_environment_reads = {"EXOCORTEX_TEST_MODE", "EXOCORTEX_FAULT_POINT"}
    for node in ast.walk(orchestrator_tree):
        if isinstance(node, ast.Subscript):
            value = node.value
            if (
                isinstance(value, ast.Attribute)
                and isinstance(value.value, ast.Name)
                and value.value.id == "os"
                and value.attr == "environ"
            ):
                FAILURES.append(
                    "orchestrate_work_item.py: direct environment-value reads are forbidden"
                )
        if not isinstance(node, ast.Call):
            continue
        function = node.func
        if (
            isinstance(function, ast.Attribute)
            and isinstance(function.value, ast.Name)
            and function.value.id == "os"
            and function.attr == "getenv"
        ):
            FAILURES.append("orchestrate_work_item.py: os.getenv reads are forbidden")
        if (
            isinstance(function, ast.Attribute)
            and function.attr == "get"
            and isinstance(function.value, ast.Attribute)
            and isinstance(function.value.value, ast.Name)
            and function.value.value.id == "os"
            and function.value.attr == "environ"
        ):
            key = node.args[0].value if node.args and isinstance(node.args[0], ast.Constant) else None
            if key not in allowed_test_environment_reads:
                FAILURES.append(
                    "orchestrate_work_item.py: non-test environment-value read is forbidden"
                )
for forbidden_runtime_token in (
    "urlopen(",
    "requests.",
    "http.client",
    "socket.",
    "credential_env",
    "check-keys",
):
    if forbidden_runtime_token in orchestrator_source:
        FAILURES.append(
            "orchestrate_work_item.py: local delivery must not gain credential or network access: "
            f"{forbidden_runtime_token}"
        )
for required_runtime_boundary in (
    'LOCAL_PROTOCOL_INBOX_PREFIX = ".exocortex/local/protocol/inbox/"',
    "load_local_protocol_json(project_root, args.envelope_source, \"envelope source\")",
    "read_local_protocol_input(\n        project_root,\n        args.body_file,",
    '"key-registry.json"',
    'basename.startswith(".env.")',
    '"acceptance_binding_mismatch"',
    '"acceptance_not_satisfied"',
    '"acceptance_incomplete"',
    '"acceptance_evidence_mismatch"',
    '"human_uat_capability_mismatch"',
    '"human_uat_intent_mismatch"',
    '"human_uat_transaction_mismatch"',
    '"capability_path"',
    '"intent_digest"',
    'f"human-uat-transition:{transition_id}"',
):
    if required_runtime_boundary not in orchestrator_source:
        FAILURES.append(
            "orchestrate_work_item.py: credential-blind local inbox boundary is missing: "
            f"{required_runtime_boundary}"
        )
for forbidden_caller_selected_read in (
    "load_safe_json(args.envelope_source",
    "read_safe_regular_bytes(args.body_file",
    "os.path.abspath(os.fspath(args.envelope_source))",
    "os.path.abspath(os.fspath(args.body_file))",
):
    if forbidden_caller_selected_read in orchestrator_source:
        FAILURES.append(
            "orchestrate_work_item.py: caller-selected local-delivery file bypasses the inbox boundary: "
            f"{forbidden_caller_selected_read}"
        )
forbid(
    ".exocortex/control/README.md",
    r"/save[^\n]*checkpoint\s+your\s+work\s+state",
)
forbid(
    ".exocortex/docs/user-guide.md",
    r"root\s+`README\.md`\s+and\s+`UPGRADE_MANIFEST\.md`",
)
forbid(
    "WHATSNEW.md",
    r"canonical\s+command\s+JSON\s+files\s+remain\s+unchanged",
)

for relative in (
    "README.md",
    "SECURITY.md",
    ".exocortex/README.md",
    ".exocortex/docs/AI_INSTALLATION.md",
):
    forbid(relative, r"curl[^\n|]*\|[^\n]*bash", r"\bsk-[A-Za-z0-9_-]+")

forbid("README.md", r"native\s+Windows[^\n]*\bis\s+supported\b")
for relative in ("README.md", ".exocortex/docs/AI_INSTALLATION.md"):
    forbid(
        relative,
        r"newest\s+release",
        r"--branch\s+(?:main|latest)\b",
        r"releases/latest",
    )
for relative in (
    "README.md",
    ".exocortex/control/ORCHESTRATION.md",
    ".exocortex/docs/AI_INSTALLATION.md",
    ".exocortex/docs/UPGRADE_MANIFEST.md",
):
    forbid(
        relative,
        r"automatically\s+(?:uses?|selects?|routes?\s+to)\s+(?:the\s+)?newest\s+model",
        r"(?:covers?|discovers?|checks?)\s+(?:all|every)\s+models?\s+worldwide",
        r"missing\s+(?:models?|observations?)\s+(?:means?|are)\s+deprecated",
        r"(?:refresh|discovery)[^\n]*(?:uses|requires)[^\n]*credentials",
    )
forbid(
    ".exocortex/docs/AI_INSTALLATION.md",
    r"bare\s+[\"“]?yes[\"”]?[^\n]*authoriz",
    r"installation[^\n]*(?:authorizes|includes)[^\n]*(?:commit|push|pull request)",
    r"capability\s+and\s+transaction\s+paths\s+were\s+excluded",
    r"after\s+(?:install|apply)[^\n]*(?:write|record)[^\n]*handoff",
    r"ask\s+for\s+my\s+exact\s+local-install\s+approval",
    r"materialize\s+(?:one\s+)?(?:current,\s+)?one-time\s+`?apply_template_update`?\s+capability[^\n]*before[^\n]*approval",
)
forbid(
    "CONTRIBUTING.md",
    r"do\s+not\s+add\s+external\s+runtime\s+dependencies\s+beyond\s+`?git`?\s+and\s+`?bash`?",
)


def check_local_links(relative: str) -> None:
    path = ROOT / relative
    text = read(relative)
    targets = re.findall(r"\[[^\]]+\]\(([^)]+)\)", text)
    definitions = {
        key.casefold(): value.strip("<>")
        for key, value in re.findall(
            r"^[ ]{0,3}\[([^\]]+)\]:\s*(\S+)", text, flags=re.MULTILINE
        )
    }
    for label, key in re.findall(r"\[([^\]]+)\]\[([^\]]*)\]", text):
        reference = key or label
        if reference.casefold() in definitions:
            targets.append(definitions[reference.casefold()])
    for target in targets:
        clean = target.split("#", 1)[0]
        if not clean or "://" in clean or clean.startswith(("mailto:", "#")):
            continue
        destination = (path.parent / clean).resolve()
        try:
            destination.relative_to(ROOT)
        except ValueError:
            FAILURES.append(f"{relative}: link escapes repository: {target}")
            continue
        if not destination.exists():
            FAILURES.append(f"{relative}: broken local link: {target}")


for linked_doc in (
    "README.md",
    "SECURITY.md",
    "CONTRIBUTING.md",
    "CHANGELOG.md",
    "WHATSNEW.md",
    ".exocortex/README.md",
    ".exocortex/control/README.md",
    ".exocortex/docs/AI_INSTALLATION.md",
    ".exocortex/docs/IDE_INTEGRATION_GUIDE.md",
    ".exocortex/docs/UPGRADE_MANIFEST.md",
    ".exocortex/docs/getting-started.md",
    ".exocortex/docs/implementation.md",
    ".exocortex/docs/status.md",
    ".exocortex/docs/user-guide.md",
):
    check_local_links(linked_doc)

whatsnew = read("WHATSNEW.md")
historical_boundary = whatsnew.find(
    "Everything below this line is preserved historical release documentation"
)
if historical_boundary < 0:
    FAILURES.append("WHATSNEW.md: missing historical/current boundary")
else:
    for obsolete in ("--yes", "asks before applying the real update"):
        position = whatsnew.find(obsolete)
        if 0 <= position < historical_boundary:
            FAILURES.append(
                f"WHATSNEW.md: obsolete guidance appears as current: {obsolete}"
            )

manifest = read("SHA256SUMS")
if not re.search(
    r"^[0-9a-f]{64}  \.exocortex/docs/AI_INSTALLATION\.md$",
    manifest,
    flags=re.MULTILINE,
):
    FAILURES.append("SHA256SUMS: AI_INSTALLATION.md is not integrity-bound")

for required_integrity_path in (
    "FILEMODES",
    ".exocortex/schemas/update-reconciliation-plan.schema.json",
    ".exocortex/scripts/prepare_update_reconciliation.py",
    ".exocortex/template-file-history.txt",
    "scripts/check-public-release.py",
    "scripts/check-release-state.sh",
    "scripts/safe-update.sh",
):
    if not re.search(
        rf"^[0-9a-f]{{64}}  {re.escape(required_integrity_path)}$",
        manifest,
        flags=re.MULTILINE,
    ):
        FAILURES.append(
            f"SHA256SUMS: C5 path is not integrity-bound: {required_integrity_path}"
        )

checksum_paths = []
for line in manifest.splitlines():
    match = re.fullmatch(r"[0-9a-f]{64}  ([^/].*)", line)
    if match is not None:
        checksum_paths.append(match.group(1))
mode_records = {}
mode_paths = []
for line in read("FILEMODES").splitlines():
    match = re.fullmatch(r"(0644|0755)  ([^/].*)", line)
    if match is None:
        FAILURES.append("FILEMODES: malformed entry")
        continue
    mode_text, relative = match.groups()
    if relative in mode_records:
        FAILURES.append(f"FILEMODES: duplicate path: {relative}")
    mode_records[relative] = int(mode_text, 8)
    mode_paths.append(relative)
expected_mode_paths = set(checksum_paths) | {"SHA256SUMS"}
if (
    checksum_paths != sorted(checksum_paths)
    or mode_paths != sorted(mode_paths)
    or set(mode_records) != expected_mode_paths
):
    FAILURES.append("FILEMODES: path set must match sorted SHA256SUMS paths plus SHA256SUMS")
else:
    for relative in sorted(expected_mode_paths):
        path = ROOT / relative
        if path.is_symlink() or not path.is_file():
            FAILURES.append(f"FILEMODES: path is not a regular file: {relative}")
        elif stat.S_IMODE(path.stat().st_mode) != mode_records[relative]:
            FAILURES.append(f"FILEMODES: mode mismatch: {relative}")

version = PACKAGED_VERSION
if not re.search(
    rf"^## \[{re.escape(version)}\] - \d{{4}}-\d{{2}}-\d{{2}}$",
    read("CHANGELOG.md"),
    flags=re.MULTILINE,
):
    FAILURES.append("CHANGELOG.md: packaged VERSION entry is missing")
if f"# What's New in {version} " not in whatsnew:
    FAILURES.append("WHATSNEW.md: packaged VERSION heading is missing")
if historical_boundary >= 0 and "does not prove" not in whatsnew[:historical_boundary]:
    FAILURES.append("WHATSNEW.md: candidate publication boundary is missing")

if FAILURES:
    for failure in FAILURES:
        print(f"FAIL: {failure}", file=sys.stderr)
    raise SystemExit(1)

print("documentation_contract=pass")
