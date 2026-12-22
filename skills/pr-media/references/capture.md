# Capture

## Prepare the application

Work from the app checkout. Reuse its running server or start one per project instructions. Confirm its actual local origin, including port and scheme. Check the page before scripting it. Look for hidden duplicate controls, variable record IDs, stale assets and authentication redirects.

Use the project's locked `pr-media` dependency. In a fresh npm checkout run `npm ci` then `npx playwright install chromium` (Linux may need `--with-deps`). If the project lacks the CLI, use the [v0.2.0 package](https://github.com/justinko/pr-media/tree/v0.2.0#readme) from a temporary npm directory and run its absolute executable from the checkout. Keep dependency changes out of unrelated PRs.

Create `tmp/pr_media/` and confirm Git ignores the inputs and outputs. Otherwise use a private scratch checkout or local Git excludes. Run each role separately. Use preloaded local cookies or `signIn` before recording. Keep session values out of logs, screenshots and captions. Avoid actions that contact paid or production services.

## Plan the shots

For comparisons, use separate worktrees, databases and ports for the PR base and proposed revision. Match fixtures, role, viewport, scroll and state. Use the same CLI version and give each file a distinct name. If the baseline cannot be reproduced, show the current result and explain the limitation.

Save a list such as `tmp/pr_media/editor.json`. Replace the origin, selectors and paths with ones verified in the app.

```json
{
  "baseUrl": "http://editor.localhost:1355",
  "shots": [
    {
      "name": "1-editor",
      "caption": "Sellers can publish without leaving the editor.",
      "element": "#editor-toolbar",
      "steps": [
        { "goto": "/editor" },
        { "waitForHidden": ".loading" },
        { "highlight": "#publish", "label": "Publish website" }
      ]
    },
    {
      "name": "2-editor-mobile",
      "viewport": "mobile",
      "caption": "The publish action stays visible on a narrow screen.",
      "steps": [
        { "goto": "/editor" },
        { "highlight": "#publish", "label": "Publish website" }
      ]
    }
  ],
  "clips": [
    {
      "name": "3-publish",
      "caption": "Publishing updates the website status in place.",
      "steps": [
        { "goto": "/editor" },
        { "highlight": "#publish", "label": "Publish website" },
        { "click": "#publish" },
        { "waitFor": ".published" },
        { "highlight": ".published", "label": "Published status" }
      ]
    }
  ]
}
```

- Every entry needs a unique lowercase, dash-separated name and at least one step. Supply optional `cookies` as an array of name/value objects. The optional `signIn` steps run once. Each entry starts with the resulting cookies. Local storage can persist across entries.
- Each step has one action. Use a local path with `goto`. Use Playwright selectors with `click`, `hover`, `scrollTo`, `highlight`, `fill` or `select`. Add `text` to fill or select. Use `{"press":"Enter"}` for the focused control.
- Prefer `waitFor` and `waitForHidden` on an observable result over `wait` in milliseconds. Use `waitForLoad: true` for navigation. Scroll an offscreen target into view before marking it.
- Set `viewport` on the list or override it per entry. Use `desktop` (1600 × 1000), `laptop` (1280 × 800), `tablet` (768 × 1024), `mobile` (390 × 844), or an object with positive integer `width` and `height`. Report viewport checks accurately. They do not test a physical device.
- A still can use `fullPage: true` or an `element` crop. The crop takes precedence. Keep all highlighted targets inside it. Mark each change with a short two-to-five-word label unless the entire image is the change. Check arrow placement and the numbered legend together.
- Start clips with `goto` then show the interaction. Highlight the control immediately before using it. Navigation, clicks and key presses clear arrows. Mark the result afterward. The pointer and click markers appear automatically. Adjust `pauseMs` (default 1500) to keep the final state readable without dead time.

## Run and review

```sh
npm run pr-media -- --validate tmp/pr_media/editor.json
npm run pr-media -- tmp/pr_media/editor.json
```

Use only files listed by the successful run in `tmp/pr_media/<branch>/`. Reusing a name overwrites that file. On failure, check the reported entry and step against the live page, fix the fixture or selector, and repeat. A valid JSON list alone does not establish a successful capture.

Open every PNG. Play each WebM or inspect frames spanning the interaction and final state. For example, extract frames with `ffmpeg -i clip.webm -vf fps=2 tmp/pr_media/frame-%04d.png`. Check the last frame separately for short transitions.

Recapture if navigation covers content, the crop cuts off an arrow, fonts or images are missing, the wrong role appears, a preview frame failed, the page still shows a spinner, or the outcome is unclear. Check for local paths, private data and session values. Correct the source fixture and recapture if needed.

Remove temporary lists containing credentials when finished. Stop only servers started for this task. Preserve the reviewed files until delivery is verified.
