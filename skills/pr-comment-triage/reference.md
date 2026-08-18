# PR Comment Triage — Reference

Details for cases the main workflow does not cover.

## Resolving owner and repo

`gh api` substitutes `{owner}` and `{repo}` from the current directory's remote, so REST paths can be written literally. The GraphQL query cannot use those placeholders — pass them explicitly:

```bash
eval "$(gh repo view --json owner,name --jq '"OWNER=\(.owner.login) REPO=\(.name)"')"
gh api graphql -F owner="$OWNER" -F repo="$REPO" -F pr=123 -f query='...'
```

`-F` type-converts its argument (numbers, booleans, `@file`), which is why the PR number must use `-F` and not `-f`. GraphQL's `pullRequest(number:)` rejects a string.

## Pagination

REST endpoints default to 30 items per page; always pass `--paginate`.

GraphQL `reviewThreads(first:100)` caps out at 100. On a PR with more threads, page through:

```bash
gh api graphql -f query='
query($owner:String!, $repo:String!, $pr:Int!, $after:String) {
  repository(owner:$owner, name:$repo) {
    pullRequest(number:$pr) {
      reviewThreads(first:100, after:$after) {
        pageInfo { hasNextPage endCursor }
        nodes { id isResolved isOutdated path line
          comments(first:20) { nodes { databaseId author { login } body } } }
      }
    }
  }
}' -F owner="$OWNER" -F repo="$REPO" -F pr=123 -F after=CURSOR
```

A thread whose `comments(first:20)` is truncated is rare; if `totalCount` exceeds what you fetched, refetch that thread by node id rather than raising the page size for every thread.

## Replying via GraphQL

The REST replies endpoint needs the thread's root comment `databaseId`. If you only have the thread node id, use the mutation instead:

```bash
gh api graphql -f query='
mutation($threadId:ID!, $body:String!) {
  addPullRequestReviewThreadReply(input:{pullRequestReviewThreadId:$threadId, body:$body}) {
    comment { url }
  }
}' -F threadId=THREAD_NODE_ID -f body='...'
```

Pass reply bodies with `-f body=@-` and pipe from stdin when the text contains backticks, quotes, or newlines that shell quoting would mangle.

## Suggested changes

A comment body containing a ```suggestion fenced block is a one-click suggested change. Treat the suggestion as the reviewer's proposed diff and verify it the same way as prose feedback — suggestions are frequently written against a stale version of the line and will not apply cleanly.

Do not commit suggestions via the GitHub API. They belong in the plan like any other change.

## Bot reviewers

- **Bugbot** posts one comment per finding with a severity and a location. Findings marked low-confidence are worth confirming carefully before accepting.
- **GitHub Copilot** review comments arrive as a single review with many inline comments, author login `copilot-pull-request-reviewer[bot]`. Style-only observations here are usually safe to dismiss when the repo's linters do not flag them.
- **CodeRabbit** bundles a summary comment plus inline comments, and frequently repeats the same finding across several files. Group repeats into one plan item.
- Any author login ending in `[bot]` should be split into individual findings before classification.

To separate humans from bots in one pass:

```bash
gh api repos/{owner}/{repo}/pulls/NUMBER/comments --paginate \
  --jq '.[] | {id: .id, login: .user.login, bot: (.user.type == "Bot"), path, line, body}'
```

## CI failures

`gh pr checks` reports status only. To get the failing output:

```bash
gh pr checks NUMBER --json name,state,link --jq '.[] | select(.state == "FAILURE")'
gh run view RUN_ID --log-failed
```

Only triage a CI failure when the discussion raises it or the user asks. A red check that nobody commented on is a separate task from responding to review feedback — mention it in one line and move on.

## Committing and pushing

Fork PRs — check whether you can write to the head:

```bash
gh pr view --json headRepositoryOwner,maintainerCanModify
```

If the head is a fork you cannot write to, implement and commit locally, then tell the user to push, and hold the replies until they have.

Protected-branch and pre-push hook rejections: report the rejection verbatim. Do not retry with `--no-verify`.

Draft PRs: approval still gates the work. Nothing special about the push.

## Draft and stacked PRs

On a draft PR, reviewer comments are often exploratory. Weight them toward **Ask the user** rather than dismissing.

When the PR targets another feature branch rather than the default branch, a comment about code that arrived from the base branch is out of scope for this PR — defer it and say which branch owns the change.
