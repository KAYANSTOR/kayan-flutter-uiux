import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class AgentBridgeTests(unittest.TestCase):
    def run_bridge(self, project, agent):
        return subprocess.run(
            [sys.executable, str(ROOT / "scripts/install-agent-bridge.py"),
             "--project", str(project), "--toolkit", str(ROOT), "--agent", agent],
            capture_output=True, text=True, check=False,
        )

    def test_selects_relevant_skills(self):
        spec = importlib.util.spec_from_file_location(
            "selector", ROOT / "scripts/select_skills.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        catalog = json.loads((ROOT / "catalogs/toolkit-skills.json").read_text())
        self.assertEqual(len(catalog), 80)
        for query, skill in [("streaming markdown", "streaming-markdown"),
                             ("liquid glass", "liquid-glass"),
                             ("Arabic rtl", "arabic-rtl"),
                             ("Rive integration", "rive-integration")]:
            selected = module.select(query, limit=5)
            self.assertTrue(any("/" + skill + "/" in path for path in selected),
                            (query, selected))
            self.assertTrue(all((ROOT / path).is_file() for path in selected))

    def test_install_idempotency_and_no_overwrite(self):
        roots = {"codex": ".agents/skills", "claude": ".claude/skills",
                 "cursor": ".cursor/skills"}
        with tempfile.TemporaryDirectory() as tmp:
            project = Path(tmp)
            for agent, root in roots.items():
                result = self.run_bridge(project, agent)
                self.assertEqual(result.returncode, 0, result.stderr)
                target = project / root / "kayan-flutter-toolkit/SKILL.md"
                content = target.read_text(encoding="utf-8")
                self.assertIn(str(ROOT), content)
                self.assertIn("catalogs/toolkit-skills.json", content)
                self.assertEqual(self.run_bridge(project, agent).returncode, 0)
                self.assertEqual(target.read_text(encoding="utf-8"), content)
                target.write_text("existing local content", encoding="utf-8")
                self.assertNotEqual(self.run_bridge(project, agent).returncode, 0)
                self.assertEqual(target.read_text(encoding="utf-8"), "existing local content")


if __name__ == "__main__":
    unittest.main()
