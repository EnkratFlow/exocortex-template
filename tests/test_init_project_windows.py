"""Initializer smoke checks, run on Windows in CI and locally on Unix."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


SOURCE = Path(__file__).resolve().parents[1] / "init-project.sh"


class InitProjectWindowsTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory(prefix="exo-init-windows-")
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        (self.root / ".exocortex").mkdir()
        shutil.copyfile(SOURCE, self.root / "init-project.sh")

    def initialize(self, fault=None):
        environment = dict(os.environ)
        if fault is not None:
            environment.update(
                EXOCORTEX_TEST_MODE="1", EXOCORTEX_TEST_INIT_FAULT=fault
            )
        return subprocess.run(
            [os.environ.get("EXOCORTEX_TEST_BASH", "bash"), "init-project.sh", "fixture-project"],
            cwd=self.root,
            env=environment,
            capture_output=True,
            text=True,
            check=False,
        )

    def test_creates_once_and_preserves_handwritten_file(self):
        handwritten = self.root / ".exocortex" / "manual.md"
        handwritten.write_bytes(b"Handwritten project notes.\n")
        original = handwritten.stat()

        first = self.initialize()
        self.assertEqual(first.returncode, 0, first.stdout + first.stderr)
        project_name = self.root / ".exocortex" / ".project-name"
        self.assertEqual(project_name.read_bytes(), b"fixture-project\n")
        created = project_name.stat()
        card = self.root / "SCORECARD.md"
        content = card.read_bytes()
        self.assertTrue(content.startswith(b"# fixture-project - Project Scorecard\n"))
        self.assertIn(b"**Execution Mode:** Solo", content)
        self.assertNotIn(b"\r", content)
        modified = card.stat().st_mtime_ns

        second = self.initialize()
        self.assertEqual(second.returncode, 0, second.stdout + second.stderr)
        self.assertEqual(project_name.read_bytes(), b"fixture-project\n")
        self.assertEqual(project_name.stat().st_mtime_ns, created.st_mtime_ns)
        self.assertEqual(card.read_bytes(), content)
        self.assertEqual(card.stat().st_mtime_ns, modified)
        self.assertEqual(handwritten.read_bytes(), b"Handwritten project notes.\n")
        self.assertEqual(handwritten.stat().st_mtime_ns, original.st_mtime_ns)

    def test_preserves_custom_scorecard(self):
        card = self.root / "SCORECARD.md"
        card.write_bytes(b"Custom notes.\r\n")
        modified = card.stat().st_mtime_ns
        result = self.initialize()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual(card.read_bytes(), b"Custom notes.\r\n")
        self.assertEqual(card.stat().st_mtime_ns, modified)

    def test_faults_leave_no_partial_project_name(self):
        for fault in ("write", "file-fsync", "directory-fsync"):
            with self.subTest(fault=fault):
                result = self.initialize(fault)
                self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertIn(
                    "injected test-only project-name " + fault + " failure",
                    result.stdout + result.stderr,
                )
                self.assertFalse(os.path.lexists(self.root / "SCORECARD.md"))
                self.assertEqual(list((self.root / ".exocortex").iterdir()), [])


if __name__ == "__main__":
    unittest.main()
