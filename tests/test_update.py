"""Exercise the shipped updater against local Git history without installing packages."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class UpdateTest(unittest.TestCase):
    def test_notification_install_and_guards(self):
        updater = Path(__file__).resolve().parents[1] / "configs/.local/bin/yolo-update"
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            repo, bins = root / "checkout", root / "bin"
            repo.mkdir()
            bins.mkdir()
            env = dict(os.environ, PATH=f"{bins}:{os.environ['PATH']}",
                       XDG_STATE_HOME=str(root), REAL_GIT=shutil.which("git"),
                       FIXTURE=str(root), GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1")

            def run(*args, ok=True):
                result = subprocess.run(args, cwd=repo, env=env, text=True, capture_output=True)
                self.assertEqual(result.returncode == 0, ok, result.stderr)
                return result.stdout.strip()

            def script(path, body):
                path.write_text("#!/bin/sh\n" + body + "\n")
                path.chmod(0o755)

            git = env["REAL_GIT"]
            run(git, "init", "-b", "main")
            run(git, "config", "user.name", "Test")
            run(git, "config", "user.email", "test@example.invalid")
            run(git, "remote", "add", "origin", "https://github.com/Bumblebee-3/YOLO.git")
            script(repo / "install.sh", 'printf "%s\\n" "$@" > "$FIXTURE/tiers"; exit "${INSTALL_RESULT:-0}"')
            run(git, "add", ".")
            run(git, "commit", "-m", "installed")
            old = run(git, "rev-parse", "HEAD")
            run(git, "clone", "--bare", str(repo), str(root / "remote"))
            run(git, "commit", "--allow-empty", "-m", "update")
            new = run(git, "rev-parse", "HEAD")
            run(git, "push", str(root / "remote"), "main")
            run(git, "switch", "-C", "main", old)
            script(bins / "git", 'case "$1" in fetch|ls-remote) cmd=$1; shift; '
                   'if [ "$1" = --exit-code ]; then shift; fi; shift; '
                   'exec "$REAL_GIT" "$cmd" "$FIXTURE/remote" "$@";; esac\nexec "$REAL_GIT" "$@"')
            script(bins / "notify-send", 'echo "$*" >> "$FIXTURE/notifications"; echo "${ACTION:-}"')
            script(bins / "systemd-run", 'printf "%s\\n" "$@" > "$FIXTURE/launch"')
            state = root / "yolo/update"
            state.parent.mkdir()
            def register(rev):
                state.write_text(f"{repo}\n{rev}\ncore\ntouch\nlower-ram-usage\n")
            register(new)
            run(updater, "check")
            self.assertFalse((root / "notifications").exists())
            register(old)
            run(updater, "check")
            self.assertFalse((root / "launch").exists())
            env["ACTION"] = "install"
            run(updater, "check")
            self.assertEqual((root / "launch").read_text().splitlines()[-2:], ["install", new])
            (repo / "custom").touch()
            run(updater, "install", new, ok=False)
            (repo / "custom").unlink()
            run(updater, "install", "0"*40, ok=False)
            env["INSTALL_RESULT"] = "1"
            run(updater, "install", new, ok=False)
            self.assertNotIn("desktop updated", (root / "notifications").read_text())
            env["INSTALL_RESULT"] = "0"
            run(updater, "install", new)
            self.assertEqual(run(git, "rev-parse", "HEAD"), new)
            self.assertEqual((root / "tiers").read_text().splitlines(), ["core","touch","lower-ram-usage"])
            self.assertIn("desktop updated", (root / "notifications").read_text())
