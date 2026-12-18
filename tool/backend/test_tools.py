"""Regression tests for the local backend tools, without network or Git writes."""
import os
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from unittest.mock import patch

import generate
import services

sys.path.insert(0, str(services.ROOT / "tool/agent"))
import new_rpc


class BackendTools(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)

    def test_refuses_unrelated_listener(self):
        with patch.object(services, "demo_running", return_value=False), \
             patch.object(services, "owned", return_value=None), \
             patch.object(services, "listening", return_value=True), \
             patch("subprocess.Popen") as launch:
            with self.assertRaisesRegex(SystemExit, "already in use"):
                services.start()
            launch.assert_not_called()

    def test_reused_pid_does_not_authorize_stop(self):
        (self.root / "api.pid").write_text("12345 unrelated-marker\n")
        with patch.object(services, "STATE", self.root), \
             patch.object(os, "getpgid", return_value=12345), \
             patch("subprocess.check_output", return_value="python services.py _serve api new-marker"), \
             patch.object(os, "killpg") as kill:
            services.stop("api")
            kill.assert_not_called()

    def test_scaffold_failure_restores_sources(self):
        api = self.root / "api"
        for path in ["proto", "src", "test", "client/dart/lib/repasar_api_client.dart"]:
            source = generate.API / path
            if source.is_dir():
                shutil.copytree(source, api / path)
            else:
                (api / path).parent.mkdir(parents=True)
                shutil.copyfile(source, api / path)

        def snapshot():
            return {p: p.read_bytes() for p in api.rglob("*") if p.is_file()}

        before = snapshot()
        with patch.object(new_rpc, "API", api), patch.object(new_rpc, "buf"), \
             patch.object(new_rpc, "generate", side_effect=RuntimeError("plugin failed")):
            with self.assertRaises(SystemExit):
                new_rpc.scaffold("accounts", "DeleteAccount")
            with self.assertRaisesRegex(RuntimeError, "plugin failed"):
                new_rpc.scaffold("accounts", "ToolTestMethod")
        self.assertEqual(snapshot(), before)

    def test_check_reports_drift_without_mutation(self):
        api = self.root / "api"
        old = api / "gen/example_pb.ts"
        old.parent.mkdir(parents=True)
        old.write_text("stale")

        def generate_files(*args):
            stage = args[-1]
            for output in generate.OUTPUTS:
                (stage / output).mkdir(parents=True, exist_ok=True)
            (stage / "gen/example_pb.ts").write_text("current")

        with patch.object(generate, "ROOT", self.root), patch.object(generate, "API", api), \
             patch.object(generate, "buf", side_effect=generate_files), patch("subprocess.run"):
            with self.assertRaisesRegex(SystemExit, "Stale API bindings"):
                generate.generate(check=True)
            self.assertEqual(old.read_text(), "stale")
            generate.generate()
            self.assertEqual(old.read_text(), "current")


if __name__ == "__main__":
    unittest.main()
