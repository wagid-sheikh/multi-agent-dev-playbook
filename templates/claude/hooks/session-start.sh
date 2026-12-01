#!/bin/bash
# Session-start hook for Claude Code (Chapter 5).
# Runs at startup, resume, /clear and after auto-summary. Whatever it prints is handed to Claude as context.
# Rules: never fail the session (always exit 0) and stay fast.
# Install: copy to .claude/hooks/session-start.sh, chmod +x, and add the SessionStart entry from settings.json.

cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0
ROADMAP="docs/roadmap.md"

echo "## Session-start briefing (from .claude/hooks/session-start.sh)"
echo

# 1. The "Where we left off" box, cut out of the roadmap by its markers.
echo "### Where we left off ($ROADMAP)"
if [ -f "$ROADMAP" ]; then
  sed -n '/<!-- where-we-left-off:start -->/,/<!-- where-we-left-off:end -->/p' "$ROADMAP" \
    | grep -v 'where-we-left-off:'
else
  echo "(no $ROADMAP yet)"
fi
echo

# 2. Uncommitted changes: the first sign the last session didn't finish.
echo "### git status"
STATUS=$(git status --short 2>/dev/null)
if [ -z "$STATUS" ]; then echo "(clean)"; else echo "$STATUS"; fi
echo

# 3. The last five commits.
echo "### Last 5 commits"
git log -5 --format='%h %cs %s' 2>/dev/null
echo

# 4. Warn if the last session probably didn't wrap up: uncommitted changes, or a commit newer than the box's
#    "Last session" date (written like "14 Mar 2026").
WARN=""
[ -n "$STATUS" ] && WARN="There are uncommitted changes."

BOX_DATE_TEXT=$(grep -o '\*\*Last session:\*\* [0-9]\{1,2\} [A-Za-z]\{3\} [0-9]\{4\}' "$ROADMAP" 2>/dev/null \
  | head -n 1 | sed 's/\*\*Last session:\*\* //')
# GNU date first (Linux), then BSD date (macOS).
BOX_DATE=$(date -d "$BOX_DATE_TEXT" +%Y-%m-%d 2>/dev/null \
  || date -j -f "%d %b %Y" "$BOX_DATE_TEXT" +%Y-%m-%d 2>/dev/null)
LAST_COMMIT_DATE=$(git log -1 --format=%cs 2>/dev/null)
if [ -n "$BOX_DATE" ] && [ -n "$LAST_COMMIT_DATE" ] && [[ "$LAST_COMMIT_DATE" > "$BOX_DATE" ]]; then
  WARN="${WARN:+$WARN }The latest commit ($LAST_COMMIT_DATE) is newer than the box's Last session date ($BOX_DATE)."
fi

if [ -n "$WARN" ]; then
  echo "### WARNING: the last session probably didn't wrap up"
  echo "$WARN Tell the user before doing anything else."
  echo
fi

echo "Brief the user in 3–5 lines on your first reply (see CLAUDE.md)."
exit 0
