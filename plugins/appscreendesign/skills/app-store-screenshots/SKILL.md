---
name: app-store-screenshots
description: Build, recreate or revise editable App Store and Google Play screenshot sets with AppScreenDesign over MCP. Use when the task involves store screenshots, screenshot templates, 3D device mockups, panoramic sets, or localizing store artwork into one or more locales.
metadata:
  short-description: Editable store screenshots via AppScreenDesign MCP
---

# App Store screenshots with AppScreenDesign

AppScreenDesign is an editable scene API, not an image generator. Every screen you create stays structured: device layers, text layers, image layers, vector layers and 3D lighting. Output is never a flattened render until the final export.

Remote MCP endpoint: `https://appscreendesign.com/mcp` (streamable HTTP, OAuth). REST alternative: `/v1/*` with `APPSCREENDESIGN_API_KEY`.

## Before you build

Complete references live on the site — fetch only what the task needs:

- Tool map and permissions: `https://appscreendesign.com/downloads/appscreendesign-agent/`
- Scene schema and layer authoring: same directory, `references/scene-authoring.md`
- Task workflows: `references/workflows.md`
- Validation and recovery: `references/validation.md`

## Classify the input first

1. **Visual reference only** (a screenshot of someone else's store page, a moodboard). Reproduce the composition as editable layers. Do not upload the reference image or crops derived from it. Build it from shapes, text, elements, devices and the user's own artwork.
2. **App captures supplied.** Upload the real captures with the screenshot/asset tool, then bind them to device or image layers. Keep decorative composition editable.
3. **Existing project.** Read it first, preserve scene metadata, then make guarded edits. Never rebuild from scratch what already exists.
4. **Template selection.** Compare candidates, preview, apply. Comparison renders are review artifacts, not deliverables.
5. **Localization.** Set `locale` on every read, write, upload, preview and export. Locale copy, captures and layout overrides are independent per locale — do not assume the source layout survives translation.

## Workflow

1. **Ask for the app's purpose in one line** if it is not obvious from the captures. Skip if it is.
2. **Pick a canvas family before styling.** iPhone 6.9", iPhone Duo (outer and inner are separate), iPad Pro 13", Apple Watch, Mac, Vision Pro, Play phone/tablet, Play feature graphic. One design per family; never stretch one canvas across families.
3. **Plan the set as a sequence.** Panel 1 carries the value proposition, panels 2–3 must stand alone because they appear in search results, later panels carry secondary features. 6 panels is a safe default, 10 is the store maximum.
4. **Build the scene.** Position 3D hardware with real pitch/yaw/roll and studio lighting. Headlines live in text layers so they stay editable. Keep the app UI sharp — do not bake it into a background image.
5. **Localize.** For each target locale, check for text overflow (German expansion, Arabic RTL mirroring, CJK line-height) rather than trusting the translated string to fit.
6. **Validate before export.** Confirm canvas family, alpha channel absence for App Store PNGs, and that every panel rendered at the target pixel size.
7. **Export.** Return the store-ready set plus an editable project link so the user can revise without redoing the work.

## Template sample copy is the template's, not the app's

A template's `defaultCopy` is illustrative design copy, and some of it carries claims the app has not earned — install counts, player counts, stage counts, ratings, "award-winning". Shipping that text unchanged makes the user's listing false.

After you select a template, before you render or export:

1. Read the template (`GET /v1/templates/{id}`, or the template payload in the project) and extract every `defaultCopy` value that contains a number, count, rating, superlative or award.
2. Report those strings to the user in one short list — quote them exactly, name the panel or token.
3. Offer the rewrite: neutral feature wording, or the user's own figure if they have it verified.
4. Never decide alone. Keeping the sample text is the user's call; replacing it with a plausible-looking number of your own is not an option.

Do not treat "it came with the template" as permission to publish it, and do not silently rewrite a design the user liked — ask, then apply.

## Hard rules for agent-driven edits

These are the failures agents actually hit. Each one has cost a real set.

- **`PUT /v1/projects/{id}/panels` replaces the entire panel list.** Panels for every family are one list. When you add iPad panels to an iPhone project, send the union — existing iPhone panels plus the new iPad ones — or the iPhone tabs are deleted and the captures detach. Read the project, mutate locally, write everything back. If you only want to touch one family, do not call this endpoint with a partial list.
- **`expectedRevision` is mandatory.** Missing it is a `428 revision_required`; a stale one is a `409 revision_conflict`. Re-read and re-apply your edit; never retry a rejected body unchanged.
- **Preview warnings are in a header, not in the pixels.** `POST /v1/projects/{id}/panels/{position}/preview` returns a PNG and puts render metadata (including text/device collision warnings) in `X-Preview-Metadata` as URL-encoded JSON. Decode it and act on warnings; a preview that "looks fine" is not a validation pass.
- **Geometry in scene documents is normalized, not pixels.** Boxes, positions, radii and shadow blur are fractions of the canvas (`0..1`, some relative to the layer box). Advice that quotes pixel numbers for outline width or shadow blur is describing the rendered result, not the value you write. Scale by canvas size instead of copying pixels.
- **Fonts in `/v1/fonts` can be aliases.** A family name listed there may resolve to a different installed typeface. If brand typography matters, render a preview and check the letterforms before promising the user their font.
- **Localization copies text; it does not translate it.** Each store locale gets its own copy, captures and layout, but `fillFromMain` clones the source strings. Supply the translation yourself (or the user's), then check overflow. Never tell a user the API translated anything.
- **Panel positions are 1..n with no gaps, and a family tab holds at most 10 panels.** Re-numbering after a delete is the caller's job.

## Rules

- Never present a flattened AI image as the deliverable when an editable scene is available.
- Never fabricate store dimensions. If a size is not in the tool response, read the current spec from `https://appscreendesign.com/sizes/` instead of guessing.
- App Store portrait screenshots must be opaque. If the user's PNG has an alpha channel, flag it before upload.
- Do not add competitor logos, fake ratings, or store badges the app has not earned — those are App Store guideline 2.3.3 rejections.
- Report honestly what you could not do (missing capture, unsupported locale, export limit) instead of substituting a placeholder.
