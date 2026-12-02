#!/usr/bin/env bash
# Read-only. Prints everything needed to catch up on one PR as a reviewer.
# Usage: bash collect.sh <owner/repo> <pr-number>
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: bash collect.sh <owner/repo> <pr-number>" >&2
  exit 2
fi

repo="$1"
pr="$2"
me="$(gh api user -q .login)"

echo "## PR ${repo}#${pr} (viewer: ${me})"
gh pr view "$pr" -R "$repo" \
  --json title,author,url,isDraft,baseRefName,headRefName,headRefOid,reviewDecision,mergeable,reviewRequests,createdAt,updatedAt \
  -q '"title: \(.title)\nauthor: \(.author.login)\nurl: \(.url)\ndraft: \(.isDraft)\nbase: \(.baseRefName)\nhead: \(.headRefName) @ \(.headRefOid[0:7])\nreviewDecision: \(.reviewDecision)\nmergeable: \(.mergeable)\nrequested: \([.reviewRequests[].login] | join(", "))\ncreated: \(.createdAt)\nupdated: \(.updatedAt)"'

echo
echo "## Reviews (all authors; [bot] = bot account)"
gh api "repos/${repo}/pulls/${pr}/reviews" --paginate \
  -q '.[] | "\(.submitted_at) \(.user.login)\(if .user.type == "Bot" then " [bot]" else "" end) \(.state) @ \(.commit_id[0:7])"'

echo
echo "## My last review"
last_commit="$(gh api "repos/${repo}/pulls/${pr}/reviews" --paginate \
  -q "[.[] | select(.user.login == \"${me}\")] | last | .commit_id // empty" | tail -1)"
if [ -n "$last_commit" ]; then
  echo "reviewed commit: ${last_commit}"
else
  echo "none (never reviewed)"
fi

echo
echo "## Commits (oldest first)"
gh api "repos/${repo}/pulls/${pr}/commits" --paginate \
  -q '.[] | "\(.sha[0:7]) \(.commit.committer.date) \(.commit.message | split("\n")[0])"'

if [ -n "$last_commit" ]; then
  echo
  echo "## Files changed since my last review (${last_commit:0:7}..head)"
  head_oid="$(gh pr view "$pr" -R "$repo" --json headRefOid -q .headRefOid)"
  if ! gh api "repos/${repo}/compare/${last_commit}...${head_oid}" \
    -q '"ahead_by: \(.ahead_by), behind_by: \(.behind_by)", (.files[] | "\(.status) \(.filename) +\(.additions) -\(.deletions)")' 2>/dev/null; then
    echo "compare failed (the reviewed commit was probably force-pushed away); read the whole PR diff instead"
  fi
fi

echo
echo "## Review comments (inline threads)"
gh api "repos/${repo}/pulls/${pr}/comments" --paginate \
  -q '.[] | "---\n[id=\(.id) reply_to=\(.in_reply_to_id // "-") \(.user.login) \(.created_at) \(.path):\(.line // .original_line // "-")]\n\(.body)"'

echo
echo "## Conversation comments"
gh api "repos/${repo}/issues/${pr}/comments" --paginate \
  -q '.[] | "---\n[\(.user.login) \(.created_at)]\n\(.body)"'

echo
echo "## Checks"
gh pr checks "$pr" -R "$repo" 2>&1 || true
