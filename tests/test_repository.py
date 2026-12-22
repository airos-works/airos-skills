#!/usr/bin/env python3
"""python3 tests/test_repository.py: manifests, skill headers, the references
between files, and the installer. No dependencies, no network."""
import json
import os
import re
import subprocess
import tempfile
import unittest
from pathlib import Path

TOP = Path(__file__).resolve().parents[1]
NAMES = ["airos-icons", "airos-mobile-ui", "airos-native-ui"]


def header(path):
	"""name and description of a SKILL.md"""
	match = re.match(r"---\nname: (.+)\ndescription: (.+)\n---\n", path.read_text())
	return match.groups() if match else (None, None)


def install(target, *options):
	environment = dict(os.environ, HOME=str(target))
	for name in ("CLAUDE_SKILLS_DIR", "CODEX_SKILLS_DIR", "CODEX_HOME"):
		environment.pop(name, None)
	subprocess.run([str(TOP / "install.sh"), *options], env=environment, check=True, stdout=subprocess.DEVNULL)


class Repository(unittest.TestCase):
	def check_skill(self, directory):
		name, description = header(directory / "SKILL.md")
		self.assertEqual(name, directory.name)
		self.assertLessEqual(len(description), 1024)
		for page in directory.rglob("*.md"):
			for path in re.findall(r"`((?:references|assets|scripts|tests)/[\w./-]+\.\w+)", page.read_text()):
				self.assertTrue((directory / path).exists(), "%s names %s" % (page, path))

	def test_skills(self):
		self.assertEqual(sorted(p.name for p in (TOP / "skills").iterdir()), NAMES)
		for name in NAMES:
			self.check_skill(TOP / "skills" / name)

	def test_manifests(self):
		plugin = json.loads((TOP / ".claude-plugin/plugin.json").read_text())
		market = json.loads((TOP / ".claude-plugin/marketplace.json").read_text())
		self.assertEqual([p["name"] for p in market["plugins"]], [plugin["name"]])

	def test_links(self):
		for page in TOP.glob("*.md"):
			for link in re.findall(r"\]\((?!https?:|#)([^)#]+)", page.read_text()):
				self.assertTrue((TOP / link).exists(), "%s links to %s" % (page.name, link))

	def test_install(self):
		with tempfile.TemporaryDirectory() as target:
			target = Path(target)
			install(target)
			self.assertFalse((target / ".codex").exists())
			install(target, "--claude", "--codex")
			install(target, "--claude", "--codex")
			for agent in (".claude", ".codex"):
				self.assertEqual(sorted(p.name for p in (target / agent / "skills").iterdir()), NAMES)
				for name in NAMES:
					self.check_skill(target / agent / "skills" / name)
			for name in NAMES:
				self.assertTrue((target / ".codex/skills" / name / "agents/openai.yaml").exists())
			install(target, "--claude", "--link")
			self.assertTrue((target / ".claude/skills/airos-icons").is_symlink())
			install(target, "--claude")
			self.assertFalse((target / ".claude/skills/airos-icons").is_symlink())
			self.assertTrue((TOP / "skills/airos-icons/SKILL.md").exists())


if __name__ == "__main__":
	unittest.main()
