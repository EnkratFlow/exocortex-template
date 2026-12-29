#!/bin/bash
# Minimal project-local initializer. It never reads credentials, rewrites
# memory, installs packages, or changes editor/system state.

set -euo pipefail

PROJECT_NAME="${1:-$(basename "$PWD")}"
command -v python3 >/dev/null 2>&1 \
    || { echo "ERROR: python3 is required for non-following project initialization" >&2; exit 1; }

# Use lstat plus a private same-directory temporary file and no-replace
# publication so neither a symlinked .exocortex directory, a dangling leaf,
# restrictive umask, nor an interrupted write can expose a partial project
# name outside or at the canonical destination.
PYTHONDONTWRITEBYTECODE=1 python3 - "$PROJECT_NAME" "${HOME:-}" <<'PY'
import os
from pathlib import Path
import stat
import sys
import tempfile


def _flush_directory(directory):
    """Durably flush a directory entry change (create/replace/unlink).

    os.open() cannot open a directory at all on Windows (PermissionError:
    the CRT-level _wsopen_s this goes through has no concept of it), so
    this needs the Win32 API directly: a directory handle requires
    FILE_FLAG_BACKUP_SEMANTICS, and the flush itself is FlushFileBuffers
    rather than fsync. FlushFileBuffers on a directory handle also fails
    with ERROR_ACCESS_DENIED unless the handle was opened with
    GENERIC_WRITE, not just GENERIC_READ, even though nothing is actually
    written through it -- confirmed empirically. See the matching fix in
    scripts/safe-update.sh and .exocortex/scripts/authority_guard.py.
    """

    if os.name == "nt":
        import ctypes
        from ctypes import wintypes

        kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
        create_file_w = kernel32.CreateFileW
        create_file_w.argtypes = [
            wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD, wintypes.LPVOID,
            wintypes.DWORD, wintypes.DWORD, wintypes.HANDLE,
        ]
        create_file_w.restype = wintypes.HANDLE
        invalid_handle_value = wintypes.HANDLE(-1).value
        handle = create_file_w(
            str(directory), 0x80000000 | 0x40000000, 0x00000001 | 0x00000002 | 0x00000004,
            None, 3, 0x02000000, None,
        )
        if handle == invalid_handle_value:
            raise OSError(f"could not open directory for durability flush: {directory}")
        try:
            if not kernel32.FlushFileBuffers(handle):
                raise OSError(f"could not flush directory: {directory}")
        finally:
            kernel32.CloseHandle(handle)
    else:
        directory_fd = os.open(directory, os.O_RDONLY)
        try:
            os.fsync(directory_fd)
        finally:
            os.close(directory_fd)


def _exists_safe(target):
    try:
        current = os.lstat(target)
    except FileNotFoundError:
        return False
    if not stat.S_ISREG(current.st_mode) or current.st_nlink != 1:
        raise SystemExit(f"ERROR: {target.name} must be a single-link regular file")
    return True


def _publish_if_missing(parent_dir, target, temp_prefix, payload, label, fault_kind=""):
    if _exists_safe(target):
        return
    fd = None
    temp_path = None
    created_identity = None
    published = False
    try:
        fd, temp_name = tempfile.mkstemp(prefix=temp_prefix, dir=parent_dir)
        temp_path = Path(temp_name)
        opened = os.fstat(fd)
        created_identity = (opened.st_dev, opened.st_ino)
        if not stat.S_ISREG(opened.st_mode) or opened.st_nlink != 1:
            raise OSError(f"{label} temporary file is not a single-link regular file")
        # Python added os.fchmod on Windows only in 3.13. Windows file modes
        # represent the read-only attribute, not POSIX 0644 permissions.
        if os.name != "nt":
            os.fchmod(fd, 0o644)
        remaining = payload
        while remaining:
            write_payload = remaining[:1] if fault_kind == "write" else remaining
            written = os.write(fd, write_payload)
            if written <= 0:
                raise OSError(f"short {label} write")
            remaining = remaining[written:]
            if fault_kind == "write":
                raise OSError(f"injected test-only {label} write failure")
        if fault_kind == "file-fsync":
            raise OSError(f"injected test-only {label} file-fsync failure")
        os.fsync(fd)
        created = os.fstat(fd)
        if (
            not stat.S_ISREG(created.st_mode)
            or created.st_nlink != 1
            # Windows has no representable analog of the POSIX mode bits:
            # os.fchmod() there cannot produce 0o644 (it synthesizes the
            # mode purely from the read-only attribute), so this comparison
            # is skipped only on Windows; every other identity check here
            # still runs. See the matching skip in install.sh's
            # verify_file_modes and scripts/safe-update.sh's FILEMODES check.
            or (os.name != "nt" and stat.S_IMODE(created.st_mode) != 0o644)
            or (created.st_dev, created.st_ino) != created_identity
        ):
            raise OSError(f"{label} creation failed its safety verification")
        os.close(fd)
        fd = None
        os.link(temp_path, target, follow_symlinks=False)
        published = True
        if fault_kind == "directory-fsync":
            raise OSError(f"injected test-only {label} directory-fsync failure")
        _flush_directory(parent_dir)
        os.unlink(temp_path)
        temp_path = None
        final = os.lstat(target)
        if (
            not stat.S_ISREG(final.st_mode)
            or final.st_nlink != 1
            or (os.name != "nt" and stat.S_IMODE(final.st_mode) != 0o644)
            or (final.st_dev, final.st_ino) != created_identity
            or target.read_bytes() != payload
        ):
            raise OSError(f"published {label} failed its safety verification")
        _flush_directory(parent_dir)
    except BaseException:
        if fd is not None:
            os.close(fd)
        cleanup_changed = False
        if published and created_identity is not None:
            try:
                current = os.lstat(target)
            except FileNotFoundError:
                current = None
            if current is not None and (current.st_dev, current.st_ino) == created_identity:
                os.unlink(target)
                cleanup_changed = True
        if temp_path is not None and created_identity is not None:
            try:
                current = os.lstat(temp_path)
            except FileNotFoundError:
                current = None
            if current is not None and (current.st_dev, current.st_ino) == created_identity:
                os.unlink(temp_path)
                cleanup_changed = True
        if cleanup_changed:
            _flush_directory(parent_dir)
        raise


name_bytes = os.fsencode(sys.argv[1])
project_name = name_bytes.decode("utf-8", "backslashreplace")
home_input = sys.argv[2]
test_fault = os.environ.get("EXOCORTEX_TEST_INIT_FAULT", "")
scorecard_fault = os.environ.get("EXOCORTEX_TEST_INIT_SCORECARD_FAULT", "")
for fault in (test_fault, scorecard_fault):
    if not fault:
        continue
    if os.environ.get("EXOCORTEX_TEST_MODE") != "1":
        raise SystemExit("ERROR: initializer fault injection requires explicit test mode")
    if fault not in {"write", "file-fsync", "directory-fsync"}:
        raise SystemExit("ERROR: unknown test-only initializer fault")
root = Path.cwd().resolve(strict=True)
if root == Path(root.anchor):
    raise SystemExit("ERROR: refusing to initialize filesystem root")
if home_input:
    home = Path(home_input)
    if home.is_dir() and root == home.resolve(strict=True):
        raise SystemExit("ERROR: refusing to initialize user home")

exocortex = root / ".exocortex"
try:
    exocortex_stat = os.lstat(exocortex)
except FileNotFoundError as exc:
    raise SystemExit("ERROR: .exocortex directory not found") from exc
if stat.S_ISLNK(exocortex_stat.st_mode) or not stat.S_ISDIR(exocortex_stat.st_mode):
    raise SystemExit("ERROR: .exocortex must be a real project-local directory")
if exocortex.resolve(strict=True) != root / ".exocortex":
    raise SystemExit("ERROR: .exocortex escapes the canonical project root")

name_path = exocortex / ".project-name"
scorecard_path = root / "SCORECARD.md"
# Reject unsafe paths before either write, then recheck at publication.
_exists_safe(name_path)
_exists_safe(scorecard_path)
_publish_if_missing(exocortex, name_path, ".project-name.tmp.",
                    name_bytes + b"\n", "project-name", test_fault)

scorecard = f"""# {project_name} - Project Scorecard

**Execution Mode:** Solo
<!-- Execution Mode is a smart baseline leaning, not rigid magic keywords (deterministic tools first and right-model-at-right-cost routing stay automatic 100% of the time so you never have to remind the AI about cost or model choice):
  - Solo (default baseline for everyday, personal, UI, or game apps): lean single-agent for conversational planning and everyday work, with automatic background helper subagents fixing spotted side bugs on isolated files or worktrees. Scale out parallel lanes automatically once a multi-part plan has clear independent tracks or the owner asks in any natural phrasing (for example, "knock all these out", "throw bots at it", "run these in parallel").
  - Swarm (opt-in baseline for research labs and large multi-module engines): stay conversational while shaping a plan and keep small or interactive fixes single-agent (including whenever the owner says "keep it simple" or "walk through this with me"), then automatically fan out parallel writers on strictly disjoint files (using isolated worktrees when concurrent lanes change Git state) with blind independent cross-review on multi-part builds and research fronts. External host-installed swarm runners may power parallel waves automatically when present on the machine.
-->

This page keeps humans and AI coding partners pointed at the real goal in plain English. Use it as a compass, not process handcuffs: build a solid baseline first, experiment freely once it works, record what missed so you never repeat the exact same dead end twice, and fix side bugs in the background without derailing the main job.

## 1. Goal

- **What this project does and who it helps:** _Write one or two plain-English sentences._
- **What winning looks like right now:** _Describe the concrete outcome that matters most._

## 2. Base Camp (Nail the Core First)

Get the core job working cleanly, reliably, and straightforwardly before adding extra layers. Avoid drifting two degrees at a time into premature complexity.

- [ ] Core workflow runs end to end and is verified
- [ ] Essential safety, data, and error checks are in place

## 3. Open Lab (Creative Freedom Once Base Camp Works)

Once Base Camp is solid and protected, test ambitious ideas here to beat the baseline without muddying or slowing down Base Camp. Two misses never mean give up; log what happened and try a fresh angle.

- **Active experiments:** _None yet - get Base Camp solid first._
- **Tried and ruled out (do not repeat verbatim):** _None logged yet._

## 4. Plain-English Project Buckets

Group ideas and tasks under normal feature names that belong to this project, plus **Background Fixes** for side bugs spotted mid-task.

| Bucket | What belongs here | Current status |
| --- | --- | --- |
| Core Product | Main user-facing workflow and reliability | Starting |
| Background Fixes | Side bugs and cleanup handled by helper lanes on isolated files or worktrees | Ongoing |

## 5. Key Metrics

Track a few real numbers computed by code or tests (never guessed) that show whether changes actually improved the project.

| Metric | Base Camp Baseline | Target | Current | How it is measured |
| --- | --- | --- | --- | --- |
| _Example: Primary workflow pass rate_ | _TBD_ | _100%_ | _TBD_ | _Automated check or test command_ |
"""
_publish_if_missing(root, scorecard_path, ".SCORECARD.md.tmp.",
                    scorecard.encode("utf-8"), "scorecard", scorecard_fault)
PY

# Installation applies each checksum-bound reviewed file mode. Initialization
# never normalizes or broadens permissions; byte-identical local mode choices
# and intentionally non-executable compatibility helpers remain untouched.

echo "Project-local initialization complete for: $PROJECT_NAME"
echo "Credentials, providers, packages, global editor state, services, and external sync: not accessed."
