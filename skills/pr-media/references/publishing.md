# Publish reviewed media

Use this procedure only when creating or updating the PR is authorized. A local capture request ends with files and captions.

## Prepare the description

Read the repository template and, for an existing PR, retrieve the current body and head. Compare the head with the revision shown. Preserve unrelated sections, comments, formatting and still-current media. Replace evidence made stale by this change. Group the new items under the template's media heading or `## Screenshots`.

Use the CLI's Markdown. Keep each caption, legend and attachment reference in separate paragraphs. Use descriptive alt text. Reuse existing hosted URLs when the underlying evidence has not changed. For comparisons, label both revisions and use equal-size images side by side only when readable.

## Attach

Check that the installed `gh pr create` or `gh pr edit` supports `--attach`. Give each new file a Markdown image reference such as `![Editor toolbar](tmp/pr_media/feature/editor.png)`, including videos. Match the exact path passed to the command. Bare local paths and HTML image tags can leave the file in an appended gallery.

Prepare the full body in an ignored file. Immediately before editing, reread the PR. If the body or head has changed, reconcile the new content and confirm the media still applies.

```sh
gh pr edit "$pr" --body-file tmp/pr_media/body.md \
  --attach tmp/pr_media/feature/editor.png \
  --attach tmp/pr_media/feature/publish.webm
gh pr view "$pr" --json body,headRefOid,url
```

For a new PR use the same body and attachments with the authorized `gh pr create` invocation. For an HTML comparison table, upload with Markdown references first. Use the returned hosted URLs in the table on a second edit without attachments.

## Verify and recover

- Inspect the saved body and rendered PR. Match every caption and legend to the intended asset. Check that images load and videos play from their own hosted URLs. Look for local paths, broken references, duplicate galleries and missing files.
- After an interrupted or partial upload, fetch the body before retrying. Match successful uploads to the inspected files, comparing downloaded bytes if the mapping is unclear. Reuse those URLs, repair missing references and attach only the remaining files. Remove only duplicate content introduced by this operation. Verify again.
- If a hosted video will only open as a link, report that limitation. If access, tooling or a changed head blocks publishing, preserve the existing PR and return the local paths, captions and precise blocker. Distinguish uploaded media from verified rendering.
