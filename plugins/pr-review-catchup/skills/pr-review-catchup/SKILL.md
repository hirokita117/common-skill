---
name: pr-review-catchup
description: "Catch up on pull requests awaiting your review in one repository: what changed since your last review, what to point out, and whether to approve. Use when the user types /pr-review-catchup or asks things like 「レビュー来てる PR を確認して」「前回レビューしてから何が変わった？」「承認していい？」「再レビューして」. Only looks at the current repository (or the one given as owner/repo). Does not post reviews unless the user explicitly says so."
argument-hint: "[owner/repo]"
allowed-tools: Bash(gh *), Bash(git *), Bash(bash *)
---

# PR review catch-up

Report, for each open PR in one repository that is waiting on the user's review, what changed since they last reviewed it, what is worth pointing out, and whether to approve. Write the report in Japanese.

## 1. Decide the repository

- If `$ARGUMENTS` contains `owner/repo`, use it.
- Otherwise use the current directory's repository: `gh repo view --json nameWithOwner -q .nameWithOwner`.
- Look at this repository only. Do not search the whole organization or the user's other repositories, even if `gh search prs` would make that easy.

## 2. List the target PRs

Run both and merge the results (open PRs only):

```bash
gh pr list -R <repo> --search "review-requested:@me" --json number,title,author,updatedAt,baseRefName
gh pr list -R <repo> --search "reviewed-by:@me -author:@me" --json number,title,author,updatedAt,baseRefName
```

- Exclude PRs the user authored.
- A PR the user already approved and that has no commits since is "nothing to do": list it at the end, do not analyze it.
- PRs with no activity for months are "stale": list them at the end with one line each, do not analyze them.

## 3. Collect the material for each PR

```bash
bash ${CLAUDE_SKILL_DIR}/scripts/collect.sh <repo> <number>
```

Always run it through `bash`. In zsh, a `for p in "a b"; do set -- $p` loop does not split words, so inline loops silently break.

The script prints: PR metadata (base branch, requested reviewers, CI), every review with its commit, the commit the user last reviewed, all commits, the files changed since that commit, inline review threads, conversation comments, and checks.

From it, work out:

- **Previous review**: when, which commit, what the user asked or pointed out (their inline comments and conversation comments).
- **Author's response**: replies to each point, and the commits they cite.
- **Stacked PRs**: if the base branch is another PR's head branch, note the merge order.
- Separate bot reviews (PR Agent, Claude, Codex, Devin, github-actions, …) from human reviews. Bot findings the author already answered are context, not open items.

## 4. Read the diff

- Reviewed before: read the diff from the reviewed commit to head.
  ```bash
  gh api repos/<repo>/compare/<reviewed-sha>...<head-sha> -H "Accept: application/vnd.github.diff"
  ```
  If the compare fails (force-pushed), read `gh pr diff <number> -R <repo>` and say so in the report.
- Never reviewed: read the whole PR with `gh pr diff`.
- If the repository is checked out locally, `git fetch origin <head-branch>` and `git diff` also work, and let you open surrounding files.

## 5. Decide

For each PR decide one of: 承認 / コメント付きで承認 / 変更を依頼.

- Check whether each of the user's previous points was actually addressed in code, not just answered in a reply.
- Before raising a new point, confirm it in the code (open the surrounding file, the shared middleware, the existing tests). If it turns out to be covered elsewhere, put it under "指摘しなくてよいもの" with the reason instead of dropping it silently.
- Follow the repository's own rules (`CLAUDE.md`, `AGENTS.md`, `docs/`) when judging style and comments.
- Check whether the PR description admits something unfinished (for example "not verified against the real DB yet"). That is often the one comment worth leaving.
- Keep blocking points and nice-to-have points apart. Do not invent points to have something to say.

## 6. Report

Write in Japanese, one section per PR, most actionable first:

```markdown
## 1. [owner/repo#123](url)（タイトル）

**前回のレビュー（日付）からの変更**
- 前回の指摘・質問と、それへの対応（コミット）
- それ以外の変更

**判断：承認 / コメント付きで承認 / 変更を依頼**
- 根拠
- 投稿するコメント案（引用ブロックで、そのまま貼れる文面）
- 指摘しなくてよいもの（理由付き）
- stack PR ならマージ順
```

Then a short "対応が要らない PR" list for already-approved and stale PRs.

## 7. Do not post on your own

Approving, commenting, or requesting changes on GitHub is visible to others. Do not run `gh pr review` or `gh pr comment` unless the user explicitly asks in this conversation. End by asking whether to post, and when they agree, post exactly the drafted text.
