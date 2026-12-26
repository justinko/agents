---
name: ui-polish
description: Audit and refine an existing app's visual hierarchy, spacing, responsive layout, and surface styling while preserving its brand. Use for a visual polish pass, a UI audit, or requests to simplify crowded screens, competing controls, or heavy dark-mode borders. Skip copy-only edits, new app design, and screenshot capture alone.
---

# UI polish

Make the main task easier to see and use while keeping the product recognizable. Preserve what gives light mode its character, including intentional texture, depth, and contrast.

By default, audit the whole app, make targeted improvements, and verify them. Honor a narrower request. For an audit or plan only, stop after inspection and return prioritized findings with visual evidence and proposed fixes.

## Inspect the running app before editing

Use the project's setup and browser instructions. Reuse or start the app for the active checkout with representative synthetic data. If you cannot open the app, stop before editing and report the blocker. Flag individual inaccessible screens as unverified.

Map the main screens from navigation, routes, and shared layouts. Open each in scope on desktop, tablet, and narrow mobile in every supported theme. Capture baselines and track screen, role, data, viewport, theme, and open state so you can repeat the same views. Include menus, dialogs, and states that change the layout.

Read the corresponding templates, components, and stylesheets alongside the rendered views. Identify what to keep from the strongest existing screens. For each problem, record where it appears, what distracts from the primary task, and whether the cause is shared or local.

- **Headers and toolbars** — Look for stacked rows, conflicting alignments, uneven heights, and space consumed before the content starts. Watch where controls wrap as the viewport narrows.
- **Borders and surfaces** — Check whether cards, fields, buttons, badges, and code blocks all carry equally strong outlines, especially in dark mode. Preserve deliberate contrast where it distinguishes a product preview or highlights a key result.
- **Active states** — Check which action draws the eye first. Look for tabs, segmented controls, and mode switches competing with each other or the main action.
- **Utilities** — Identify occasional actions occupying prime space. Check the actual workflow before moving anything people need frequently.
- **Lists** — Look for repeated loud icons, shadows around every row, and statuses that are hard to tell apart.
- **Details** — Check disclosure markers, dashed placeholders, active navigation, form alignment, and cramped or oversized dialogs.

## Refine the hierarchy

Address recurring problems in shared tokens and the app shell first. Fix one-off issues locally. Keep the app's typography, palette, iconography, and spacing conventions. Follow existing component patterns and preserve working interactions. Leave effective screens alone.

- **Surfaces** — Distinguish subtle dividers (`--line`), resting card and control edges (`--border`), and raised hover or selected fills (`--surface`) using the project's equivalents. Reserve strong edges for focus, hover, and intentional hero frames. Soften dark-mode outlines without losing control boundaries or text contrast.
- **Layout rhythm** — Align titles, toolbars, and content to common edges. Group related elements with tighter spacing and leave more room between sections. Move status or metadata beside the eyebrow or title where it saves a row. Keep viewer and content controls on one shared-height row through tablet widths where they fit. Let mobile controls reflow in task order without clipping or shrinking touch targets.
- **Actions** — Give at most one action per view primary emphasis. Keep the one or two most frequent actions visible in the header. Put occasional actions in a labeled overflow control when useful. Support keyboard activation, visible focus, expanded state, Escape and outside-click dismissal, and focus return on Escape.
- **Selection** — Make the current page clear in navigation. Give the main selection a distinct active treatment, secondary switches a quieter surface, and tertiary actions ghost styling with accessible names. Keep destructive actions calm at rest with a subtle danger tint on hover and focus. Preserve clear labels and confirmations.
- **Lists** — Where items form a continuous list, try one container with hairline separators and subtle hover and focus states. Remove redundant decoration. Distinguish statuses with readable labels and more than color alone.
- **Forms and code** — Recess fields within panels and dialogs while preserving select arrows and focus rings. Align single-field forms inline when space permits. Replace placeholder-like dashed code boxes with recessed surfaces and ghost copy buttons that give feedback. When replacing a default disclosure triangle with an icon, retain native disclosure behavior and a clear expanded state.
- **Dialogs** — Tighten headers, separate footer actions with a subtle divider, and use restrained backdrop blur when it suits the app. Check long content, keyboard dismissal, and focus restoration. Respect reduced motion.

## Verify the result

Run the project's test suite and linters. Update affected layout and markup assertions to express the new behavior while retaining coverage. Add tests for new interactions, including opening an overflow menu by keyboard, selecting an action, dismissing with Escape or an outside click, and restoring focus appropriately.

Reopen and screenshot every affected screen, including consumers of changed shared styles, on desktop and narrow mobile in each supported theme. Capture affected menus and dialogs open. Recheck tablet alignment and the widths where wrapping changed. Inspect the screenshots against matching baselines, fix regressions, and recapture. Check long labels, overflow, contrast, and keyboard focus in the running app.

Report the changes and what they improve, local screenshot paths, checks run and their results, and gaps in coverage. Keep screenshots out of Git. Leave commits, pushes, and publishing to an explicit request.
