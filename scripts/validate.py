"""Maintainer-only validation; never loaded or executed by an OpenBot agent."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent.parent
SKILL = ROOT / "skills/horizon-sdlc"
FILES = ("SKILL.md", "references/playbook.md", "references/security.md", "references/reference.md", "references/autonomy.md", "references/technology.md")
VERSION = (ROOT / "VERSION").read_text().strip()


class KitTests(unittest.TestCase):
    def test_version_and_size(self):
        self.assertRegex(VERSION, r"^\d+\.\d+\.\d+(?:-[a-z0-9.]+)?$")
        core = (SKILL / "SKILL.md").read_text()
        self.assertRegex(core, r"(?s)^---\nname: horizon-sdlc\ndescription: [^\n]+\n---")
        for gate in ("G0-G2", "G3", "G4-G7", "G8-G9", "G10"):
            self.assertIn(gate, core)
        for file in ("README.md", "docs/openbot-setup.md", "skills/horizon-sdlc/SKILL.md",
                     "skills/horizon-sdlc/references/playbook.md", "skills/horizon-sdlc/references/security.md",
                     "skills/horizon-sdlc/references/autonomy.md", "skills/horizon-sdlc/references/technology.md"):
            self.assertIn(VERSION, (ROOT / file).read_text())
        self.assertLessEqual(len((SKILL / "SKILL.md").read_bytes()), 3939)

    def test_portable_references_and_links(self):
        for name in FILES:
            self.assertTrue((SKILL / name).is_file(), name)
        core = (SKILL / "SKILL.md").read_text()
        for link in re.findall(r"`(references/[^\s`]+)`", core):
            self.assertTrue((SKILL / link).is_file(), link)
        for location in (ROOT / "README.md", ROOT / "SECURITY.md", *sorted((ROOT / "docs").glob("*.md")),
                         *sorted((SKILL / "references").glob("*.md"))):
            for link in re.findall(r"\]\(([^) #]+)(?:#[^)]*)?\)", location.read_text()):
                if not re.match(r"^[a-z]+:", link, re.I):
                    self.assertTrue((location.parent / link).exists(), f"{location}: {link}")

    def test_roles(self):
        expected = {"engineering-lead": ("Engineering Lead", ["Plan (G0-G2)", "Close (G10)"]),
                    "full-stack-engineer": ("Full Stack Engineer", ["Build (G3)"]),
                    "quality-engineer": ("Quality Engineer", ["Verify (G4-G7)"]),
                    "platform-engineer": ("Platform Engineer", ["Release (G8-G9)"])}
        self.assertEqual({p.stem for p in (ROOT / "agents").glob("*.json")}, set(expected))
        for slug, (name, stages) in expected.items():
            profile = json.loads((ROOT / "agents" / (slug+".json")).read_text())
            self.assertEqual(profile["slug"], slug)
            self.assertEqual(profile["name"], name)
            self.assertEqual(profile["stages"], stages)
            self.assertEqual(profile["skills"], ["horizon-sdlc"])

    def test_reference_package_manifest(self):
        actual = {str(p.relative_to(SKILL)).replace(os.sep, "/")
                  for p in SKILL.rglob("*.md")}
        self.assertEqual(actual, set(FILES))
        for file in FILES:
            for manifest in ("scripts/sync.sh", "scripts/sync.ps1", ".github/workflows/kit-ci.yml"):
                self.assertIn(file, (ROOT / manifest).read_text(), manifest + ": " + file)

    def test_policies_present(self):
        autonomy = (SKILL / "references/autonomy.md").read_text()
        tech = (SKILL / "references/technology.md").read_text()
        for phrase in ("Development", "Controlled delivery", "High-stakes production",
                       "keep manual merges", "No autonomous production merges", "Never authorize irreversible destruction"):
            self.assertIn(phrase, autonomy)
        for phrase in ("existing projects", "greenfield", "PostgreSQL", "Next.js", "Do not start paid services"):
            self.assertIn(phrase, tech)

    def test_no_runtime(self):
        for name in ("runtime", "package.json", "node_modules", "Dockerfile"):
            self.assertFalse((ROOT / name).exists(), name)

    def test_workflow_static_rules(self):
        for name in (".github/workflows/kit-ci.yml", "templates/.github/workflows/ci.yml"):
            workflow = (ROOT / name).read_text()
            self.assertRegex(workflow, r"permissions:\s*\n\s+contents: read")
            self.assertNotIn("pull_request_target", workflow)
            self.assertNotIn("--if-present", workflow)
            for ref in re.findall(r"uses: (\S+)", workflow):
                self.assertRegex(ref, r"@[a-f0-9]{40}$")

    @unittest.skipIf(os.name == "nt", "Windows sync is exercised separately in CI")
    def test_bash_sync_package_backup_idempotency_and_preflight(self):
        with tempfile.TemporaryDirectory() as temp:
            agent = Path(temp) / "agent one"
            agent.mkdir()
            dest = agent / ".agents/skills/horizon-sdlc"
            dest.mkdir(parents=True)
            (dest / "SKILL.md").write_text("old skill")
            (dest / "unrelated.md").write_text("preserve me")
            cmd = ["bash", str(ROOT / "scripts/sync.sh"), str(agent)]
            # Invalid second target must prevent writes to the first.
            bad = subprocess.run([*cmd, str(Path(temp) / "missing")], capture_output=True)
            self.assertNotEqual(bad.returncode, 0)
            self.assertEqual((dest / "SKILL.md").read_text(), "old skill")
            subprocess.run(cmd, check=True, capture_output=True)
            for name in FILES:
                self.assertEqual((dest / name).read_bytes(), (SKILL / name).read_bytes())
            self.assertEqual((dest / "unrelated.md").read_text(), "preserve me")
            backups = list((agent / ".horizon-backups").glob("*/SKILL.md"))
            self.assertEqual(len(backups), 1)
            self.assertEqual(backups[0].read_text(), "old skill")
            mtimes = {name: (dest / name).stat().st_mtime_ns for name in FILES}
            subprocess.run(cmd, check=True, capture_output=True)
            self.assertEqual(mtimes, {name: (dest / name).stat().st_mtime_ns for name in FILES})
            self.assertEqual(len(list((agent / ".horizon-backups").glob("*/SKILL.md"))), 1)

    @unittest.skipIf(os.name == "nt", "Windows sync is exercised separately in CI")
    def test_bash_four_agent_install(self):
        with tempfile.TemporaryDirectory() as temp:
            agents = [Path(temp) / name for name in ("lead", "full stack", "quality", "platform")]
            for agent in agents:
                agent.mkdir()
            subprocess.run(["bash", str(ROOT / "scripts/sync.sh"), *map(str, agents)],
                           check=True, capture_output=True)
            for agent in agents:
                dest = agent / ".agents/skills/horizon-sdlc"
                for name in FILES:
                    self.assertEqual((dest / name).read_bytes(), (SKILL / name).read_bytes())
                self.assertFalse((agent / ".horizon-backups").exists())

    @unittest.skipIf(os.name == "nt", "POSIX symlink probe")
    def test_bash_rejects_linked_destination(self):
        with tempfile.TemporaryDirectory() as temp:
            agent = Path(temp) / "agent"
            dest = agent / ".agents/skills/horizon-sdlc"
            dest.mkdir(parents=True)
            outside = Path(temp) / "outside.md"
            outside.write_text("must not change")
            (dest / "SKILL.md").symlink_to(outside)
            result = subprocess.run(["bash", str(ROOT / "scripts/sync.sh"), str(agent)], capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(outside.read_text(), "must not change")


if __name__ == "__main__":
    print(f"Horizon {VERSION}; core {len((SKILL / 'SKILL.md').read_bytes())} bytes; "
          f"SHA256 {hashlib.sha256((SKILL / 'SKILL.md').read_bytes()).hexdigest()}")
    unittest.main(verbosity=2)
