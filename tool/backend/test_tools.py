"""Regression tests for the local backend tools, without network or Git writes."""
import os
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
import unittest.mock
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

    def stripe_env(self, content):
        path = self.root / ".env.local"
        path.write_text(content)
        return patch.object(services, "STRIPE_ENV", path), \
            patch.object(services, "ROOT", self.root)

    def test_stripe_needs_a_sandbox_key(self):
        for content in ("", "STRIPE_SECRET_KEY=sk_live_x\n", "# STRIPE_SECRET_KEY=sk_test_x\n"):
            env, root = self.stripe_env(content)
            with env, root, patch("subprocess.check_output") as cli:
                with self.assertRaisesRegex(SystemExit, "sandbox key"):
                    services.stripe_settings()
                cli.assert_not_called()

    def test_stripe_key_and_cli_must_share_a_sandbox(self):
        env, root = self.stripe_env('STRIPE_SECRET_KEY="sk_test_x"\n')
        response = unittest.mock.MagicMock()
        response.__enter__.return_value.read.return_value = b'{"id": "acct_key"}'
        cli = ['{"id": "acct_cli"}', "whsec_cli"]
        with env, root, patch("subprocess.check_output", side_effect=cli), \
             patch.object(services, "urlopen", return_value=response):
            with self.assertRaisesRegex(SystemExit, "different sandboxes"):
                services.stripe_settings()

    def test_stripe_settings_use_local_prices(self):
        env, root = self.stripe_env("STRIPE_SECRET_KEY=sk_test_x\n")
        response = unittest.mock.MagicMock()
        response.__enter__.return_value.read.return_value = b'{"id": "acct_same"}'
        cli = ['{"id": "acct_same"}', "whsec_cli\n"]
        with env, root, patch("subprocess.check_output", side_effect=cli), \
             patch.object(services, "urlopen", return_value=response):
            settings = services.stripe_settings()
        self.assertEqual(settings["STRIPE_SECRET_KEY"], "sk_test_x")
        self.assertEqual(settings["STRIPE_WEBHOOK_SECRET"], "whsec_cli")
        offers = services.json.loads(settings["PREMIUM_OFFERS"])
        self.assertEqual(offers["mercancias"]["eurCents"], 3000)
        self.assertTrue(offers["scs_celador"]["successUrl"].startswith("http://localhost:5111/"))

    def test_stripe_refuses_an_api_running_without_it(self):
        with patch.object(services, "stripe_settings", return_value={}), \
             patch.object(services, "owned", side_effect=lambda name: 1 if name == "api" else None), \
             patch("subprocess.Popen") as launch:
            with self.assertRaisesRegex(SystemExit, "without Stripe"):
                services.start(with_stripe=True)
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
