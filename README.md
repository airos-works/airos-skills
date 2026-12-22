# air/OS skills

Skills that teach coding agents to design, build and review user interfaces for
[air/OS](https://airos.works), a fork of Haiku, with its native C++ API. For Claude
Code and Codex.

| Skill | Use it for |
|---|---|
| [airos-native-ui](skills/airos-native-ui/SKILL.md) | Desktop windows: menus, dialogs, controls, layout, text, color, dark mode, scaling, keyboard, drag and drop, accessibility, localization, and a review checklist. |
| [airos-mobile-ui](skills/airos-mobile-ui/SKILL.md) | Touch: Mobile Kit, the air/OS Mobile shell, tablet mode, and phone and tablet layouts that are a second presentation of the same window. |
| [airos-icons](skills/airos-icons/SKILL.md) | Icons: symbols for menus, buttons and tool bars, sidebar badges, application and document icons. |

The two window skills combine the Be Book, the Haiku Human Interface Guidelines,
Apple's guidelines for what Haiku leaves open, and what air/OS adds: sheets, dark
mode, display scaling, accessibility and Mobile Kit. They cover Mobile Kit 7.

## Install

**Claude Code, as a plugin:**

```
/plugin marketplace add airos-works/airos-skills
/plugin install airos-skills@airos
```

**From a checkout**, for Claude Code, and for Codex if it is set up:

```sh
git clone https://github.com/airos-works/airos-skills
cd airos-skills
./install.sh            # copies; run it again after a git pull
./install.sh --codex    # only Codex
./install.sh --link     # links to the checkout (Claude Code only)
```

Use one of the two ways for Claude Code: with both, every skill is there twice.
A skill loads by itself, in the next session, when a task matches its description.

## The icon tool without an agent

[`airicon.py`](skills/airos-icons/scripts/airicon.py) turns SVG drawings into HVIF, the
system's vector format, and fits them to the pixel grid so that they are sharp at
every display scale. It needs only Python 3.

```sh
cd skills/airos-icons
scripts/airicon.py get folder-open -o open.svg
scripts/airicon.py sheet open.svg -o open.png     # every scale, light and dark
scripts/airicon.py check open.svg
scripts/airicon.py build open.svg --rdef Icons.rdef
```

Its options are in [pipeline.md](skills/airos-icons/references/pipeline.md).

## Examples

Complete programs, built with the air/OS SDK and run on air/OS:

- [DocumentWindow.cpp](skills/airos-native-ui/assets/DocumentWindow.cpp): a document
  window with a menu bar, a save-changes sheet, recent files and a saved frame.
- [ReaderWindow.cpp](skills/airos-mobile-ui/assets/ReaderWindow.cpp): a list and
  detail window with a desktop and a touch presentation.
- [IconGallery.cpp](skills/airos-icons/assets/IconGallery.cpp): icons in a tool bar, a
  menu, buttons and a view of its own.

## Contributing

See [AGENTS.md](AGENTS.md). The tests are `python3 tests/test_repository.py` and
`python3 skills/airos-icons/tests/test_airicon.py`.

## License

[MIT](LICENSE). The icon skill contains outlines from Material Design Icons (Apache
License 2.0) and a port of parts of Haiku's icon renderer and Anti-Grain Geometry:
see its [NOTICE](skills/airos-icons/NOTICE.md).
