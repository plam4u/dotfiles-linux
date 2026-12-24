import os
from pathlib import Path
import subprocess
import tempfile
import unittest


PACKAGE = Path(__file__).resolve().parents[2] / 'packages/tailscale'


class TailscaleTests(unittest.TestCase):
    def install(self, operator):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            for name, body in {
                'sudo': 'exec "$@"',
                'systemctl': 'echo "$*"',
                'tailscale': """
case "$1" in
    debug) printf '{"OperatorUser":"%s"}' "$OPERATOR" ;;
    set) echo "$*" ;;
    status) echo '{"BackendState":"Running"}' ;;
esac
""",
            }.items():
                command = directory / name
                command.write_text('#!/bin/sh\n' + body + '\n')
                command.chmod(0o755)
            return subprocess.run(
                ['bash', PACKAGE / 'install.sh'], text=True, capture_output=True,
                env=dict(os.environ, PATH=tmp + ':' + os.environ['PATH'], OPERATOR=operator),
            )

    def test_enable_receiver_after_granting_access(self):
        result = self.install('')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('enable --now tailscaled.service', result.stdout)
        self.assertIn('set --operator=', result.stdout)
        self.assertIn('--user enable ' + str(PACKAGE / 'taildrop.service'), result.stdout)
        self.assertIn('--user restart taildrop.service', result.stdout)

    def test_preserve_other_operator(self):
        result = self.install('another-operator')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('another-operator', result.stderr)
        self.assertNotIn('set --operator=', result.stdout)
        self.assertNotIn('--user restart', result.stdout)
