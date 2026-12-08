# AppScreenDesign MCP

[![AppScreenDesign MCP connector](https://glama.ai/mcp/connectors/com.appscreendesign/studio/badges/score.svg)](https://glama.ai/mcp/connectors/com.appscreendesign/studio)
[![AppScreenDesign is approved on SaaSHub](https://cdn-b.saashub.com/img/badges/approved-color.png?v=1)](https://www.saashub.com/appscreendesign)

Remote MCP server for **[AppScreenDesign](https://appscreendesign.com)** — a 3D App Store and Google
Play screenshot studio. The server lets an AI agent create a project, pick a template, edit panels,
upload assets, preview the result, and render final store exports — on the same project you can open
in the browser afterwards.

- **Endpoint:** `https://appscreendesign.com/mcp`
- **Transport:** Streamable HTTP
- **Auth:** OAuth 2.1 + PKCE (S256), scopes approved at connect time
- **Hosted by:** Keymaker Technologies LLC. No binary to install; the server runs with the product.

## Connect

### Claude Code

```bash
claude mcp add --transport http appscreendesign https://appscreendesign.com/mcp
```

### Claude Code plugin (adds the screenshot skill)

```bash
/plugin marketplace add keymaker-technologies/appscreendesign-mcp
/plugin install appscreendesign@appscreendesign
```

The plugin bundles the connector plus [`app-store-screenshots`](plugins/appscreendesign/skills/app-store-screenshots/SKILL.md),
which carries the workflow rules and the failure modes agents actually hit — panel writes that replace
another device tab, draft-preview warnings, template sample copy that must be reviewed with the user
before it ships.

### Cursor / other OAuth-capable clients

Add a remote MCP server with the URL `https://appscreendesign.com/mcp` and complete the browser
authorization flow. Example configuration: [`examples/cursor.json`](examples/cursor.json).

### API-key route (local REST or CLI agents)

Remote MCP uses OAuth. Scoped API keys remain available for local scripts and REST clients where a
browser flow is impractical. The official agent skill bundle ships a `SKILL.md` with the same
workflow:

- <https://appscreendesign.com/downloads/appscreendesign-agent/SKILL.md>
- <https://appscreendesign.com/downloads/appscreendesign-agent.zip>

## Scene authoring, not a caption bridge

Some screenshot tools expose MCP for uploads and captions only. Here the agent edits the design document itself:

| What the agent changes | Tool |
|---|---|
| Any layer: position, size, rotation, opacity, colour, type-specific props | `set_layer` |
| Bulk geometry across several layers | `transform_layers` |
| Background: solid, gradient, image, or stacked 3D background layers | `set_background`, `set_background_layers` |
| 3D studio: camera, device pose, lighting, floor, shadows | `set_studio` |
| Character-range text formatting inside one caption | `format_text_range` |
| Panoramic carousels: connect panels, span one image across a seam | `connect_panels`, shared-image writes |
| Compare candidate compositions before committing | `compare_templates`, `get_candidates`, `preview_candidates` |

Every scene write carries `expectedRevision`, so an agent cannot overwrite a newer browser edit.

## What the action surface covers

| Capability | Detail |
|---|---|
| Access & discovery | `get_access` reports the scopes and projects the token or session can touch; template listing feeds the next step |
| Project work | Create or open a project, then read and edit panels |
| Assets | `prepare_upload` for clients that can send binary HTTP uploads; `upload_asset` for host attachment references, whose persisted key is bound with `assign_asset_slot` |
| Localization | Per-locale copy, captures and layout overrides across the store locale set |
| Preview | `preview_panel` for rendered panel previews before anything is exported |
| Validation | `get_project` returns missing inputs and revisions so an agent can reconcile without guessing |
| Export | Final store PNG/ZIP renders in the target store families |

Every response carries stable IDs and revision numbers. Agents are expected to reread a project
after editing rather than assuming their local copy is current.

## A loop that works

1. **Inspect** — read access, list templates, open the project.
2. **Edit** — set panel copy, bind assets, adjust per-locale overrides.
3. **Preview** — render panels, resolve missing images and copy.
4. **Export** — produce the store set, then open the same project in the browser to approve it.

Agents are good at repetitive first passes and 50-locale fills. A human still looks at the result
before it goes to a store listing.

## Pricing

The MCP server itself adds **$0 markup on AI tokens** — you pay your own model provider. Calling the
server is available on the free plan for testing; watermark-free exports, the full action surface and
the 1,000 renders/month quota need Pro ($69/year). See [pricing](https://appscreendesign.com/pricing/).

## Registry

This repository carries the MCP registry manifest at [`server.json`](server.json). Server name:
`com.appscreendesign/studio` — the canonical entry, published into the `com.appscreendesign` DNS namespace
with `mcp-publisher login dns --domain appscreendesign.com`. The earlier
`io.github.keymaker-technologies/appscreendesign` entry pointed at the same endpoint and was retired as a
duplicate.

## License

The documentation and configuration samples in this repository are MIT licensed. AppScreenDesign
itself is a commercial product; the MCP server is a hosted service, not redistributable code.

## Links

- Product: <https://appscreendesign.com>
- MCP guide: <https://appscreendesign.com/app-store-screenshot-mcp/>
- Free tools (size checker, alpha remover, Play banner maker): <https://appscreendesign.com/tools/>
- LLM reference: <https://appscreendesign.com/llms-full.txt>
