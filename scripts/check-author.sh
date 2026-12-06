#!/usr/bin/env bash
# Reject a commit whose author does not match the identity declared in .envrc.
#
# .envrc is the single source of truth for GIT_AUTHOR_NAME / GIT_AUTHOR_EMAIL
# in this repo. If direnv isn't loaded (e.g. a non-interactive shell or editor),
# git falls back to global config and can record the wrong author. This guard
# catches that before the commit lands.
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
envrc="${repo_root}/.envrc"

[ -f "$envrc" ] || exit 0

# Pull the expected identity straight from .envrc without executing it:
# grab the first assignment of each var and strip surrounding quotes.
_val() {
  sed -n "s/^[[:space:]]*export[[:space:]]\{1,\}$1=//p" "$envrc" \
    | head -n1 \
    | sed -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'$//"
}

want_name="$(_val GIT_AUTHOR_NAME)"
want_email="$(_val GIT_AUTHOR_EMAIL)"

# Nothing declared -> nothing to enforce.
[ -n "$want_name" ] && [ -n "$want_email" ] || exit 0

# What git will actually record as the author for this commit.
got_name="$(git var GIT_AUTHOR_IDENT | sed -E 's/ <.*//')"
got_email="$(git var GIT_AUTHOR_IDENT | sed -E 's/.*<([^>]*)>.*/\1/')"

if [ "$got_name" != "$want_name" ] || [ "$got_email" != "$want_email" ]; then
  cat >&2 <<EOF
commit author does not match .envrc

  expected: ${want_name} <${want_email}>
  got:      ${got_name} <${got_email}>

Run 'direnv allow' in this repo, or commit with:
  git commit --author="${want_name} <${want_email}>"
EOF
  exit 1
fi
