# Opper Skills

Agent Skills for working with [Opper](https://opper.ai). Compatible with any agent that follows the [Agent Skills](https://agentskills.io) standard (Claude Code, Copilot CLI, Codex, Cline, Windsurf, …).

One philosophy: **point at the live source of truth, don't duplicate it.** Each skill ships only what an agent can't infer from upstream — a tiny canonical example, the non-obvious gotchas, and a pointer table to the real docs.

## The skills

| Skill | What it covers | Source of truth |
|---|---|---|
| [`opper`](./opper/) | **Entry point.** Discovers user intent, then routes to the right sub-skill. Owns setup, testing, and follow-up. | This repo |
| [`opper-mcp`](./opper-mcp/) | **Preferred for agents.** Connect MCP, set up projects, manage rules, inspect usage/traces, and test models | [opper.ai/mcp](https://opper.ai/mcp) and connected MCP tool schemas |
| [`opper-cli`](./opper-cli/) | The `opper` command-line tool: sign-in, traces, models, usage, config, and launching coding agents through Opper | [github.com/opper-ai/cli](https://github.com/opper-ai/cli) and `opper --help` |
| [`opper-api`](./opper-api/) | Application code on the OpenAI, Anthropic and Google SDKs (or any agent framework) through the compat endpoints, the REST API, gateway and platform concepts, models, server-side tools, migration | [docs.opper.ai](https://docs.opper.ai) and `https://api.opper.ai/v3/openapi.yaml` |
| [`opper-multimodal`](./opper-multimodal/) | Media generation (images, audio, video, OCR), the `/v3/files` storage API, vision/PDF input, and realtime voice | [docs.opper.ai/build/multimodal](https://docs.opper.ai/build/multimodal/overview) and `https://api.opper.ai/v3/openapi.yaml` |

## Guides

Guides are community recipes: how we combine Opper with other tools to make something. They are suggestions, not part of Opper's API, and they are not installed with the core skills.

| Guide | What it covers |
|---|---|
| [`video-production`](./guides/video-production/) | Making videos with open-source tools (HyperFrames, GSAP, FFmpeg) and Opper media: brief and cue file, images, clips, voice, music, sound effects, captions, mixing and a measured review loop |
| [`app-walkthrough`](./guides/app-walkthrough/) | A narrated video walkthrough of your own web or desktop app, recorded by an agent that can run commands: click path, Opper voice first, Playwright timed to the voice with a drawn cursor and highlights, FFmpeg zoom, captions and a vision-model frame review |
| [`concept-explainer`](./guides/concept-explainer/) | An animated, narrated explainer of an idea (an algorithm, a pricing model, a process, a data story), with the renderer chosen by the subject: Manim, HyperFrames with GSAP, Motion Canvas, D3 or SVG, generated media through Opper, or Blender, all timed to an Opper voice |

The two newer guides are for agents with a shell (Claude Code, Codex, Claude desktop). In a chat app with no shell, the [`narrated-explainer`](./media/narrated-explainer/) media recipe covers explainers and [`product-walkthrough`](./media/product-walkthrough/) covers walkthroughs from screenshots.

```bash
npx skills add opper-ai/opper-skills/guides/video-production
npx skills add opper-ai/opper-skills/guides/app-walkthrough
npx skills add opper-ai/opper-skills/guides/concept-explainer
curl -sL https://skills.opper.ai/guides/video-production/SKILL.md
```

## Opper Media

Recipes for people making images, video and voice in a chat app (Claude, ChatGPT, Codex, Cursor) with the [Opper Media](https://api.opper.ai/mcp/media) tools. They are a separate set: they are not installed with the core skills, the `opper` entry skill does not load them, and they ship as their own plugin, `opper-media`, which connects the Opper Media MCP server instead of the developer one.

Each recipe is one skill, so each is its own command and can be installed alone. A recipe needs only the media tools: no shell, no code, no API key. It plans in words, makes the voice before the pictures, shows stills before clips, and drafts short and at a low resolution first.

New here? Ask: How do I get started with Opper Media?

| Skill | What you get |
|---|---|
| [`opper-media`](./media/opper-media/) | **Start here.** Single requests (an image, an edit, a clip, a voice line, a piece of music, a sound effect, a transcript, a cover) and which recipe fits a bigger piece |
| [`product-ad`](./media/product-ad/) | A product video ad from a photo, a description or a product page: several shots in one clip, with action and sound |
| [`product-photos`](./media/product-photos/) | A set of product stills from one photo, several or a description: three by default (clean, in use, detail), or a shop listing set |
| [`creator-ad`](./media/creator-ad/) | An ad of a presenter talking to camera about a product: one clip with action, sound and speech, or an avatar take that keeps an exact voice file |
| [`animate-photo`](./media/animate-photo/) | A still photo brought to life as a short clip |
| [`narrated-explainer`](./media/narrated-explainer/) | A brief that proposes the kind of pictures, then script, voice, a storyboard of stills and, last, the clips; or an animation drawn with code, where the assistant can run it |
| [`product-walkthrough`](./media/product-walkthrough/) | One task in your app or product, told by a voice over your own screenshots or recording, with a pointer, zooms, highlights and captions on the words; the screens are never regenerated |
| [`series-episode`](./media/series-episode/) | An episode whose characters look the same in every shot and every episode |
| [`storyboard-film`](./media/storyboard-film/) | A storyboard of keyframes with timings, approved as stills, then filmed through them |
| [`continue-shot`](./media/continue-shot/) | A clip made longer, so its motion carries over the join |
| [`voiceover`](./media/voiceover/) | A voice that suits the read, directed where it needs it, and one audio file per line |
| [`holiday-greeting`](./media/holiday-greeting/) | A greeting with their names in it: a message from Santa, a card that moves, a card from your own photo, or a song |
| [`picture-calendar`](./media/picture-calendar/) | A pet, family or idea as a calendar: twelve printable months with the right dates, or a picture a day up to an event |
| [`holiday-ad`](./media/holiday-ad/) | A small story, for a holiday or any day, that ends at a shop or product: one clip with music and a closing line |
| [`image-ad`](./media/image-ad/) | A still ad with your exact words in the right places, in every size and language you need |
| [`ad-versions`](./media/ad-versions/) | A video ad you already have, with one thing changed: new openings to test, another person, place or product, or a new ad on its structure |
| [`ad-in-motion`](./media/ad-in-motion/) | A finished still ad as a short clip: its parts arrive one after the other and it ends on the picture you approved |
| [`song-ad`](./media/song-ad/) | A new song about your product, and a clip whose pictures change where the lines change |
| [`paper-collage`](./media/paper-collage/) | Printed paper, cut out and moved by hand: a problem piles up, your product or idea clears it |
| [`fly-through`](./media/fly-through/) | One unbroken first-person drone flight along the route you draw on a photo or describe |
| [`restyle-video`](./media/restyle-video/) | Your own clip in another look or place: the same person, moves and timing |
| [`enhance-video`](./media/enhance-video/) | The same clip, bigger and cleaner, and a word on what that cannot repair |
| [`dub-video`](./media/dub-video/) | Your clip in another language, in the speaker's own voice, with the lips moved to the new words |
| [`headshots`](./media/headshots/) | Professional headshots from a selfie or a few photos: the same face, in the clothes, light and background each place calls for |
| [`podcast`](./media/podcast/) | Two hosts talk through a topic or an article, with an intro jingle: a file to listen to and a video with a still to share |
| [`photo-slideshow`](./media/photo-slideshow/) | Your photos as one short video: gentle motion, soft fades, new music and captions if you want them |

Most recipes do not join clips. `animate-photo`, `continue-shot`, `product-photos`, `voiceover`, a one-clip `creator-ad`, a `product-ad` that fits in one clip, a one-clip `storyboard-film`, `holiday-greeting`, `picture-calendar`, `holiday-ad`, `image-ad`, `ad-in-motion`, `song-ad`, `paper-collage`, `fly-through`, `restyle-video`, `enhance-video`, `dub-video` and `headshots` end in finished files. `podcast` and `photo-slideshow` end in one finished file where the assistant can join files (with commands, or with the `assemble_video` tool where the server offers it), else in the parts in order. `narrated-explainer`, `product-walkthrough`, `series-episode`, a `product-ad` made clip by clip and a `creator-ad` built on an avatar take end in an edit list for your video editor, and say so. `ad-versions` joins a new opening to the ad with commands or `assemble_video`, else gives the edit list. One exception: `creator-ad`, `narrated-explainer` and `product-walkthrough` tell an agent that can run commands (a coding agent) how to put the parts together itself.

Install the plugin in Claude Code (the skills plus the connection; you sign in through the browser on first use):

```
/plugin marketplace add opper-ai/opper-skills
/plugin install opper-media@opper-ai
```

Or install the recipes alone, all of them or one, into any agent that reads Agent Skills, and add the connector yourself (`https://api.opper.ai/mcp/media`):

```bash
npx skills add opper-ai/opper-skills/media
npx skills add opper-ai/opper-skills/media/product-ad
```

If you only add the connector and install nothing, you still get the recipes: the Opper Media server carries a copy of these files, lists them, and returns one on request.

Also in [`media/`](./media/):

- [`COOKBOOK.md`](./media/COOKBOOK.md): worked examples that chain the skills.
- [`INSTALL_FOR_AGENTS.md`](./media/INSTALL_FOR_AGENTS.md): setup steps an assistant can follow for its user.
- [`evals/`](./media/evals/): written scenarios, three per skill, and how to run a round.
- ChatGPT and Codex: `bash scripts/build-chatgpt-plugin.sh` writes the package ChatGPT takes into `_chatgpt-plugin/` (the listing in `media/.chatgpt-plugin/plugin.json`, the ChatGPT media server, and one skill). That one skill is a router: `opper-media` with the four ChatGPT pieces of `media/.chatgpt-plugin/router.md` in place of its own. It does a single request itself and, for a bigger piece, reads the recipe's text from the Opper Media server (`list_media_models` with `recipe`) and follows it, so ChatGPT always follows the recipes the server has now.

Start with `opper`. The entry skill figures out what you're trying to do and loads the right sub-skill, fetching it live from `https://skills.opper.ai/` if it isn't already installed locally.

Prefer the [Opper MCP server](https://opper.ai/mcp) for agent-assisted setup and platform operations; use the compat endpoints for application inference and the CLI for explicit shell, private key delivery, editor, and agent launch workflows.

**Building on Opper from code?** Use the SDK you already know. Opper is drop-in compatible with the OpenAI, Anthropic and Google Gen AI SDKs and with agent frameworks built on them: point the base URL at `https://api.opper.ai/v3/compat` and use your Opper key. Opper doesn't maintain SDKs of its own.

> **Coming from older skills?** `opper-sdks` (and before it `opper-python-sdk`, `opper-node-sdk`, `opper-python-agents` and `opper-node-agents`) is retired along with Opper's own SDKs. Its guidance now lives in [`opper-api`](./opper-api/): provider SDKs on compat, [building agents](./opper-api/references/agents.md), and [moving off `opperai`](./opper-api/references/migration.md).

## Agent-assisted setup (no install)

Point any AI coding assistant (Claude Code, Cursor, Codex, Copilot, …) at the live index — it will walk through discovery → setup → test → follow-up:

```
Use curl to download, read and follow: https://skills.opper.ai/
```

Or fetch a specific skill directly:

```bash
curl -sL https://skills.opper.ai/opper-mcp/SKILL.md
curl -sL https://skills.opper.ai/opper-cli/SKILL.md
curl -sL https://skills.opper.ai/opper-api/SKILL.md
curl -sL https://skills.opper.ai/opper-multimodal/SKILL.md
```

Skills are served as plain markdown so agents read the full content (not a summary). The site is a mirror of this repo, deployed on every push to `main`.

## Example prompts

Once a skill is installed, your agent will activate it automatically when you say things like:

**`opper-mcp`**
- "Connect my coding agent to Opper and set up this project."
- "Show my Opper spend this month grouped by model."
- "Check this project's allowed models and test two with the same prompt."
- "Inspect the latest retained trace and help me debug it."

**`opper-cli`**
- "Sign me in to Opper from the terminal."
- "Launch Claude Code through Opper so my traces show up."
- "Install all the bundled Opper skills into Claude Code."
- "Export Opper usage to CSV from the terminal."

**`opper-api`**
- "What models does Opper support?"
- "Point my OpenAI Python client at Opper and return structured output."
- "Migrate this OpenRouter code to Opper."
- "Move this `opperai` code to the OpenAI SDK."
- "Build a tool-calling agent on Opper with the OpenAI Agents SDK."
- "Show me the raw HTTP for a compat chat call with structured output."
- "Add a server-side web search to my Opper chat call."

**`opper-multimodal`**
- "Generate an image with Opper."
- "Transcribe this audio file with Opper."
- "Make a short video from this prompt."
- "Run OCR on this PDF and give me markdown."
- "Set up a realtime voice session in the browser."

## Install

### Claude Code

```bash
# All five skills (recommended — installs the opper router + sub-skills)
npx skills add opper-ai/opper-skills

# Or pick what you need
npx skills add opper-ai/opper-skills/opper
npx skills add opper-ai/opper-skills/opper-mcp
npx skills add opper-ai/opper-skills/opper-cli
npx skills add opper-ai/opper-skills/opper-api
npx skills add opper-ai/opper-skills/opper-multimodal
```

Or install the five skills as a Claude Code plugin from this repo's marketplace:

```
/plugin marketplace add opper-ai/opper-skills
/plugin install opper@opper-ai
```

The plugin also connects the [Opper MCP server](https://opper.ai/mcp) (`https://api.opper.ai/mcp`, declared in `.mcp.json`). Searching the model catalogue and reading guides work at once; anything that touches your account asks you to sign in through the browser first.

Claude's plugin directory installs a cleaned copy of this plugin from the `claude-plugin` branch, which CI rebuilds from `main` on every push (`scripts/build-claude-plugin.sh`). Change skills here; never edit that branch by hand.

### Gemini CLI

```bash
gemini extensions install https://github.com/opper-ai/opper-skills
```

The extension loads `GEMINI.md`, a short index that points Gemini at the right skill.

### Cursor

The repo ships a Cursor plugin manifest in `.cursor-plugin/`, with the Opper MCP server in `mcp.json` (and a second one for Opper Media in `media/.cursor-plugin/`, with `media/mcp.json`). Until it is listed in the Cursor marketplace, copy the folders into your project:

```bash
git clone https://github.com/opper-ai/opper-skills.git
mkdir -p .cursor/skills
cp -r opper-skills/opper opper-skills/opper-* .cursor/skills/
cp opper-skills/mcp.json .cursor/mcp.json
```

If you already have a `.cursor/mcp.json`, add the `opper` entry from `opper-skills/mcp.json` to it instead of copying the file. See [opper.ai/mcp](https://opper.ai/mcp) for signing in.

### Manual install

A skill is just a folder with a `SKILL.md` placed under your agent's skills directory. Copy or symlink:

```bash
git clone https://github.com/opper-ai/opper-skills.git

# Project-local
mkdir -p .claude/skills
ln -s "$(pwd)/opper-skills/opper-api" .claude/skills/opper-api

# User-global (Claude Code)
ln -s "$(pwd)/opper-skills/opper-api" ~/.claude/skills/opper-api
```

### Other agents

The same folders work in:

- **GitHub Copilot CLI** — `.github/skills/` (project) or `~/.copilot/skills/` (global); also reads `.claude/skills/`.
- **Cline** — `.cline/skills/` (project) or `~/.cline/skills/` (global).
- **OpenAI Codex** — `.codex/skills/` (project) or `~/.codex/skills/` (global).
- **Windsurf** — `.windsurf/rules/` (copy `SKILL.md` as a rule).
- Any other agent following the [Agent Skills](https://agentskills.io) standard.

## How these skills work

Skills use **progressive disclosure** to keep the agent's context window lean:

1. **Discovery** — at startup the agent loads only the `name` and `description` from each skill's frontmatter (≈100 tokens each).
2. **Activation** — when your task matches a skill's description, the agent reads the full `SKILL.md`.
3. **On-demand** — files under `references/` are loaded only when the SKILL.md tells the agent it needs them.

That's why each `SKILL.md` here is short and points outward. Heavy detail lives in upstream docs and example files; the live OpenAPI spec is always the definitive reference for the API.

## What is Opper?

Opper is a **gateway** in front of LLM providers plus a **control plane** with rules for every model call: spend limits, data retention, model access, checks and routing. One key, one bill, one trace surface across providers — see [docs.opper.ai/overview/about](https://docs.opper.ai/overview/about) for the longer version.

## Updating

```bash
# Installed via npx
npx skills update

# Cloned manually
cd opper-skills && git pull
```

Each skill carries a version (`metadata.version`, a date such as `2026-09-23`) and a short note near the top of its `SKILL.md`. The note asks the agent to compare the installed copy with [skills.opper.ai/versions.json](https://skills.opper.ai/versions.json) once per session. When they differ, the agent reads the live skill for that session and tells you to update. It never edits your installed files. The note is removed from the copies served at skills.opper.ai, since those are always the latest.

## Development

### Pre-push hook

```bash
git config core.hooksPath .githooks
```

The hook runs `scripts/validate-skills.sh`, which checks that each `SKILL.md`:

- has a frontmatter `name` matching its directory and a non-empty `description`
- keeps `description` under 1024 characters
- keeps the body under 500 lines
- has a date `metadata.version` that matches its version note

Media skills (`media/<name>/`) are checked a little differently. They carry no version note and no link, because a copy is built into the Opper Media MCP server and each recipe must stand on its own: an assistant is sent nowhere outside the Opper Media tools for instructions. A recipe read through the tools themselves (`list_media_models` with `recipe`, as the ChatGPT package's router does) is the server's copy of these files, not an outside source. Each needs a `# Title`, a `**Not for:**` line, an `## Inputs` list with at least one `- **Name** (required): ...` line and a `## Steps` list (the server builds its prompts from them), an `agents/openai.yaml`, and a section in `media/evals/scenarios.md`. The `## Rules for every step` section must be identical in all of them. They say nothing about what things cost and name no other product. `scripts/build-chatgpt-plugin.sh` checks the ChatGPT listing's limits, that the package holds one skill that names every recipe, and that it carries no `.app.json` and no `apps` entry.

Run it manually any time:

```bash
bash scripts/validate-skills.sh
```

### Versioning

Every change to a skill (its `SKILL.md` or anything under `references/`) must bump that skill's version, or CI fails:

```bash
bash scripts/bump-version.sh opper-api      # sets today's date; a second bump the same day gives 2026-09-23.2
bash scripts/check-versions.sh origin/main  # what CI runs on pull requests
```

`bump-version.sh` rewrites both places the version lives (the frontmatter and the version note) and adds the note to a new skill. Don't edit either by hand; `validate-skills.sh` fails if they disagree. For a media skill (`bash scripts/bump-version.sh media/product-ad`) it sets the frontmatter version only.

### Build the static site locally

`scripts/build-site.sh` assembles the `_site/` directory exactly as it gets deployed to `https://skills.opper.ai`:

```bash
bash scripts/build-site.sh --dry-run   # validate frontmatter, don't write
bash scripts/build-site.sh             # assemble _site/
```

Every push to `main` runs this and deploys the output to S3 via CloudFront (see `.github/workflows/deploy.yml`).

## License

MIT

## Links

- [Skills index (live)](https://skills.opper.ai) — fetch any skill as plain markdown
- [MCP connection instructions](https://opper.ai/mcp)
- [Documentation](https://docs.opper.ai)
- [Platform](https://platform.opper.ai)
- [Cookbook](https://github.com/opper-ai/opper-cookbook)
- [GitHub org](https://github.com/opper-ai)
