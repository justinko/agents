---
name: pr-comment-triage
description: Triages review feedback on a pull request — human review comments, bot reviewer findings, and failing CI raised in the discussion — verifies each claim against the actual code, and produces an ordered plan of the changes worth making. Replies on GitHub to every item it accepts, defers, or dismisses. Use when the user asks to triage, analyze, plan for, or respond to PR comments or reviewer feedback.
disable-model-invocation: true
---

# PR Comment Triage

Turn a pile of PR feedback into a short, ordered plan of work that is actually worth doing.

## Scope

- **Do** gather every unresolved piece of feedback, verify it against the current code, classify it, and write a plan.
- **Do** post a GitHub reply for every item you accept, defer, or dismiss, so no reviewer is left waiting.
- **Do not** make code changes. Stop after presenting the plan and wait for approval.
- **Do not** reply to anything you are escalating to the user — that answer is not yours to give.

## Workflow

Copy this checklist and track progress:

```
- [ ] 1. Identify the PR and read the diff
- [ ] 2. Gather all feedback (review threads, conversation, bots, CI)
- [ ] 3. Verify each claim against the code at current HEAD
- [ ] 4. Classify every item
- [ ] 5. Write the plan
- [ ] 6. Post replies for accepted, deferred, and dismissed items
```

### 1. Identify the PR and read the diff

If the user gave a PR number or URL, use it. Otherwise resolve the PR for the current branch.

```bash
gh pr view --json number,url,title,body,headRefName,baseRefName,reviewDecision,isDraft
gh pr diff
```

Read the repo's own conventions before judging any feedback — `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `.cursor/rules/`. A comment that contradicts a documented convention is usually the comment that is wrong.

### 2. Gather all feedback

Inline review threads, with resolution state (this is the main source):

```bash
gh api graphql -f query='
query($owner:String!, $repo:String!, $pr:Int!) {
  repository(owner:$owner, name:$repo) {
    pullRequest(number:$pr) {
      reviewThreads(first:100) {
        nodes {
          id isResolved isOutdated path line
          comments(first:20) {
            nodes { databaseId author { login } body createdAt }
          }
        }
      }
    }
  }
}' -F owner=OWNER -F repo=REPO -F pr=NUMBER
```

Review summary bodies and top-level conversation:

```bash
gh api repos/{owner}/{repo}/pulls/NUMBER/reviews --paginate
gh api repos/{owner}/{repo}/issues/NUMBER/comments --paginate
```

Failing CI, when the discussion points at it:

```bash
gh pr checks NUMBER
gh run view RUN_ID --log-failed
```

Skip resolved threads. Treat outdated threads (`isOutdated: true`) as likely stale but still check them — the line moved, which does not mean the issue went away.

Bot reviewers pack several findings into one comment. Split those into individual items; a single bot comment often mixes one real bug with three style nits.

### 3. Verify each claim against the code

Never take a reviewer's claim at face value, human or bot. For each item:

1. Read the referenced file at current HEAD, not the version quoted in the comment.
2. Confirm the code still looks the way the comment describes — later pushes may have fixed it.
3. Confirm the claim is actually true: trace the code path, check whether the guard the reviewer wants already exists elsewhere, check whether a test already covers it.
4. For a correctness claim you cannot confirm by reading, note that verification requires running something and say so in the plan.

State the evidence for your conclusion in the plan. "Confirmed: `nil` reaches `format_name` when the patient has no preferred name" is useful; "reviewer is right" is not.

### 4. Classify every item

| Bucket | Criteria |
|---|---|
| **Address now** | Claim is confirmed and the fix belongs in this PR's scope. |
| **Defer** | Claim is valid but out of scope — pre-existing behavior, unrelated refactor, or a change large enough to need its own review. |
| **Dismiss** | Claim is incorrect, based on stale code, already handled elsewhere, or conflicts with a documented repo convention. |
| **Ask the user** | Product or design decision, reviewers disagree with each other, or the tradeoff is genuinely the user's call. |

Bias toward **Address now** for correctness, security, and data-integrity findings. Bias toward **Defer** or **Dismiss** for stylistic preferences that the repo's linters and conventions do not require.

### 5. Write the plan

Use this structure:

```markdown
## PR #NUMBER — TITLE
N unresolved items: X to address, Y deferred, Z dismissed, W need your call.

### Address now (reply posted)
1. **`path/to/file.rb:42`** — *reviewer login*
   Comment: one-line summary of what they asked for.
   Finding: what you verified in the code, and why the change is warranted.
   Fix: the specific change you would make.

### Needs your call
- **`path/to/other.rb:88`** — *reviewer login*
  The question, the options, and your recommendation.

### Deferring (reply posted)
- **`path/to/file.rb:15`** — why it is out of scope for this PR.

### Dismissing (reply posted)
- **`path/to/file.rb:60`** — why the claim does not hold.
```

Order the "Address now" list by risk, highest first. Keep each item to a few lines — the user should be able to read the whole plan without scrolling through restated comment text.

### 6. Post replies for accepted, deferred, and dismissed items

Reply in-thread, using the `databaseId` of the thread's **first** comment:

```bash
gh api repos/{owner}/{repo}/pulls/NUMBER/comments/DATABASE_ID/replies \
  -f body='Confirmed — `format_name` gets nil when the patient has no preferred name. Adding the fallback at line 42.'
```

For top-level conversation comments:

```bash
gh pr comment NUMBER --body '...'
```

An accepted item's reply confirms the finding and names the change you intend to make. Since no code has been written yet, do not claim the fix is done and do not promise a timeline — "Adding the fallback at line 42" is right, "Fixed!" and "will address in a follow-up push shortly" are not. The exception is a finding the code already resolves via a later push: reply with the commit that did it and classify the item as dismissed.

Rules for replies:

- One reply per thread. Before posting, check whether the last comment in the thread is already yours (`gh api user --jq .login`); if it is, skip.
- Never reply to a resolved thread or to an item you escalated to the user.
- Be specific and factual: name the file, line, or commit that supports your reasoning.
- No apologies, no hedging. For a deferral, say what is being deferred and why, not "we'll get to it later."
- Do not resolve threads. That is the reviewer's call.

After posting, report which replies went out.

## Guardrails

- Read-only on the code. If the user approves the plan, that is a separate step.
- Posting is limited to comment replies. Never approve, request changes, merge, close, or push.
- If a reviewer's comment is ambiguous enough that you would be guessing at intent, put it in **Ask the user** rather than dismissing it.
- If the PR has no unresolved feedback, say so in one line and stop.

## Additional resources

- For pagination, GraphQL reply mutations, suggested-change parsing, and bot-specific notes, see [reference.md](reference.md).
