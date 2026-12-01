#!/usr/bin/env bash
# audit-gate.sh: refuse to commit unless the latest audit for a handoff passed, on exactly this code (Chapter 7).
#
# Usage (Owner, from the code repo):  /path/to/planning/tools/audit-gate.sh /path/to/planning H-NNN
# Exit 0: safe to commit. Exit 1: refused, with the reason. Use it as the first step of your commit script, and run it
# again after staging (`git write-tree` must give the same id).
#
# Checks:
#   1. the newest docs/handoffs/H-NNN-audit-<N>.md in the planning repo is committed, with no unsaved edits;
#   2. its "- **Result:**" line starts with "**Pass";
#   3. it has a "- **Tree:**" line;
#   4. the tree id of everything `git add -A` would commit here equals that Tree line.
set -euo pipefail

readonly PLANNING_REPO="${1:?usage: audit-gate.sh <planning-repo> <H-NNN>}"
readonly HANDOFF="${2:?usage: audit-gate.sh <planning-repo> <H-NNN>}"

# Print a reason and stop.
fail() {
  echo "Refused: $1" >&2
  exit 1
}

# Tree id of everything `git add -A` would commit (tracked and untracked; ignored files excluded).
# Uses a throwaway index, so the real index and the files are not touched.
tree_id() {
  local index
  index="$(mktemp)"
  rm -f "${index}"
  GIT_INDEX_FILE="${index}" git read-tree HEAD
  GIT_INDEX_FILE="${index}" git add -A
  GIT_INDEX_FILE="${index}" git write-tree
  rm -f "${index}"
}

# Find the newest audit round for this handoff (highest N, not newest file time).
audit_file="$(find "${PLANNING_REPO}/docs/handoffs" -maxdepth 1 -name "${HANDOFF}-audit-*.md" \
  | sed -E 's/.*-audit-([0-9]+)\.md$/\1 &/' | sort -n | tail -n 1 | cut -d' ' -f2-)"
[ -n "${audit_file}" ] || fail "no audit file for ${HANDOFF} in ${PLANNING_REPO}/docs/handoffs"

relative_path="${audit_file#"${PLANNING_REPO}"/}"
git -C "${PLANNING_REPO}" ls-files --error-unmatch "${relative_path}" >/dev/null 2>&1 \
  || fail "${relative_path} is not committed in the planning repo"
[ -z "$(git -C "${PLANNING_REPO}" status --porcelain -- "${relative_path}")" ] \
  || fail "${relative_path} has unsaved changes"

grep -q '^- \*\*Result:\*\* \*\*Pass' "${audit_file}" || fail "${relative_path}: Result line is not a Pass"

audited_tree="$(sed -n 's/^- \*\*Tree:\*\* `\([0-9a-f]\{40\}\)`.*/\1/p' "${audit_file}" | head -n 1)"
[ -n "${audited_tree}" ] || fail "${relative_path}: no Tree line with a 40-character id"

current_tree="$(tree_id)"
[ "${current_tree}" = "${audited_tree}" ] \
  || fail "the code changed after the audit (audited ${audited_tree}, now ${current_tree}): re-audit"

echo "OK: ${relative_path} passed on this exact tree (${current_tree})."
