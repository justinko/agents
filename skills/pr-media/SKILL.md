---
name: pr-media
description: Capture and inspect local screenshots and interaction videos for pull requests. Use when preparing or updating a PR with visible changes, or when asked for PR media, responsive captures, or before-and-after evidence.
---

# PR media

Give reviewers a short tour of what changed. Respect the project's PR template and any more specific evidence requirements.

## Choose the evidence

Review the complete diff from the merge base with the intended PR base. Include relevant uncommitted work for local previews. Trace data and backend changes through the views they affect. Confirm the running checkout, revision, role and synthetic records match what you intend to show.

- Cover each distinct screen or state with a PNG. Show a new page in context. Crop a small change to its component with enough context to identify it.
- Record each changed interaction through its visible outcome in a short WebM. Combine related steps when that makes the journey easier to follow.
- Include materially different roles, loading, empty and error states when they changed. Include desktop and narrow layouts for responsive changes.
- For a visual fix or redesign, compare matching views of the base and proposed revisions when reproducible. Explain any limit on the comparison.
- For a PR with no visible change, give a one-line reason under `## Screenshots` when applicable. If a visible change cannot be captured, identify the missing evidence and blocker.

## Capture and inspect

Read the active checkout's `docs/pr-media.md` for setup, fixtures and authentication. If absent, use the project's development guide and existing local test fixtures. Follow [Capture](references/capture.md) for shot lists, annotations, comparisons and recovery.

Use only local synthetic data. Keep credentials, shot lists and media out of Git. Inspect every PNG and the full sequence of every clip. Fix and recapture any obscured, misleading, incomplete or sensitive evidence.

## Deliver

Lead with the most important change. Group related captures, remove duplicates and caption each with what to check and why it matters.

For local requests, return paths and captions. When PR creation or editing is authorized, follow [Publishing](references/publishing.md) to attach and verify the inspected files. Report which evidence is local, uploaded or still missing.
