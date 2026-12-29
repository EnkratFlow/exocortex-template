#!/bin/bash
# Exocortex public-v2 installer. It installs one pinned local source into the
# current project, preserves project data, and never changes global state.

set -euo pipefail

PROJECT_NAME="${1:-$(basename "$PWD")}"
SOURCE_INPUT="${EXOCORTEX_LOCAL_SOURCE:-}"
CANDIDATE_DIGEST="${EXOCORTEX_CANDIDATE_DIGEST:-}"
TARGET_ROOT="$(pwd -P)"

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

NL=$'\n'

sha256_file() {
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'
    elif command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" 2>/dev/null | awk '{print $1}'
    else
        fail "shasum or sha256sum is required"
    fi
}

if [ -z "$SOURCE_INPUT" ]; then
    fail "EXOCORTEX_LOCAL_SOURCE must name an exact pinned local template; unpinned remote install is disabled"
fi
[ -d "$SOURCE_INPUT" ] || fail "local template source is not a directory"
[ -f "$SOURCE_INPUT/install.sh" ] || fail "local template source is missing install.sh"
[ "$TARGET_ROOT" != "/" ] || fail "refusing to install into filesystem root"
[ "$TARGET_ROOT" != "${HOME:-/__no_home__}" ] || fail "refusing to install into the user home directory"

SOURCE_ROOT="$(cd "$SOURCE_INPUT" && pwd -P)"
[ "$SOURCE_ROOT" != "$TARGET_ROOT" ] || fail "template source and install target must be different directories"
case "$SOURCE_ROOT/" in "$TARGET_ROOT/"*) fail "template source must not be inside the install target" ;; esac
case "$TARGET_ROOT/" in "$SOURCE_ROOT/"*) fail "install target must not be inside the template source" ;; esac
[[ "$CANDIDATE_DIGEST" =~ ^[0-9a-f]{64}$ ]] || fail "EXOCORTEX_CANDIDATE_DIGEST must be the separately approved SHA-256 of SHA256SUMS"
[ -f "$SOURCE_ROOT/SHA256SUMS" ] && [ ! -L "$SOURCE_ROOT/SHA256SUMS" ] \
    || fail "local template source is missing a regular non-symlink SHA256SUMS"

TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/exocortex-install.XXXXXX")"
SOURCE_COPY="$TMP_ROOT/source"
MANIFEST_NEW="$TMP_ROOT/manifest-new"
LISTED_SUMS="$TMP_ROOT/listed-sums"
APPROVED_SUMS="$TMP_ROOT/SHA256SUMS.approved"
APPROVED_PUBLIC_CHECKER="$TMP_ROOT/check-public-release.approved.py"
trap 'rm -rf "$TMP_ROOT"' EXIT
mkdir -p "$SOURCE_COPY" "$TMP_ROOT/home" "$TMP_ROOT/tmp"
chmod 0700 "$TMP_ROOT"
: > "$MANIFEST_NEW"
: > "$LISTED_SUMS"

# Copy the approved manifest into the private installer directory before using
# it as authority. Any concurrent source change can then only make later staged
# validation fail; it cannot change which checker bytes are authorized.
cp "$SOURCE_ROOT/SHA256SUMS" "$APPROVED_SUMS"
chmod 0600 "$APPROVED_SUMS"
SOURCE_SUMS_DIGEST="$(sha256_file "$APPROVED_SUMS")"
[ "$SOURCE_SUMS_DIGEST" = "$CANDIDATE_DIGEST" ] || fail "local template candidate digest does not match the separately approved digest"

# EXOCORTEX_PYTHON names the interpreter explicitly; scripts/windows.ps1 sets
# it because Git Bash's python3 is often the Microsoft Store alias, which
# prints "Python was not found" instead of running. Otherwise use the first
# python3 or python on PATH that really runs Python 3.9+.
python_works() {
    "$1" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' >/dev/null 2>&1
}
HOST_PYTHON="${EXOCORTEX_PYTHON:-}"
if [ -n "$HOST_PYTHON" ]; then
    python_works "$HOST_PYTHON" || fail "EXOCORTEX_PYTHON is not a working Python 3.9+: $HOST_PYTHON"
else
    for python_name in python3 python; do
        HOST_PYTHON="$(command -v "$python_name" 2>/dev/null || true)"
        [ -n "$HOST_PYTHON" ] && python_works "$HOST_PYTHON" && break
        HOST_PYTHON=""
    done
    [ -n "$HOST_PYTHON" ] || fail "python3 is required to validate the candidate (Python 3.9+; on Windows set EXOCORTEX_PYTHON or use scripts/windows.ps1, because the Microsoft Store alias does not run Python)"
fi
case "$HOST_PYTHON" in /*) ;; *) fail "python3 must resolve to an absolute host path" ;; esac
SANITIZED_PATH="$(dirname "$HOST_PYTHON"):/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin"

# The sanitized PATH above is a fixed list of Unix-style directories, so the
# checker's own PATH-based fallback for an unnamed Git executable finds
# nothing there on Windows either: Git for Windows lives under its own
# mingw64/bin, never under /usr/bin. Resolve the host's Git here, in the
# unsandboxed shell that still has the real PATH, and hand the checker an
# explicit --git-executable pinned by digest — validated exactly as strictly
# as any operator-supplied path, per configure_git_executable().
#
# A caller that already pre-sanitizes its own environment before invoking
# this script (safe-update.sh's rehearsal, for one) starts install.sh with
# PATH already scrubbed, so command -v git below would find nothing even
# though the caller resolved a trustworthy Git moments earlier in its own,
# still-unsanitized shell. EXOCORTEX_GIT_EXECUTABLE(_SHA256) lets such a
# caller pass that resolution straight through instead of losing it.
GIT_CHECKER_ARGS=()
if [ -n "${EXOCORTEX_GIT_EXECUTABLE:-}" ]; then
    GIT_CHECKER_ARGS=(--git-executable "$EXOCORTEX_GIT_EXECUTABLE")
    if [ -n "${EXOCORTEX_GIT_EXECUTABLE_SHA256:-}" ]; then
        GIT_CHECKER_ARGS+=(--git-executable-sha256 "$EXOCORTEX_GIT_EXECUTABLE_SHA256")
    fi
elif command -v cygpath >/dev/null 2>&1; then
    HOST_GIT="$(command -v git || true)"
    if [ -n "$HOST_GIT" ]; then
        HOST_GIT_WIN="$(cygpath -w "$HOST_GIT" 2>/dev/null || true)"
        case "$HOST_GIT_WIN" in
            [A-Za-z]:\\*)
                GIT_CHECKER_ARGS=(--git-executable "$HOST_GIT_WIN" --git-executable-sha256 "$(sha256_file "$HOST_GIT")")
                ;;
        esac
    fi
fi

run_candidate_python() {
    (
        cd "$TMP_ROOT"
        env -i \
            PATH="$SANITIZED_PATH" \
            HOME="$TMP_ROOT/home" \
            TMPDIR="$TMP_ROOT/tmp" \
            LC_ALL=C LANG=C PYTHONDONTWRITEBYTECODE=1 \
            "$HOST_PYTHON" -I "$@"
    )
}

run_trusted_python() {
    (
        cd "$TMP_ROOT"
        env -i \
            PATH="$SANITIZED_PATH" \
            HOME="$TMP_ROOT/home" \
            TMPDIR="$TMP_ROOT/tmp" \
            LC_ALL=C LANG=C PYTHONDONTWRITEBYTECODE=1 \
            "$HOST_PYTHON" -I "$@"
    )
}

# Bind the release-surface checker to the already approved manifest before
# executing it, then reject forbidden tracked or untracked source data before
# any source byte is staged. Output contains metadata only, never matches.
PUBLIC_CHECKER_REL="scripts/check-public-release.py"
PUBLIC_CHECKER="$SOURCE_ROOT/$PUBLIC_CHECKER_REL"
[ -f "$PUBLIC_CHECKER" ] && [ ! -L "$PUBLIC_CHECKER" ] \
    || fail "local template source is missing the public-release checker"
EXPECTED_CHECKER_HASH="$(awk -v path="$PUBLIC_CHECKER_REL" 'substr($0,67)==path {print substr($0,1,64)}' "$APPROVED_SUMS")"
[[ "$EXPECTED_CHECKER_HASH" =~ ^[0-9a-f]{64}$ ]] \
    || fail "public-release checker is not uniquely bound by SHA256SUMS"
cp "$PUBLIC_CHECKER" "$APPROVED_PUBLIC_CHECKER"
chmod 0600 "$APPROVED_PUBLIC_CHECKER"
[ "$(sha256_file "$APPROVED_PUBLIC_CHECKER")" = "$EXPECTED_CHECKER_HASH" ] \
    || fail "public-release checker does not match the approved manifest"
run_candidate_python "$APPROVED_PUBLIC_CHECKER" --root "$SOURCE_ROOT" --source-tree ${GIT_CHECKER_ARGS[@]+"${GIT_CHECKER_ARGS[@]}"} \
    || fail "template source violates the public-release boundary"

# Copy without repository metadata or credential files. Source validation above
# makes exclusions defense in depth rather than silent omission. This is staging only;
# target mutation starts after the complete integrity check.
if command -v rsync >/dev/null 2>&1 && [ "${EXOCORTEX_FORCE_TAR_STAGE:-0}" != "1" ]; then
    rsync -a --exclude='.git' --exclude='.env' --exclude='.envrc' \
        --exclude='*/.env' --exclude='*/.envrc' \
        --exclude='__pycache__' --exclude='*.pyc' --exclude='*.pyo' \
        "$SOURCE_ROOT/" "$SOURCE_COPY/"
else
    (cd "$SOURCE_ROOT" && tar cf - --exclude='.git' --exclude='.env' \
        --exclude='.envrc' --exclude='*/.env' --exclude='*/.envrc' \
        --exclude='__pycache__' --exclude='*.pyc' --exclude='*.pyo' .) \
        | (cd "$SOURCE_COPY" && tar xpf -)
fi
STAGED_LINK="$(find "$SOURCE_COPY" -type l -print -quit 2>/dev/null)" \
    || fail "staged template topology could not be inspected safely"
[ -z "$STAGED_LINK" ] || fail "staged template contains a symlink: ${STAGED_LINK#"$SOURCE_COPY/"}"
[ -f "$SOURCE_COPY/SHA256SUMS" ] && [ ! -L "$SOURCE_COPY/SHA256SUMS" ] \
    || fail "staged SHA256SUMS must be a regular non-symlink file"
STAGED_SUMS_DIGEST="$(sha256_file "$SOURCE_COPY/SHA256SUMS")"
[ "$STAGED_SUMS_DIGEST" = "$CANDIDATE_DIGEST" ] || fail "staged template changed after candidate approval"

file_hash() {
    sha256_file "$1"
}

file_mode() {
    run_trusted_python -c 'import os,stat,sys; print(format(stat.S_IMODE(os.stat(sys.argv[1]).st_mode), "04o"))' "$TARGET_ROOT/$1"
}

file_link_count() {
    run_trusted_python -c 'import os,sys; print(os.lstat(sys.argv[1]).st_nlink)' "$TARGET_ROOT/$1"
}

COPY_COUNT=0
INSTALL_FAULT_AFTER="${EXOCORTEX_TEST_INSTALL_FAULT_AFTER_COPIES:-0}"
if ! [[ "$INSTALL_FAULT_AFTER" =~ ^[0-9]+$ ]]; then
    fail "test install fault count must be a non-negative integer"
fi
if [ "$INSTALL_FAULT_AFTER" -gt 0 ] && [ "${EXOCORTEX_TEST_MODE:-0}" != "1" ]; then
    fail "test install fault injection requires EXOCORTEX_TEST_MODE=1"
fi

SCORECARD_FAULT="${EXOCORTEX_TEST_INIT_SCORECARD_FAULT:-}"
if [ -n "$SCORECARD_FAULT" ]; then
    [ "${EXOCORTEX_TEST_MODE:-0}" = 1 ] || fail "scorecard fault injection requires explicit test mode"
    case "$SCORECARD_FAULT" in
        write|file-fsync|directory-fsync) ;;
        *) fail "unknown test-only scorecard fault" ;;
    esac
fi

record_copy_and_maybe_fault() {
    COPY_COUNT=$((COPY_COUNT + 1))
    if [ "$INSTALL_FAULT_AFTER" -gt 0 ] && [ "$COPY_COUNT" -ge "$INSTALL_FAULT_AFTER" ]; then
        fail "injected test-only install fault after $COPY_COUNT copies"
    fi
}

is_legacy_session_context_backup_relpath() {
    case "$1" in
        SESSION_CONTEXT_BACKUP_*.md)
            case "$1" in */*) return 1 ;; *) return 0 ;; esac
            ;;
    esac
    return 1
}

is_data_relpath() {
    is_legacy_session_context_backup_relpath "$1" && return 0
    [ "$1" = ".env.example" ] && return 1
    case "$1" in
        SESSION_CONTEXT.md|SESSION_CONTEXT.md.backup|SESSION_CONTEXT.local.md|TODO.md|LESSONS.md|PROJECT_MEMORY.md|OPEN_DECISIONS.md|subconscious_patterns.md|.env|.env.*|.envrc|*/.env|*/.env.*|*/.envrc|.project-name|.install-manifest|.hub_enabled|.hub_disabled)
            return 0 ;;
        events/*|archive/*|hub/*|local/*|planning/*|work-items/*|knowledge/*)
            return 0 ;;
        control/ACTIVE_WORK.md|control/BRANCH_POLICY.md|control/REPO_STATE.md|control/EXECUTOR_REGISTRY.json|control/EXTERNAL_SYNC_POLICY.json|control/INTERRUPTS.md|control/BACKLOG.md|control/ROADMAP.md|control/ARCH_OVERVIEW.md|control/REPO_ORGANIZATION_REPORT.md)
            return 0 ;;
        *) return 1 ;;
    esac
}

is_integrity_scope() {
    local rel="$1"
    [ "$rel" = ".exocortex/.env.example" ] && return 0
    case "$rel" in
        SHA256SUMS|.git|.git/*|.env|.env.*|.envrc|*/.env|*/.env.*|*/.envrc|__pycache__/*|*/__pycache__/*|*.pyc|*.pyo) return 1 ;;
        .exocortex/*)
            local exo_rel="${rel#.exocortex/}"
            is_data_relpath "$exo_rel" && return 1
            return 0 ;;
        *) return 0 ;;
    esac
}

sha256_check_batch() {
    # One process verifies every listed digest. A failure is never reported
    # from here; the caller then re-checks file by file for the exact error.
    if command -v shasum >/dev/null 2>&1; then
        (cd "$SOURCE_COPY" && shasum -a 256 -c --status "$1" >/dev/null 2>&1)
    elif command -v sha256sum >/dev/null 2>&1; then
        (cd "$SOURCE_COPY" && sha256sum -c --status "$1" >/dev/null 2>&1)
    else
        return 1
    fi
}

verify_integrity() {
    local sums="$SOURCE_COPY/SHA256SUMS"
    [ -f "$sums" ] || fail "SHA256SUMS is required"
    [ -s "$sums" ] || fail "SHA256SUMS is empty"

    local line hash rel actual listed="$NL" batch_verified=false
    if sha256_check_batch "$sums"; then
        batch_verified=true
    fi
    while IFS= read -r line || [ -n "$line" ]; do
        [ -z "$line" ] && continue
        case "$line" in \#*) continue ;; esac
        [[ "$line" =~ ^[0-9a-f]{64}\ \ [^/].*$ ]] || fail "malformed SHA256SUMS entry"
        hash="${line:0:64}"
        rel="${line:66}"
        case "/$rel/" in */../*|*/./*) fail "unsafe SHA256SUMS path" ;; esac
        [ "$rel" != "SHA256SUMS" ] || fail "SHA256SUMS cannot checksum itself"
        is_integrity_scope "$rel" || fail "checksum entry is outside the public code-plane scope: $rel"
        case "$listed" in
            *"$NL$rel$NL"*) fail "duplicate SHA256SUMS path: $rel" ;;
        esac
        listed="$listed$rel$NL"
        echo "$rel" >> "$LISTED_SUMS"
        [ -f "$SOURCE_COPY/$rel" ] || fail "checksum-listed file is missing: $rel"
        if [ "$batch_verified" != true ]; then
            actual="$(file_hash "$SOURCE_COPY/$rel")"
            [ "$actual" = "$hash" ] || fail "checksum mismatch: $rel"
        fi
    done < "$sums"

    while IFS= read -r file; do
        rel="${file#$SOURCE_COPY/}"
        is_integrity_scope "$rel" || continue
        case "$listed" in
            *"$NL$rel$NL"*) ;;
            *) fail "code-plane file missing from SHA256SUMS: $rel" ;;
        esac
    done < <(find "$SOURCE_COPY" -type f | sort)
}

verify_integrity

# One reviewed digest per source file, readable with a builtin instead of a
# hashing process per copy. Keys are the relative path with "/" encoded.
DIGEST_INDEX="$TMP_ROOT/digests"
mkdir -p "$DIGEST_INDEX"
while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    case "$line" in \#*) continue ;; esac
    key="${line:66}"
    key="${key//\//%2F}"
    printf '%s\n' "${line:0:64}" > "$DIGEST_INDEX/$key"
done < "$SOURCE_COPY/SHA256SUMS"

verify_file_modes() {
    run_trusted_python - "$SOURCE_COPY" <<'PY'
import re
import stat
import sys
from pathlib import Path, PurePosixPath

root = Path(sys.argv[1]).resolve(strict=True)
sums = root / "SHA256SUMS"
modes = root / "FILEMODES"
if modes.is_symlink() or not modes.is_file():
    raise SystemExit("FILEMODES must be a regular non-symlink file")

checksum_paths = []
for line in sums.read_text(encoding="utf-8").splitlines():
    match = re.fullmatch(r"[0-9a-f]{64}  ([^/].*)", line)
    if match is None:
        raise SystemExit("invalid SHA256SUMS while validating file modes")
    checksum_paths.append(match.group(1))

mode_records = {}
mode_paths = []
for line in modes.read_text(encoding="utf-8").splitlines():
    match = re.fullmatch(r"(0644|0755)  ([^/].*)", line)
    if match is None:
        raise SystemExit("malformed FILEMODES entry")
    mode_text, relative = match.groups()
    path = PurePosixPath(relative)
    if relative in mode_records or ".." in path.parts or "." in path.parts:
        raise SystemExit("unsafe or duplicate FILEMODES path")
    mode_records[relative] = int(mode_text, 8)
    mode_paths.append(relative)

expected_mode_paths = set(checksum_paths) | {"SHA256SUMS"}
if (
    checksum_paths != sorted(checksum_paths)
    or mode_paths != sorted(mode_paths)
    or set(mode_records) != expected_mode_paths
):
    raise SystemExit("FILEMODES must bind the sorted SHA256SUMS paths plus SHA256SUMS itself")

import os

for relative in sorted(expected_mode_paths):
    path = root / relative
    if path.is_symlink() or not path.is_file():
        raise SystemExit(f"FILEMODES path is not a regular file: {relative}")
    if os.name == "nt":
        # Windows has no representable analog of the POSIX executable bit:
        # os.stat().st_mode there is synthesized purely from the read-only
        # attribute, so every writable file reads 0o666 regardless of
        # whether FILEMODES expects 0644 or 0755 -- there is no bit to
        # compare. Every other guarantee here (regular, non-symlink,
        # digest-bound, single-hard-link at copy time) still applies.
        continue
    actual = stat.S_IMODE(path.stat().st_mode)
    if actual != mode_records[relative]:
        raise SystemExit(f"FILEMODES mismatch: {relative}")
PY
}

verify_file_modes || fail "candidate file-mode inventory failed validation"

# One bound mode per source file, readable with a builtin. FILEMODES was just
# validated: every line is "0644  path" or "0755  path".
MODE_INDEX="$TMP_ROOT/modes"
mkdir -p "$MODE_INDEX"
while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    key="${line:6}"
    key="${key//\//%2F}"
    printf '%s\n' "${line:0:4}" > "$MODE_INDEX/$key"
done < "$SOURCE_COPY/FILEMODES"

ADAPTER_GENERATOR="$SOURCE_COPY/.exocortex/scripts/generate_command_adapters.py"
ADAPTER_MATRIX="$SOURCE_COPY/.exocortex/provider-adapters.json"
RETIREMENTS="$TMP_ROOT/legacy-retirements.tsv"
[ -f "$ADAPTER_GENERATOR" ] || fail "template source is missing the provider-adapter generator"
[ -f "$ADAPTER_MATRIX" ] || fail "template source is missing the provider-adapter matrix"
run_candidate_python "$ADAPTER_GENERATOR" --check >/dev/null \
    || fail "generated provider adapters do not match the canonical 24-command registry"
run_trusted_python - "$ADAPTER_MATRIX" > "$RETIREMENTS" <<'PY'
import json, re, sys
from pathlib import PurePosixPath

# Windows' default text-mode stdout translates '\n' to '\r\n' on write, even
# when stdout is redirected to a file rather than a console. Every entry
# this prints becomes a line the shell later reads with `read -r legacy
# replacement`; a trailing \r then rides along as part of whichever field
# was last on the line, defeating the empty-replacement check
# (`[ -z "$replacement" ]` is false for a lone "\r") and, for entries with a
# leading path component after it, corrupting the path itself. LF-only
# output is a no-op on POSIX, where stdout is already LF.
sys.stdout.reconfigure(newline="\n")

matrix = json.load(open(sys.argv[1], encoding='utf-8'))
legacy_items = matrix.get('legacy_retirements')
windsurf_items = matrix.get('windsurf_retirements')
if not isinstance(legacy_items, list) or len(legacy_items) != 55:
    raise SystemExit('invalid legacy retirement matrix')
if not isinstance(windsurf_items, list) or len(windsurf_items) != 25:
    raise SystemExit('invalid Windsurf retirement matrix')
seen = set()
for item in legacy_items:
    if not isinstance(item, dict):
        raise SystemExit('invalid legacy retirement entry')
    legacy = item.get('path')
    replacement = item.get('replacement')
    if not isinstance(legacy, str) or not isinstance(replacement, str):
        raise SystemExit('invalid legacy retirement path')
    for value in (legacy, replacement):
        path = PurePosixPath(value)
        if value.startswith('/') or '..' in path.parts or '\t' in value or '\n' in value:
            raise SystemExit('unsafe legacy retirement path')
    if legacy in seen or not (
        re.fullmatch(r'\.agents/skills/[a-z0-9-]+/SKILL\.md', replacement)
        or re.fullmatch(r'\.claude/skills/[a-z0-9-]+/SKILL\.md', replacement)
        or replacement == 'CLAUDE.md'
        or (replacement == '' and re.fullmatch(r'\.cursor/rules/[0-9a-z-]+\.mdc', legacy))
    ):
        raise SystemExit('invalid legacy retirement mapping')
    seen.add(legacy)
    print(f'{legacy}\t{replacement}')
for legacy in windsurf_items:
    if not isinstance(legacy, str):
        raise SystemExit('invalid Windsurf retirement path')
    path = PurePosixPath(legacy)
    if legacy.startswith('/') or '..' in path.parts or '\t' in legacy or '\n' in legacy:
        raise SystemExit('unsafe Windsurf retirement path')
    if legacy in seen or not (
        re.fullmatch(r'\.windsurf/workflows/[a-z0-9-]+\.md', legacy)
        or legacy == '.windsurfrules'
    ):
        raise SystemExit('invalid Windsurf retirement mapping')
    seen.add(legacy)
    print(f'{legacy}\t')
PY
[ "$(wc -l < "$RETIREMENTS" | tr -d ' ')" = "80" ] \
    || fail "provider-adapter retirement matrix is incomplete"

MANIFEST=".exocortex/.install-manifest"

manifest_get() {
    local key="$1 "
    [ -f "$MANIFEST" ] && awk -v k="$key" 'index($0,k)==1{print $2;exit}' "$MANIFEST" || true
}

# Fingerprints ("path sha256") of every installed-path file version the
# template has committed. A file whose bytes match one of them is unmodified
# template content even when this checkout has no manifest: a fresh clone, or
# an install from before the manifest was committed. Such a file may be
# replaced or retired; anything else is owner content and is preserved.
TEMPLATE_HISTORY="$SOURCE_COPY/.exocortex/template-file-history.txt"

is_shipped_bytes() {
    local rel="$1" digest="$2" installed
    installed="$(manifest_get "$rel")"
    if [ -n "$installed" ] && [ "$digest" = "$installed" ]; then
        return 0
    fi
    [ -f "$TEMPLATE_HISTORY" ] && grep -Fqx -- "$rel $digest" "$TEMPLATE_HISTORY"
}

record_manifest() {
    # Append only; the finalization step keeps the last digest recorded for
    # each path, which is what the per-call rewrite used to guarantee.
    local path="$1" digest="$2"
    printf '%s %s\n' "$path" "$digest" >> "$MANIFEST_NEW"
}

retire_legacy_adapters() {
    local phase="${1:-}" legacy replacement replacement_source_hash replacement_target_hash
    local current_hash current_mode installed_hash
    case "$phase" in pre|post) ;; *) fail "invalid legacy retirement phase" ;; esac
    while IFS=$'\t' read -r legacy replacement; do
        [ -n "$legacy" ] || fail "invalid legacy retirement row"
        # This path is both a historical retirement and the current Cursor
        # adapter destination. Retire its manifest-owned predecessor before
        # copying the replacement so an already-current file is never removed.
        if [ "$phase" = pre ] && [ "$legacy" != ".cursor/skills/onboard/SKILL.md" ]; then
            continue
        fi
        if [ "$phase" = post ] && [ "$legacy" = ".cursor/skills/onboard/SKILL.md" ]; then
            continue
        fi
        [ -e "$legacy" ] || continue
        assert_safe_target_file_path "$legacy"
        installed_hash="$(manifest_get "$legacy")"
        if [ -n "$replacement" ]; then
            assert_safe_target_file_path "$replacement"
            if [ ! -f "$SOURCE_COPY/$replacement" ] || [ ! -f "$replacement" ]; then
                [ -n "$installed_hash" ] && record_manifest "$legacy" "$installed_hash"
                echo "EXOCORTEX_ADAPTER_COLLISION_PRESERVED: $legacy (canonical replacement unavailable: $replacement)"
                report_preserved_legacy_command_drift "$legacy"
                continue
            fi
            replacement_source_hash="$(file_hash "$SOURCE_COPY/$replacement")"
            replacement_target_hash="$(file_hash "$replacement")"
            if [ "$replacement_source_hash" != "$replacement_target_hash" ]; then
                [ -n "$installed_hash" ] && record_manifest "$legacy" "$installed_hash"
                echo "EXOCORTEX_ADAPTER_COLLISION_PRESERVED: $legacy (customized replacement preserved: $replacement)"
                report_preserved_legacy_command_drift "$legacy"
                continue
            fi
        fi
        current_hash="$(file_hash "$legacy")"
        current_mode="$(file_mode "$legacy")"
        if is_shipped_bytes "$legacy" "$current_hash" \
            && [ "$current_mode" = "0644" ]; then
            rm -- "$legacy"
            echo "retired template-managed legacy adapter: $legacy"
        else
            [ -n "$installed_hash" ] && record_manifest "$legacy" "$installed_hash"
            echo "EXOCORTEX_ADAPTER_COLLISION_PRESERVED: $legacy (customized bytes/mode or unknown legacy adapter)"
            report_preserved_legacy_command_drift "$legacy"
        fi
    done < "$RETIREMENTS"
}

# Ancestor directories already verified during this run as existing,
# non-symlink directories. Only the installer mutates the target while it runs,
# so a verified ancestor is not re-walked for every file. The final path
# component is always checked fresh. Same rejections as before, far fewer
# shell steps: this walk was half of every install's wall time.
SAFE_ANCESTORS="$NL"
# The path verified by the most recent walk. Callers verify the same path two
# or three times in a row (parent, file, copy); the repeat walks are skipped
# until the installer itself creates a directory, which clears this.
LAST_SAFE_REL=""

assert_safe_target_path() {
    local rel="$1" current="$TARGET_ROOT" rest part
    if [ -n "$LAST_SAFE_REL" ] && [ "$rel" = "$LAST_SAFE_REL" ]; then
        return 0
    fi
    case "$rel" in
        ""|/*|.|..|../*|*/../*|*/..) fail "unsafe install target path: $rel" ;;
    esac
    rest="${rel%/}"
    while :; do
        part="${rest%%/*}"
        [ -n "$part" ] && [ "$part" != "." ] && [ "$part" != ".." ] || fail "unsafe install target path: $rel"
        current="$current/$part"
        if [ "$rest" = "$part" ]; then
            [ ! -L "$current" ] || fail "refusing target path with symlink component: $rel"
            break
        fi
        case "$SAFE_ANCESTORS" in
            *"$NL$current$NL"*) ;;
            *)
                [ ! -L "$current" ] || fail "refusing target path with symlink component: $rel"
                if [ -e "$current" ]; then
                    [ -d "$current" ] || fail "target ancestor is not a directory: $rel"
                    SAFE_ANCESTORS="$SAFE_ANCESTORS$current$NL"
                fi
                ;;
        esac
        rest="${rest#*/}"
    done
    LAST_SAFE_REL="$rel"
}

assert_safe_target_file_path() {
    local rel="$1"
    assert_safe_target_path "$rel"
    if [ -e "$rel" ] && [ ! -f "$rel" ]; then
        fail "target file path is not a regular file: $rel"
    fi
}

assert_no_external_links() {
    # Checked by the batched preflight for every target, and again here right
    # before an existing regular file is overwritten in place, which is the
    # only write that could reach a hard-linked file elsewhere.
    local rel="$1"
    if [ -e "$rel" ] && [ "$(file_link_count "$rel")" != "1" ]; then
        fail "target file path has external hard links: $rel"
    fi
}

assert_safe_target_dir_path() {
    local rel="$1"
    assert_safe_target_path "$rel"
    if [ -e "$rel" ] && [ ! -d "$rel" ]; then
        fail "target directory path is not a directory: $rel"
    fi
}

VERIFIED_PARENTS="$NL"

ensure_target_parent() {
    local rel="$1" parent parent_real
    assert_safe_target_path "$rel"
    parent="${rel%/*}"
    [ "$parent" != "$rel" ] || parent="."
    if [ "$parent" != "." ]; then
        case "$VERIFIED_PARENTS" in
            *"$NL$parent$NL"*)
                if [ -d "$parent" ] && [ ! -L "$parent" ]; then
                    return 0
                fi
                ;;
        esac
        mkdir -p -- "$parent"
        LAST_SAFE_REL=""
        assert_safe_target_path "$rel"
        parent_real="$(cd "$parent" && pwd -P)"
        case "$parent_real/" in "$TARGET_ROOT/"*) ;; *) fail "target parent escapes the install target: $rel" ;; esac
        VERIFIED_PARENTS="$VERIFIED_PARENTS$parent$NL"
    fi
}

ensure_target_dir() {
    local rel="$1" resolved
    assert_safe_target_dir_path "$rel"
    mkdir -p -- "$rel"
    LAST_SAFE_REL=""
    assert_safe_target_dir_path "$rel"
    resolved="$(cd "$rel" && pwd -P)"
    case "$resolved/" in "$TARGET_ROOT/"*) ;; *) fail "target directory escapes the install target: $rel" ;; esac
}


copy_with_bound_mode() {
    local source_file="$1"
    local target_file="$2"
    local source_rel key expected_mode=""
    source_rel="${source_file#"$SOURCE_COPY/"}"
    key="${source_rel//\//%2F}"
    [ -f "$MODE_INDEX/$key" ] && read -r expected_mode < "$MODE_INDEX/$key"
    [[ "$expected_mode" =~ ^0(644|755)$ ]] || fail "source file lacks a bound mode: $source_rel"
    cp -p "$source_file" "$target_file"
    chmod "$expected_mode" "$target_file"
    [ -f "$target_file" ] && [ ! -L "$target_file" ] \
        || fail "copied target is not a regular non-symlink file: $target_file"
    cmp -s "$source_file" "$target_file" \
        || fail "copied target bytes do not match the reviewed source: $target_file"
    # Mode, regular-file, and link-count verification of every copied target
    # runs once in verify_copied_targets before the manifest is finalized.
    printf '%s\t%s\n' "$expected_mode" "$target_file" >> "$COPIED_TARGETS"
    record_copy_and_maybe_fault
}

verify_copied_targets() {
    local message
    [ -s "$COPIED_TARGETS" ] || return 0
    message="$(run_trusted_python - "$TARGET_ROOT" "$COPIED_TARGETS" <<'PY'
import os
import stat
import sys

root, listing = sys.argv[1], sys.argv[2]
with open(listing, encoding="utf-8") as handle:
    for line in handle:
        line = line.rstrip("\n")
        if not line:
            continue
        mode_text, rel = line.split("\t", 1)
        info = os.lstat(os.path.join(root, rel))
        if stat.S_ISLNK(info.st_mode) or not stat.S_ISREG(info.st_mode):
            print(f"copied target is not a regular non-symlink file: {rel}")
            sys.exit(1)
        # See the matching skip in verify_file_modes: Windows has no
        # representable analog of the POSIX executable bit to compare.
        if os.name != "nt" and format(stat.S_IMODE(info.st_mode), "04o") != mode_text:
            print(f"copied target mode does not match the reviewed source: {rel}")
            sys.exit(1)
        if info.st_nlink != 1:
            print(f"target file path has external hard links: {rel}")
            sys.exit(1)
PY
)" || fail "$message"
}

is_generated_command_adapter() {
    local target_file="$1" command_name
    case "$target_file" in
        .agents/skills/*/SKILL.md)
            command_name="${target_file#.agents/skills/}"
            command_name="${command_name%/SKILL.md}"
            ;;
        .claude/skills/*/SKILL.md)
            command_name="${target_file#.claude/skills/}"
            command_name="${command_name%/SKILL.md}"
            ;;
        .cursor/skills/*/SKILL.md)
            command_name="${target_file#.cursor/skills/}"
            command_name="${command_name%/SKILL.md}"
            ;;
        *) return 1 ;;
    esac
    [ -f "$SOURCE_COPY/.exocortex/commands/$command_name.json" ]
}

is_command_authority_path() {
    case "$1" in
        AI_START_HERE.md|.exocortex/AI_BOOTSTRAP.md|.exocortex/COMMAND_SYSTEM.md|.exocortex/commands/*.json)
            return 0 ;;
    esac
    is_generated_command_adapter "$1"
}

is_root_instruction_adapter() {
    case "$1" in
        CLAUDE.md|AGENTS.md|.cursorrules|.rules|.github/copilot-instructions.md) return 0 ;;
        *) return 1 ;;
    esac
}

contains_known_stale_command_guidance() {
    LC_ALL=C grep -Eiq \
        'HYBRID[[:space:]]+PATTERN|sync_event_to_vault\.sh|/tmp/save_event\.md|Phase[[:space:]]+checkpoint|haiku[[:space:]-]+(tier[[:space:]-]+)?subagent|all[[:space:]]+20[[:space:]]+commands|strip[[:space:]]+(the[[:space:]]+)?/[[:space:]]*prefix' \
        "$1"
}

report_preserved_command_drift() {
    local target_file="$1"
    if is_command_authority_path "$target_file"; then
        echo "EXOCORTEX_COMMAND_AUTHORITY_COLLISION_PRESERVED: $target_file (reviewed reconciliation required before live apply)"
    elif is_root_instruction_adapter "$target_file" \
        && contains_known_stale_command_guidance "$target_file"; then
        echo "EXOCORTEX_STALE_COMMAND_GUIDANCE_PRESERVED: $target_file (matching command JSON remains authoritative; reviewed reconciliation required before live apply)"
    fi
}

report_preserved_legacy_command_drift() {
    case "$1" in
        .cursor/commands/*.md|.claude/commands/*.md|\
        .cursor/rules/00-ide-model-router.mdc|\
        .cursor/rules/01-project-bootstrap.mdc|\
        .cursor/rules/10-context-budget.mdc|\
        .cursor/rules/20-output-budget.mdc)
            echo "EXOCORTEX_COMMAND_AUTHORITY_COLLISION_PRESERVED: $1 (legacy command authority requires reviewed reconciliation)"
            ;;
    esac
}

safe_copy_file() {
    local source_file="$1"
    local target_file="$2"
    [ -f "$source_file" ] || return 0
    ensure_target_parent "$target_file"
    assert_safe_target_file_path "$target_file"
    local source_hash="" current_hash installed_hash key
    key="${source_file#"$SOURCE_COPY/"}"
    key="${key//\//%2F}"
    if [ -f "$DIGEST_INDEX/$key" ]; then
        read -r source_hash < "$DIGEST_INDEX/$key"
    else
        source_hash="$(file_hash "$source_file")"
    fi
    if [ ! -e "$target_file" ]; then
        copy_with_bound_mode "$source_file" "$target_file"
        record_manifest "$target_file" "$source_hash"
        return 0
    fi
    [ -f "$target_file" ] || fail "target path is not a regular file: $target_file"
    [ ! -L "$target_file" ] || fail "refusing to replace symlink target: $target_file"
    if cmp -s "$source_file" "$target_file"; then
        current_hash="$source_hash"
    else
        current_hash="$(file_hash "$target_file")"
    fi
    installed_hash="$(manifest_get "$target_file")"
    if [ "$current_hash" = "$source_hash" ]; then
        record_manifest "$target_file" "$source_hash"
    elif is_shipped_bytes "$target_file" "$current_hash"; then
        assert_no_external_links "$target_file"
        copy_with_bound_mode "$source_file" "$target_file"
        record_manifest "$target_file" "$source_hash"
    else
        [ -n "$installed_hash" ] && record_manifest "$target_file" "$installed_hash"
        echo "preserve user-modified or unknown file: $target_file"
        report_preserved_command_drift "$target_file"
    fi
}

safe_copy_dir() {
    local source_dir="$1"
    local target_dir="$2"
    [ -d "$source_dir" ] || return 0
    local source_file rel
    while IFS= read -r source_file; do
        rel="${source_file#$source_dir/}"
        if [ "$target_dir" = ".exocortex" ] && is_data_relpath "$rel"; then
            continue
        fi
        safe_copy_file "$source_file" "$target_dir/$rel"
    done < <(find "$source_dir" -type f | sort)
}

write_if_missing() {
    local target="$1"
    local content="$2"
    ensure_target_parent "$target"
    assert_safe_target_file_path "$target"
    if [ ! -e "$target" ]; then
        printf '%s\n' "$content" > "$target"
    fi
}

ensure_data_stubs() {
    local dir
    for dir in \
        .exocortex/events \
        .exocortex/control \
        .exocortex/local/protocol/capabilities \
        .exocortex/local/protocol/transactions \
        .exocortex/local/protocol/descriptors \
        .exocortex/local/protocol/payloads \
        .exocortex/local/protocol/audit; do
        ensure_target_dir "$dir"
    done

    write_if_missing .exocortex/SESSION_CONTEXT.md $'# Session Context\n\n## RIGHT NOW\n\n_No active session context yet._'
    write_if_missing .exocortex/TODO.md $'# TODO\n\n## Ready\n\n_No tasks captured yet._'
    write_if_missing .exocortex/LESSONS.md $'# Lessons\n\n_No lessons captured yet._'
    write_if_missing .exocortex/PROJECT_MEMORY.md $'# Project Memory\n\n_No project-specific memory captured yet._'
    write_if_missing .exocortex/OPEN_DECISIONS.md $'# Open Decisions\n\n_No open decisions captured yet._'
    write_if_missing .exocortex/control/INTERRUPTS.md $'# Interrupts\n\n_No interrupts captured yet._'
    write_if_missing .exocortex/control/BACKLOG.md $'# Backlog\n\n_No backlog items yet._'
    write_if_missing .exocortex/control/ROADMAP.md $'# Roadmap\n\n_No roadmap defined yet._'
    write_if_missing .exocortex/control/EXECUTOR_REGISTRY.json $'{\n  "schema_version": "public-v2",\n  "kind": "executor_registry",\n  "registry_version": 1,\n  "default_role": "read_only",\n  "executors": []\n}'
    write_if_missing .exocortex/control/EXTERNAL_SYNC_POLICY.json $'{\n  "schema_version": "public-v2",\n  "kind": "external_sync_policy",\n  "default": "deny",\n  "policy_version": 1,\n  "destinations": []\n}'
    # Publish before the first installation marker so failures remain retryable.
    if [ "$fresh_project_init" = true ] && [ ! -e SCORECARD.md ]; then
        run_trusted_python - "$TARGET_ROOT/SCORECARD.md" "$PROJECT_NAME" "$SCORECARD_FAULT" <<'PYSCORE'
import os
from pathlib import Path
import stat
import sys
import tempfile

target = Path(sys.argv[1])
# Keep raw bytes in the project marker. Escape invalid bytes only in Markdown.
project_name = os.fsencode(sys.argv[2]).decode("utf-8", "backslashreplace")
fault = sys.argv[3]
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
payload = scorecard.encode("utf-8")


def inject(stage):
    if fault == stage:
        raise OSError(f"injected test-only scorecard {stage} failure")


def unlink_owned(path, created):
    try:
        if os.path.samestat(os.lstat(path), created):
            os.unlink(path)
    except FileNotFoundError:
        pass


fd, temporary = tempfile.mkstemp(prefix=".SCORECARD.md.tmp.", dir=target.parent)
published = False
created = os.fstat(fd)
try:
    with os.fdopen(fd, "wb") as output:
        if fault == "write":
            output.write(payload[:1])
            inject("write")
        if output.write(payload) != len(payload):
            raise OSError("short scorecard write")
        output.flush()
        if os.name != "nt":
            os.fchmod(fd, 0o644)
        inject("file-fsync")
        os.fsync(fd)
    staged = os.lstat(temporary)
    if (not os.path.samestat(staged, created) or staged.st_nlink != 1
            or not stat.S_ISREG(staged.st_mode)
            or (os.name != "nt" and stat.S_IMODE(staged.st_mode) != 0o644)):
        raise OSError("unsafe scorecard temporary file")
    # Windows rename refuses an existing destination. POSIX rename replaces it.
    if os.name == "nt":
        os.rename(temporary, target)
    else:
        os.link(temporary, target, follow_symlinks=False)
    published = True
    if os.name != "nt":
        os.unlink(temporary)
    inject("directory-fsync")
    if os.name != "nt":
        directory = os.open(target.parent, os.O_RDONLY)
        try:
            os.fsync(directory)
        finally:
            os.close(directory)
    final = os.lstat(target)
    if (not os.path.samestat(final, created) or final.st_nlink != 1
            or final.st_mode != staged.st_mode or target.read_bytes() != payload):
        raise OSError("published scorecard failed verification")
except BaseException:
    if published:
        unlink_owned(target, created)
    unlink_owned(temporary, created)
    raise
PYSCORE
    fi
    write_if_missing .exocortex/.project-name "$PROJECT_NAME"
}

PREFLIGHT_PATHS="$TMP_ROOT/preflight-paths"
COPIED_TARGETS="$TMP_ROOT/copied-targets"
: > "$PREFLIGHT_PATHS"
: > "$COPIED_TARGETS"

preflight_add() {
    # $1 = F (file target) or D (directory target), $2 = relative target path.
    printf '%s\t%s\n' "$1" "$2" >> "$PREFLIGHT_PATHS"
}

preflight_check_paths() {
    # The read-only preflight validates every listed target path in one
    # process, with exactly the rules and messages of assert_safe_target_path,
    # assert_safe_target_file_path, and assert_safe_target_dir_path, in list
    # order. The copy phase still re-checks each path in place right before it
    # writes. Walking several hundred paths in shell was most of an install.
    local message
    message="$(run_trusted_python - "$TARGET_ROOT" "$PREFLIGHT_PATHS" <<'PY'
import os
import sys

root, listing = sys.argv[1], sys.argv[2]


def unsafe(rel):
    return (
        rel == ""
        or rel.startswith("/")
        or rel in (".", "..")
        or rel.startswith("../")
        or "/../" in rel
        or rel.endswith("/..")
    )


with open(listing, encoding="utf-8") as handle:
    for line in handle:
        line = line.rstrip("\n")
        if not line:
            continue
        kind, rel = line.split("\t", 1)
        if unsafe(rel):
            print(f"unsafe install target path: {rel}")
            sys.exit(1)
        parts = (rel[:-1] if rel.endswith("/") else rel).split("/")
        for part in parts:
            if part in ("", ".", ".."):
                print(f"unsafe install target path: {rel}")
                sys.exit(1)
        current = root
        for index, part in enumerate(parts):
            current = current + "/" + part
            if os.path.islink(current):
                print(f"refusing target path with symlink component: {rel}")
                sys.exit(1)
            if index < len(parts) - 1 and os.path.exists(current) and not os.path.isdir(current):
                print(f"target ancestor is not a directory: {rel}")
                sys.exit(1)
        target = root + "/" + rel
        if kind == "F":
            if os.path.exists(target) and not os.path.isfile(target):
                print(f"target file path is not a regular file: {rel}")
                sys.exit(1)
            if os.path.exists(target) and os.lstat(target).st_nlink != 1:
                print(f"target file path has external hard links: {rel}")
                sys.exit(1)
        elif kind == "D":
            if os.path.exists(target) and not os.path.isdir(target):
                print(f"target directory path is not a directory: {rel}")
                sys.exit(1)
PY
)" || fail "$message"
}

preflight_source_dir_targets() {
    local source_dir="$1" target_dir="$2" source_file rel
    [ -d "$source_dir" ] || return 0
    while IFS= read -r source_file; do
        rel="${source_file#$source_dir/}"
        if [ "$target_dir" = ".exocortex" ] && is_data_relpath "$rel"; then
            continue
        fi
        preflight_add F "$target_dir/$rel"
    done < <(find "$source_dir" -type f | sort)
}

preflight_install_targets() {
    local rel dir legacy replacement
    preflight_source_dir_targets "$SOURCE_COPY/.exocortex" .exocortex
    for rel in AI_START_HERE.md AGENTS.md CLAUDE.md .rules; do
        [ -f "$SOURCE_COPY/$rel" ] && preflight_add F "$rel"
    done
    preflight_add F SCORECARD.md
    preflight_add F .cursorrules
    preflight_source_dir_targets "$SOURCE_COPY/.cursor" .cursor
    preflight_source_dir_targets "$SOURCE_COPY/.github/skills" .github/skills
    [ -f "$SOURCE_COPY/.github/copilot-instructions.md" ] && preflight_add F .github/copilot-instructions.md
    preflight_source_dir_targets "$SOURCE_COPY/.claude/skills" .claude/skills
    preflight_source_dir_targets "$SOURCE_COPY/.agents" .agents
    while IFS=$'\t' read -r legacy replacement; do
        preflight_add F "$legacy"
        [ -z "$replacement" ] || preflight_add F "$replacement"
    done < "$RETIREMENTS"
    [ -f "$SOURCE_COPY/VERSION" ] && preflight_add F .exocortex/.version
    for dir in \
        .exocortex/events \
        .exocortex/control \
        .exocortex/local/protocol/capabilities \
        .exocortex/local/protocol/transactions \
        .exocortex/local/protocol/descriptors \
        .exocortex/local/protocol/payloads \
        .exocortex/local/protocol/audit; do
        preflight_add D "$dir"
    done
    for rel in \
        .exocortex/SESSION_CONTEXT.md \
        .exocortex/TODO.md \
        .exocortex/LESSONS.md \
        .exocortex/PROJECT_MEMORY.md \
        .exocortex/OPEN_DECISIONS.md \
        .exocortex/control/INTERRUPTS.md \
        .exocortex/control/BACKLOG.md \
        .exocortex/control/ROADMAP.md \
        .exocortex/control/EXECUTOR_REGISTRY.json \
        .exocortex/control/EXTERNAL_SYNC_POLICY.json \
        .exocortex/.project-name \
        .gitignore \
        .exocortex/.install-manifest \
        .exocortex/.install-manifest.tmp; do
        preflight_add F "$rel"
    done
    preflight_check_paths
}

fresh_project_init=false
if [ ! -e .exocortex/.install-manifest ] && [ ! -e .exocortex/.version ] && [ ! -e .exocortex/.project-name ]; then
    fresh_project_init=true
fi
preflight_install_targets
echo "Installing Exocortex from pinned local source into: $TARGET_ROOT"
safe_copy_dir "$SOURCE_COPY/.exocortex" .exocortex
ensure_data_stubs

for rel in AI_START_HERE.md AGENTS.md CLAUDE.md .rules; do
    safe_copy_file "$SOURCE_COPY/$rel" "$rel"
done
safe_copy_dir "$SOURCE_COPY/.agents" .agents
retire_legacy_adapters pre
safe_copy_dir "$SOURCE_COPY/.cursor" .cursor
safe_copy_dir "$SOURCE_COPY/.github/skills" .github/skills
safe_copy_file "$SOURCE_COPY/.github/copilot-instructions.md" .github/copilot-instructions.md
safe_copy_dir "$SOURCE_COPY/.claude/skills" .claude/skills
retire_legacy_adapters post
# Root Cursor rules are project-owned. They are never copied, normalized,
# retired, or manifest-tracked by an ordinary update, but known obsolete
# command mechanics are surfaced for a reviewed reconciliation.
[ ! -e .cursorrules ] || report_preserved_command_drift .cursorrules

if [ -f "$SOURCE_COPY/VERSION" ]; then
    # Installs from before .version was manifest-tracked (3.1.x) would have it
    # preserved as an unknown owner file, leaving a stale label after an
    # otherwise complete upgrade. An untracked bare semantic version is
    # installer-written metadata, never owner content, so refresh it.
    if [ -f .exocortex/.version ] && [ ! -L .exocortex/.version ] \
        && [ -z "$(manifest_get .exocortex/.version)" ] \
        && [ "$(wc -l < .exocortex/.version)" -le 1 ] \
        && LC_ALL=C grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+[[:space:]]*' .exocortex/.version \
        && ! cmp -s "$SOURCE_COPY/VERSION" .exocortex/.version; then
        assert_safe_target_file_path .exocortex/.version
        assert_no_external_links .exocortex/.version
        copy_with_bound_mode "$SOURCE_COPY/VERSION" .exocortex/.version
        record_manifest .exocortex/.version "$(file_hash "$SOURCE_COPY/VERSION")"
    else
        safe_copy_file "$SOURCE_COPY/VERSION" .exocortex/.version
    fi
fi

# safe_copy_file preserves each reviewed source file's executable bits. Do not
# blanket-chmod helpers: that creates unreported mode-only target mutations and
# turns intentionally non-executable compatibility helpers into executables.

# Files the template used to ship but no longer does are retired when their
# bytes are still exactly what the template shipped. Edited copies are kept,
# reported, and left out of the manifest as owner content. Without this step a
# file removed from the template lingers in every project indefinitely.
unshipped_template_candidates() {
    {
        [ -f "$MANIFEST" ] && awk 'NF >= 2 && $1 !~ /^#/ { print $1 }' "$MANIFEST"
        [ -f "$TEMPLATE_HISTORY" ] && awk 'NF >= 2 { print $1 }' "$TEMPLATE_HISTORY"
    } | LC_ALL=C sort -u | while IFS= read -r rel; do
        case "$rel" in
            .exocortex/.version) continue ;;
            .exocortex/*) ! is_data_relpath "${rel#.exocortex/}" || continue ;;
            .agents/*|.cursor/*|.claude/skills/*|.github/skills/*) ;;
            .github/copilot-instructions.md|AI_START_HERE.md|AGENTS.md|CLAUDE.md|.rules) ;;
            *) continue ;;
        esac
        case "$rel" in /*|*..*) continue ;; esac
        [ ! -e "$SOURCE_COPY/$rel" ] || continue
        awk -v k="$rel" '$1 == k { found = 1; exit } END { exit !found }' "$MANIFEST_NEW" && continue
        awk -F '\t' -v k="$rel" '$1 == k { found = 1; exit } END { exit !found }' "$RETIREMENTS" && continue
        printf '%s\n' "$rel"
    done
}

retire_unshipped_template_files() {
    local rel current_hash dir
    while IFS= read -r rel; do
        [ -f "$rel" ] && [ ! -L "$rel" ] || continue
        assert_safe_target_file_path "$rel"
        current_hash="$(file_hash "$rel")"
        if is_shipped_bytes "$rel" "$current_hash"; then
            rm -- "$rel"
            dir="$(dirname "$rel")"
            while [ "$dir" != "." ] && rmdir "$dir" 2>/dev/null; do
                dir="$(dirname "$dir")"
            done
            SAFE_ANCESTORS="$NL"
            LAST_SAFE_REL=""
            echo "retired template file no longer shipped: $rel"
        else
            echo "preserve modified file the template no longer ships: $rel"
        fi
    done < <(unshipped_template_candidates)
}

retire_unshipped_template_files

GITIGNORE=.gitignore
ensure_target_parent "$GITIGNORE"
assert_safe_target_file_path "$GITIGNORE"
gitignore_existed=false
[ -e "$GITIGNORE" ] && gitignore_existed=true
if ! grep -Fq '# BEGIN EXOCORTEX' "$GITIGNORE" 2>/dev/null; then
    {
        [ ! -s "$GITIGNORE" ] || echo
        echo '# BEGIN EXOCORTEX'
        echo '.exocortex/.env'
        echo '.exocortex/local/'
        echo '# END EXOCORTEX'
    } >> "$GITIGNORE"
fi
# This separate versioned block upgrades existing installations whose original
# managed block predates the machine-local data boundary. The entries are
# intentionally duplicated by the nested .exocortex/.gitignore as defense in
# depth if either ignore file is later customized.
if ! grep -Fq '# BEGIN EXOCORTEX PROJECT DATA' "$GITIGNORE" 2>/dev/null; then
    {
        echo
        echo '# BEGIN EXOCORTEX PROJECT DATA'
        echo '.exocortex/.env'
        echo '.exocortex/.env.*'
        echo '.exocortex/.envrc'
        echo '.exocortex/local/'
        echo '.exocortex/work-items/'
        echo '.exocortex/archive/'
        echo '.exocortex/hub/'
        echo '.exocortex/.hub_enabled'
        echo '.exocortex/.hub_disabled'
        echo '.exocortex/SESSION_CONTEXT.local.md'
        echo '.exocortex/SESSION_CONTEXT.md.backup'
        echo '.exocortex/SESSION_CONTEXT_BACKUP_*.md'
        echo '.exocortex/control/EXECUTOR_REGISTRY.json'
        echo '.exocortex/control/EXTERNAL_SYNC_POLICY.json'
        echo '# END EXOCORTEX PROJECT DATA'
    } >> "$GITIGNORE"
fi
# Remove only installer-owned memory exclusions from older managed blocks.
# Never rewrite owner rules outside those blocks; the legacy installer used
# a short unmarked block headed exactly "# Exocortex".
run_trusted_python - "$TARGET_ROOT/$GITIGNORE" <<'PYIGNORE'
from pathlib import Path
import sys
path = Path(sys.argv[1])
shared = ['.install-manifest', '.project-name', 'LESSONS.md', 'OPEN_DECISIONS.md', 'PROJECT_MEMORY.md', 'SESSION_CONTEXT.md', 'TODO.md', 'control/ACTIVE_WORK.md', 'control/ARCH_OVERVIEW.md', 'control/BACKLOG.md', 'control/BRANCH_POLICY.md', 'control/INTERRUPTS.md', 'control/REPO_ORGANIZATION_REPORT.md', 'control/REPO_STATE.md', 'control/ROADMAP.md', 'events/', 'events/*', 'events/*.md', 'planning/', 'subconscious_patterns.md']
rules = {".exocortex/" + item for item in shared}
rules.add("!.exocortex/events/.gitkeep")
lines = path.read_bytes().decode("utf-8").splitlines(keepends=True)
result = []
managed = False
legacy = False
for line in lines:
    value = line.strip()
    if value in ("# BEGIN EXOCORTEX", "# BEGIN EXOCORTEX PROJECT DATA"):
        managed = True
    elif value == "# Exocortex":
        legacy = True
    elif legacy and (not value or value.startswith("#")):
        legacy = False
    if not ((managed or legacy) and value in rules):
        result.append(line)
    if value in ("# END EXOCORTEX", "# END EXOCORTEX PROJECT DATA"):
        managed = False
path.write_bytes("".join(result).encode("utf-8"))
PYIGNORE
if [ "$gitignore_existed" = false ]; then
    chmod 0644 "$GITIGNORE"
fi

verify_copied_targets

ensure_target_dir .exocortex
ensure_target_parent "$MANIFEST"
ensure_target_parent "$MANIFEST.tmp"
{
    echo '# Exocortex install manifest - template code plane only'
    # Last recorded digest per path wins; then one sorted entry per path.
    awk 'NF >= 2 { last[$1] = $0 } END { for (k in last) print last[k] }' "$MANIFEST_NEW" | sort -u
} > "$MANIFEST.tmp"
mv "$MANIFEST.tmp" "$MANIFEST"

echo "Exocortex install complete."
echo "Global editor, launchd, provider, credential, deployment, and external-sync actions: not attempted."
