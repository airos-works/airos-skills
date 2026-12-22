# Working on the air/OS skills

- `skills/` is the source of all three skills. `codex/` holds only what differs
  for Codex: its own `SKILL.md` for the desktop and touch skills, and
  `agents/openai.yaml`. `install.sh` puts the two together. Never edit an
  installed copy in `~/.claude/skills` or `~/.codex/skills`: change it here, then
  run `./install.sh`.
- A rule that changes in a skill for Claude Code usually changes in the Codex one
  too. `airos-icons` is one text for both.
- The system's source is [airos-works/haiku](https://github.com/airos-works/haiku).
  Paths in the skills such as `headers/os/MobileKit.h` and `docs/airos/` are in
  that tree. When Mobile Kit or a public UI class changes there, update the skill
  in the same session, including the Kit version in
  `skills/airos-mobile-ui/SKILL.md` and the column in `mobile-kit-catalog.md`.
- When a rule turns out to be wrong in practice, fix the rule here.
- Test before a push: `python3 tests/test_repository.py` and
  `python3 skills/airos-icons/tests/test_airicon.py`. After a change to the icon
  fitting also look at a sheet of the whole catalog. After one to the renderer
  compare it with the system's (`skills/airos-icons/references/pipeline.md`).
- Raise `version` in `.claude-plugin/plugin.json` with every change to a skill:
  installed plugins update only when it does.
- Finished, tested work goes to `main`. This repository is public: no lab
  addresses, credentials, or captures of private data.
