#!/bin/sh
# Install the air/OS skills for coding agents.
#	install.sh [--claude] [--codex] [--link]
# Without --claude or --codex: for Claude Code, and for Codex if it is set up.
# --link makes symbolic links to this checkout in place of copies (Claude Code
# only: the Codex skills are put together from two directories).
set -e
src=$(cd "$(dirname "$0")" && pwd)
claude="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
codex="${CODEX_SKILLS_DIR:-${CODEX_HOME:-$HOME/.codex}/skills}"
want_claude= want_codex= link=
for option; do
	case "$option" in
		--claude) want_claude=1 ;;
		--codex) want_codex=1 ;;
		--link) link=1 ;;
		*) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 2 ;;
	esac
done
if [ -z "$want_claude$want_codex" ]; then
	want_claude=1
	if [ -d "$codex" ]; then want_codex=1; fi
fi

if [ -n "$want_claude" ]; then
	mkdir -p "$claude"
	for skill in airos-native-ui airos-mobile-ui airos-icons; do
		rm -rf "${claude:?}/$skill"
		if [ -n "$link" ]; then
			ln -s "$src/skills/$skill" "$claude/$skill"
		else
			cp -R "$src/skills/$skill" "$claude/$skill"
		fi
		echo "installed $claude/$skill"
	done
fi

if [ -n "$want_codex" ]; then
	mkdir -p "$codex"
	for skill in airos-native-ui airos-mobile-ui airos-icons; do
		rm -rf "${codex:?}/$skill"
		mkdir "$codex/$skill"
		# the same skill for both, or only the script they share
		case "$skill" in
			airos-icons) cp -R "$src/skills/$skill/." "$codex/$skill/" ;;
			airos-mobile-ui) cp -R "$src/skills/$skill/scripts" "$codex/$skill/" ;;
		esac
		cp -R "$src/codex/$skill/." "$codex/$skill/"
		echo "installed $codex/$skill"
	done
fi
