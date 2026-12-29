"""Exercise project-owned scorecards with a disposable public template."""

from concurrent.futures import ThreadPoolExecutor
import hashlib
import os
from pathlib import Path
import shutil
import stat
import subprocess
import tempfile
import unittest

if __package__:
    from .test_installer_security import regenerate_integrity
else:
    from test_installer_security import regenerate_integrity


ROOT = Path(__file__).resolve().parents[1]
NAME = r"Example 50% %s \n café"
FAULT = "EXOCORTEX_TEST_INIT_SCORECARD_FAULT"


def snapshot(root):
    result = {}
    for path in root.rglob("*"):
        mode = path.lstat().st_mode
        content = path.read_bytes() if stat.S_ISREG(mode) else None
        result[path.relative_to(root)] = (mode, content)
    return result


@unittest.skipIf(os.name == "nt", "Requires POSIX modes and links")
class ScorecardTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory(prefix="scorecard-")
        cls.addClassCleanup(temp.cleanup)
        cls.base = Path(temp.name).resolve()
        cls.source = cls.base / "source"
        # Include the real release checker, registry and generated adapters.
        paths = [
            "install.sh", "init-project.sh", "VERSION", "FILEMODES", "AI_START_HERE.md",
            "scripts/check-public-release.py", ".exocortex/provider-adapters.json",
            ".exocortex/schemas/provider-adapter-matrix.schema.json",
            ".exocortex/scripts/generate_command_adapters.py",
        ]
        for pattern in (".exocortex/commands/*.json", ".agents/skills/*/SKILL.md",
                        ".claude/skills/*/SKILL.md", ".cursor/skills/*/SKILL.md"):
            paths.extend(item.relative_to(ROOT) for item in ROOT.glob(pattern))
        for path in paths:
            dest = cls.source / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(ROOT / path, dest)
        regenerate_integrity(cls.source)
        cls.digest = hashlib.sha256((cls.source / "SHA256SUMS").read_bytes()).hexdigest()

    def invoke(self, target, script, *, success=True, name=NAME, **extra):
        env = dict(PATH=os.environ["PATH"], HOME=str(self.base), TMPDIR=str(self.base),
                   EXOCORTEX_LOCAL_SOURCE=str(self.source),
                   EXOCORTEX_CANDIDATE_DIGEST=self.digest, **extra)
        result = subprocess.run(
            ["bash", "-c", 'umask 077; exec bash "$@"', "test", str(self.source / script), name],
            cwd=target, env=env, capture_output=True, text=True, errors="surrogateescape",
        )
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
        return result.stdout + result.stderr

    def test_installations(self):
        # Independent targets share only the read-only staged source.
        cases = (self.fresh_install_and_idempotent_init, self.custom_scorecard,
                 self.install_faults_and_retry, self.non_utf8_name,
                 self.unsafe_links_fail_before_writes, self.upgrade_waits_for_explicit_init)
        with ThreadPoolExecutor(max_workers=len(cases)) as pool:
            jobs = []
            for case in cases:
                target = self.base / case.__name__
                target.mkdir()
                jobs.append(pool.submit(case, target))
            for job in jobs:
                job.result()

    def fresh_install_and_idempotent_init(self, target):
        card = target / "SCORECARD.md"
        data = target / ".exocortex"
        self.invoke(target, "install.sh")
        content = card.read_bytes()
        self.assertEqual(stat.S_IMODE(card.stat().st_mode), 0o644)
        self.assertTrue(content.startswith(f"# {NAME} - Project Scorecard\n\n".encode()))
        self.assertIn(b"**Execution Mode:** Solo", content)
        self.assertIn(b"Swarm", content)
        self.assertNotIn(b"\r", content)
        self.assertEqual(content.rstrip(b"\n") + b"\n", content)
        self.assertNotIn(b"SCORECARD.md", (data / ".install-manifest").read_bytes())
        before = snapshot(target)
        self.invoke(target, "init-project.sh")
        self.assertEqual(snapshot(target), before)
        card.unlink()
        self.invoke(target, "init-project.sh")
        self.assertEqual(snapshot(target), before)

    def install_faults_and_retry(self, target):
        data = target / ".exocortex"
        card = target / "SCORECARD.md"
        error = self.invoke(target, "install.sh", success=False, **{FAULT: "write"})
        self.assertIn("requires explicit test mode", error)
        self.assertEqual(list(target.iterdir()), [])
        for fault in ("write", "file-fsync", "directory-fsync"):
            error = self.invoke(target, "install.sh", success=False,
                                EXOCORTEX_TEST_MODE="1", **{FAULT: fault})
            self.assertIn(f"injected test-only scorecard {fault} failure", error)
            self.assertFalse(os.path.lexists(card))
            self.assertEqual(list(target.glob(".SCORECARD.md.tmp.*")), [])
            for marker in (".project-name", ".install-manifest", ".version"):
                self.assertFalse(os.path.lexists(data / marker))
        self.invoke(target, "install.sh")
        self.assertEqual((data / ".project-name").read_bytes(), (NAME + "\n").encode())
        self.assertEqual(stat.S_IMODE(card.stat().st_mode), 0o644)
        self.assertEqual(card.stat().st_nlink, 1)
        content = card.read_bytes()
        card.unlink()
        self.invoke(target, "init-project.sh")
        self.assertEqual(card.read_bytes(), content)

    def non_utf8_name(self, target):
        name = b"Example-\xff"
        card = target / "SCORECARD.md"
        for script in ("install.sh", "init-project.sh"):
            self.invoke(target, script, name=name)
            self.assertEqual((target / ".exocortex/.project-name").read_bytes(), name + b"\n")
            content = card.read_bytes()
            self.assertTrue(content.decode("utf-8").startswith("# Example-\\xff - Project Scorecard\n"))
            if script == "install.sh":
                expected = content
                card.unlink()
            else:
                self.assertEqual(content, expected)

    def custom_scorecard(self, target):
        card = target / "SCORECARD.md"
        card.write_bytes(b"Personal notes\r\n")
        card.chmod(0o600)
        original = card.stat()
        for script in ("install.sh", "init-project.sh"):
            self.invoke(target, script)
            self.assertEqual(card.read_bytes(), b"Personal notes\r\n")
            self.assertEqual(card.stat().st_mtime_ns, original.st_mtime_ns)
            self.assertEqual(card.stat().st_mode, original.st_mode)

    def unsafe_links_fail_before_writes(self, target):
        card = target / "SCORECARD.md"
        data = target / ".exocortex"
        data.mkdir()
        outside = self.base / "outside"
        outside.write_bytes(b"untouched")
        for existing in (False, True):
            if existing:
                (data / ".project-name").write_bytes(b"Existing\n")
                shutil.copyfile(self.source / "VERSION", data / ".version")
            for link in (os.symlink, os.link):
                link(outside, card)
                before = snapshot(target)
                for script in ("init-project.sh", "install.sh"):
                    error = self.invoke(target, script, success=False)
                    self.assertIn("SCORECARD.md", error)
                    self.assertEqual(snapshot(target), before)
                    self.assertEqual(outside.read_bytes(), b"untouched")
                card.unlink()

    def test_scorecard_faults(self):
        target = self.base / "faults"
        target.mkdir()
        data = target / ".exocortex"
        data.mkdir()
        for fault in ("write", "file-fsync", "directory-fsync"):
            with self.subTest(fault=fault):
                error = self.invoke(target, "init-project.sh", success=False, **{FAULT: fault})
                self.assertIn("requires explicit test mode", error)
                self.assertEqual(list(data.iterdir()), [])
                error = self.invoke(target, "init-project.sh", success=False,
                                    EXOCORTEX_TEST_MODE="1", **{FAULT: fault})
                self.assertIn(f"injected test-only scorecard {fault} failure", error)
                self.assertEqual(list(target.iterdir()), [data])
                name = data / ".project-name"
                self.assertEqual(name.read_bytes(), (NAME + "\n").encode())
                name.unlink()

    def upgrade_waits_for_explicit_init(self, target):
        card = target / "SCORECARD.md"
        data = target / ".exocortex"
        data.mkdir()
        (data / ".project-name").write_bytes(b"Existing\n")
        shutil.copyfile(self.source / "VERSION", data / ".version")
        self.invoke(target, "install.sh")
        self.assertFalse(os.path.lexists(card))
        self.invoke(target, "init-project.sh")
        self.assertTrue(card.read_bytes().startswith(f"# {NAME} - Project Scorecard\n".encode()))
        self.assertEqual((data / ".project-name").read_bytes(), b"Existing\n")


if __name__ == "__main__":
    unittest.main()
