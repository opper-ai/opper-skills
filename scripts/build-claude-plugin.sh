#!/usr/bin/env bash
#
# Build the copy of the Opper plugin that Claude's plugin directory installs.
#
# The directory accepts only Markdown, text, JSON, YAML and a few image types
# from organizations it has not verified, and only plain skill frontmatter.
# This repo also holds scripts, git hooks, an SVG logo, the Cursor and Gemini
# manifests and frontmatter keys (metadata, category, parent) that the other
# installers rely on, so the directory refused it as it stands. This script
# writes a clean plugin into a folder; .github/workflows/claude-plugin.yml
# pushes that folder to the claude-plugin branch on every push to main, and the
# directory tracks that branch. Never edit the claude-plugin branch by hand.
#
# The directory's Dec 2026 checks also refuse, from an unverified organization,
# a skill that reads a credential from the user's machine and any file named
# AGENTS.md or CLAUDE.md (in any case), and warn about text that downloads and
# runs code. So the copy, and only the copy:
#   - writes YOUR_OPPER_API_KEY / YOUR_OPPER_WEBHOOK_SECRET where the skills
#     read them from the environment ($OPPER_API_KEY, os.environ[...],
#     process.env...), the directory's own advice for documentation, with a
#     note under each affected skill's title;
#   - ships references/agents.md as references/agent-frameworks.md;
#   - drops the router's live fetch of its sub-skills (they ship in this
#     plugin), its `npx skills add` line, the URL columns of its sub-skill
#     index and its pointer to a guide this plugin doesn't ship.
#
# Its content policy also bans, from anyone, skills that generate media
# (images, video, speech, music, cloned voices), and bounces a plugin that
# starts another agent on a model address it gives (`opper launch`). So the
# copy leaves out opper-multimodal and the CLI's image, video and launch
# commands, and drops or rewrites every line that points at them
# (content_policy below). Everywhere else these stay as they are.
#
# plugin.json has no version, on purpose: with one, Claude Code keeps users on
# their cached copy until the string changes; without, every new commit of the
# branch reaches them. The directory only warns about it.
#
# What goes in:
#   .claude-plugin/plugin.json  this repo's, with skills under ./skills/ and the icon
#   .claude-plugin/icon.png     assets/opper-icon.png
#   skills/<name>/SKILL.md      each skill plugin.json lists, frontmatter cut to
#                               name + description, version-check block removed
#   skills/<name>/references/   the skill's reference Markdown
#   .mcp.json, LICENSE, README.md
#
# Deliberately dumb, like build-site.sh: no eval, no executing repo content,
# only cp/find/awk/jq.
#
# Usage:
#   scripts/build-claude-plugin.sh             # build into ./_claude-plugin
#   scripts/build-claude-plugin.sh <out-dir>   # build into <out-dir>
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

OUT="${1:-_claude-plugin}"
MANIFEST=".claude-plugin/plugin.json"
ICON="assets/opper-icon.png"
# Skills the Claude copy leaves out (the content policy above).
SKIP_SKILLS=" opper-multimodal "

for f in "$MANIFEST" .mcp.json LICENSE "$ICON"; do
  [[ -f "$f" ]] || { echo "FATAL: $f not found." >&2; exit 1; }
done

rm -rf "$OUT"
mkdir -p "$OUT/.claude-plugin" "$OUT/skills"

# Frontmatter: keep name: and description: (with their indented continuation
# lines), drop every other key. Body: drop the local-only version-check block,
# as build-site.sh does for skills.opper.ai; the directory ships updates itself.
clean_skill() {
  awk '
    NR == 1 && /^---$/ { fm = 1; print; next }
    fm && /^---$/ { fm = 0; body = 1; print; next }
    fm {
      if ($0 ~ /^[A-Za-z_][A-Za-z0-9_-]*:/) { keep = ($0 ~ /^(name|description):/) }
      if (keep) print
      next
    }
    /^<!-- version-check/ { skipping = 1; next }
    skipping { if ($0 ~ /^<!-- \/version-check -->/) { skipping = 0; drop_blank = 1 } next }
    drop_blank && $0 == "" { drop_blank = 0; next }
    { drop_blank = 0; print }
  ' "$1"
}

SKILLS=()
while IFS= read -r path; do
  [[ "$SKIP_SKILLS" == *" ${path##*/} "* ]] && continue
  SKILLS+=("${path#./}")
done < <(jq -r '.skills[]' "$MANIFEST")
[[ ${#SKILLS[@]} -gt 0 ]] || { echo "FATAL: $MANIFEST lists no skills." >&2; exit 1; }

for dir in "${SKILLS[@]}"; do
  src="$dir/SKILL.md"
  [[ -f "$src" ]] || { echo "FATAL: $src not found." >&2; exit 1; }
  name="$(basename "$dir")"
  mkdir -p "$OUT/skills/$name"
  clean_skill "$src" > "$OUT/skills/$name/SKILL.md"
  if [[ -d "$dir/references" ]]; then
    mkdir -p "$OUT/skills/$name/references"
    find "$dir/references" -type f -name '*.md' -exec cp {} "$OUT/skills/$name/references/" \;
  fi
done

# The directory refuses a file named AGENTS.md in any case; the links to it are
# rewritten below.
find "$OUT/skills" -path '*/references/agents.md' | while IFS= read -r f; do
  mv "$f" "${f%/agents.md}/agent-frameworks.md"
done

# Credential reads become the placeholder, the router stops fetching its
# sub-skills and installing the repo, and links follow the rename above.
# Literal replacements (index, not regex), so the same in every awk. A block
# the build drops must be a code fence right under its heading, closed, and an
# index row must have four cells; otherwise this fails rather than drop the
# rest of the file.
directory_safe() {
  awk '
    function swap(s, from, to,    out, i) {
      out = ""
      while ((i = index(s, from)) > 0) {
        out = out substr(s, 1, i - 1) to
        s = substr(s, i + length(from))
      }
      return out s
    }
    /^test -n "\$OPPER_API_KEY"/ { drop_blank = 1; next }
    /^\*\*Sub-skill fetch/ { skip_block = 1; fences = 0; next }
    /^If the skill is already installed locally/ { drop_blank = 1; next }
    /^Install everything locally:/ { skip_block = 1; fences = 0; next }
    skip_block {
      if (!fences && $0 != "" && $0 !~ /^```/) { bad_block = FNR; exit 1 }
      if ($0 ~ /^```/ && ++fences == 2) { skip_block = 0; drop_blank = 1 }
      next
    }
    /^\| Skill \| Primary URL \| Fallback/ { print "| Skill | When to load |"; index_table = 1; next }
    index_table && /^\|---/ { print "|---|---|"; next }
    index_table && /^\|/ {
      if (split($0, cell, "[|]") != 6) { bad_row = FNR; exit 1 }
      print "|" cell[2] "|" cell[5] "|"; next
    }
    { index_table = 0 }
    /^\|.*skills[.]opper[.]ai\/guides\// { next }
    drop_blank && $0 == "" { drop_blank = 0; next }
    {
      drop_blank = 0
      s = $0
      s = swap(s, "{os.environ[\047OPPER_API_KEY\047]}", "YOUR_OPPER_API_KEY")
      s = swap(s, "os.environ[\"OPPER_API_KEY\"]", "\"YOUR_OPPER_API_KEY\"")
      s = swap(s, "os.environ[\047OPPER_API_KEY\047]", "\"YOUR_OPPER_API_KEY\"")
      s = swap(s, "process.env.OPPER_API_KEY", "\"YOUR_OPPER_API_KEY\"")
      s = swap(s, "${OPPER_API_KEY}", "YOUR_OPPER_API_KEY")
      s = swap(s, "$OPPER_API_KEY", "YOUR_OPPER_API_KEY")
      s = swap(s, "os.environ[\"OPPER_WEBHOOK_SECRET\"]", "\"YOUR_OPPER_WEBHOOK_SECRET\"")
      s = swap(s, "process.env.OPPER_WEBHOOK_SECRET!", "\"YOUR_OPPER_WEBHOOK_SECRET\"")
      s = swap(s, "process.env.OPPER_WEBHOOK_SECRET", "\"YOUR_OPPER_WEBHOOK_SECRET\"")
      s = swap(s, "Fetch the chosen sub-skill verbatim and follow it.", "Load the chosen sub-skill and follow it; the sub-skills ship in this plugin.")
      s = swap(s, "references/agents.md", "references/agent-frameworks.md")
      s = swap(s, "[agents.md]", "[agent-frameworks.md]")
      s = swap(s, "](agents.md", "](agent-frameworks.md")
      s = swap(s, "](./agents.md", "](./agent-frameworks.md")
      print s
    }
    END {
      if (bad_block) { print "line " bad_block ": a block the build drops does not start with a code fence" > "/dev/stderr"; exit 1 }
      if (bad_row) { print "line " bad_row ": a sub-skill index row without four cells" > "/dev/stderr"; exit 1 }
      if (skip_block) { print "a block the build drops has no closing fence" > "/dev/stderr"; exit 1 }
    }
  ' "$1"
}

# The content policy: the sections on media and on launching agents go, so
# does every line that points at opper-multimodal or `opper launch` or names
# the CLI's image/video commands, and the lines worth keeping are rewritten
# first. Literal text, so a skill edit can make a line slip through; the
# check further down then fails the build.
content_policy() {
  awk '
    function swap(s, from, to,    out, i) {
      out = ""
      while ((i = index(s, from)) > 0) {
        out = out substr(s, 1, i - 1) to
        s = substr(s, i + length(from))
      }
      return out s
    }
    BEGIN {
      ndrop = split("| `image generate <prompt>` |\n| `video generate <prompt>` |\n| `agents list` / `launch <agent>` |\n| Multimodality concepts (docs) |\n- **Media generation** — dedicated endpoints\n- Multimodality (images, audio, video) and realtime voice\n  agents (Claude Code, OpenCode, Codex, Hermes, Pi) with their inference\n| Coding assistant integrations |\n| `editors list/opencode/continue` |\n| Realtime quickstart |", drop, "\n")
    }
    /^## Media generation, files & realtime/ || /^## Launching agents through Opper/ || /^## Coding assistant integrations/ { section = 1; next }
    section && /^## / { section = 0 }
    section { next }
    drop_blank && $0 == "" { drop_blank = 0; next }
    {
      drop_blank = 0
      s = $0
      # opper (router)
      s = swap(s, "explicit CLI and shell workflows or launching coding agents through Opper;", "explicit CLI and shell workflows;")
      s = swap(s, "raw HTTP, and platform concepts;", "raw HTTP, and platform concepts.")
      s = swap(s, "  or opper-multimodal for media, files, and realtime voice. Own setup", "  Own setup")
      s = swap(s, " Example: *\"Are you building a text/chat feature, or generating media (image / audio / video)?\"*", "")
      s = swap(s, "| User explicitly wants CLI/shell workflows or to route their coding agent\047s own inference through Opper | (any lane) | **CLI** (`opper login`, `opper launch`) |", "| User explicitly wants CLI/shell workflows | (any lane) | **CLI** (`opper login`) |")
      s = swap(s, ", models, `opper launch` |", ", models |")
      s = swap(s, ", private file delivery, editor configuration, and `opper launch`.", " and private file delivery.")
      s = swap(s, " You can mix surfaces in one app — e.g. compat chat for the conversation, a media endpoint for an image, realtime for voice.", "")
      s = swap(s, "Model access covers every model type (text, embeddings, image, speech, transcription, video, OCR, realtime, rerank); spend limits also cover image, speech and video generation; checks", "Model access covers every model type; checks")
      # opper-api
      s = swap(s, " For media generation (images, audio, video,", "")
      s = swap(s, "  OCR), files, and realtime voice, use `opper-multimodal`. For endpoint", "  For endpoint")
      s = swap(s, "see the `opper-multimodal` skill, and ", "see ")
      s = swap(s, " The modality endpoints below also have scoped discovery lists.", "")
      s = swap(s, "Filter by capability and type: ", "Filter by capability: ")
      s = swap(s, ", `?type=image|tts|stt|video`", "")
      s = swap(s, "## Structured output, media, and more", "## Structured output and more")
      s = swap(s, "| The full endpoint map (media, realtime, roundtable) |", "| The full endpoint map (roundtable) |")
      s = swap(s, "| Media, realtime, roundtable endpoints |", "| Roundtable endpoint |")
      s = swap(s, "Same signing, retries and URL rules as media webhooks: https://docs.opper.ai/build/multimodal/webhooks", "Webhooks are signed and retried: https://docs.opper.ai/build/multimodal/webhooks")
      # opper-cli
      s = swap(s, " generating images and video,", "")
      s = swap(s, "installing bundled skills, configuring AI code editors, and launching coding", "and installing bundled skills.")
      s = swap(s, "  routed through Opper. Use this skill", "  Use this skill")
      s = swap(s, "`@opperai/cli`, `opper launch`, or", "`@opperai/cli`, or")
      s = swap(s, "shell commands, editor configuration, private local key", "shell commands or private local key")
      s = swap(s, "delivery, or agent launch workflows.", "delivery.")
      s = swap(s, "It also **launches coding agents** (Claude Code, OpenCode, Codex, Hermes, Pi) with their model traffic routed through Opper, **installs bundled skills**, and **wires AI code editors** to Opper.", "It also **installs bundled skills**.")
      s = swap(s, "(Account · Agents · Skills · Opper)", "(Account · Skills · Opper)")
      s = swap(s, "| Install, agents matrix, releases, license |", "| Install, releases, license |")
      s = swap(s, " Connecting MCP provides Opper tools; `opper launch` routes the agent\047s own inference through Opper.", "")
      # opper-mcp
      s = swap(s, "  for explicit CLI or shell workflows and launching an agent\047s own inference", "  for explicit CLI or shell workflows; use opper-api for application")
      s = swap(s, "  through Opper; use opper-api for application integration.", "  integration.")
      s = swap(s, "For streaming, advanced tool calling, multimodal generation, or realtime, load `opper-api` or `opper-multimodal` and use their actual application integration path.", "For streaming or advanced tool calling, load `opper-api` and use its actual application integration path.")
      dropped = index(s, "opper-multimodal") || index(s, "opper launch")
      for (i = 1; i <= ndrop && !dropped; i++) dropped = index(s, drop[i])
      if (dropped) { if (s !~ /^\|/) drop_blank = 1; next }
      print s
    }
    END { if (section) { print "a section the build drops runs to the end of the file" > "/dev/stderr"; exit 1 } }
  ' "$1"
}

# Under the title of each skill whose files use a placeholder.
KEY_NOTE='> Values such as `YOUR_OPPER_API_KEY` in these examples stand for the user'"'"'s own Opper credentials. In application code, load them from the app'"'"'s configuration or secret store; never write them into source code.'
add_key_note() {
  awk -v note="$KEY_NOTE" '
    NR == 1 && /^---$/ { fm = 1; print; next }
    fm && /^---$/ { fm = 0; print; next }
    !fm && !done && /^# / { print; print ""; print note; done = 1; next }
    { print }
  ' "$1"
}

while IFS= read -r -d '' f; do
  directory_safe "$f" > "$f.tmp" || { echo "FATAL: $f: the rewrite above failed." >&2; exit 1; }
  mv "$f.tmp" "$f"
  content_policy "$f" > "$f.tmp" || { echo "FATAL: $f: the rewrite above failed." >&2; exit 1; }
  mv "$f.tmp" "$f"
done < <(find "$OUT/skills" -type f -name '*.md' -print0)

for f in "$OUT"/skills/*/SKILL.md; do
  if grep -rq 'YOUR_OPPER_' "$(dirname "$f")"; then
    add_key_note "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  fi
done

jq '
  .skills = [$ARGS.positional[] | "./skills/" + .]
  | .icon = "./.claude-plugin/icon.png"
  | del(.version)
  | .description |= (sub(", the opper CLI, application code"; ", the opper CLI and application code") | sub(", and media, files and realtime voice\\."; "."))
  | .keywords -= ["multimodal"]
' "$MANIFEST" --args "${SKILLS[@]##*/}" > "$OUT/.claude-plugin/plugin.json"
cp .mcp.json "$OUT/.mcp.json"
cp LICENSE "$OUT/LICENSE"
cp "$ICON" "$OUT/.claude-plugin/icon.png"

skill_list="$(printf '`%s`, ' "${SKILLS[@]##*/}")"
{
  echo "# Opper plugin for Claude"
  echo
  echo "Agent Skills for building on [Opper](https://opper.ai), the EU-hosted AI gateway, plus the Opper MCP server (\`https://api.opper.ai/mcp\`)."
  echo
  echo "- Skills: ${skill_list%, }. Start with \`opper\`."
  echo "- MCP server: search the model catalogue without an account; everything that touches your account asks you to sign in through the browser first."
  echo
  echo "This branch is generated from [opper-ai/opper-skills](https://github.com/opper-ai/opper-skills) by \`scripts/build-claude-plugin.sh\` on every push to \`main\`. Change the skills there, not here."
  echo
  echo "Docs: https://docs.opper.ai · MCP setup: https://opper.ai/mcp · Support: https://opper.ai/contact"
} > "$OUT/README.md"

# What the directory accepts from an unverified organization: Markdown, JSON,
# the license and PNG images, UTF-8 with no NUL bytes, nothing starting with #!,
# and SKILL.md frontmatter with only name and description.
fail=0
while IFS= read -r -d '' f; do
  case "$f" in
    *.md|*.json|*.png|*/LICENSE) ;;
    *) echo "FATAL: $f is not an allowed file type." >&2; fail=1; continue ;;
  esac
  case "$f" in
    *.png) continue ;;
  esac
  if [[ "$(head -c 2 "$f")" == "#!" ]]; then
    echo "FATAL: $f starts with #!." >&2; fail=1
  fi
  if tr -d '\000' < "$f" | cmp -s - "$f"; then :; else
    echo "FATAL: $f contains NUL bytes." >&2; fail=1
  fi
done < <(find "$OUT" -type f -print0)

for f in "$OUT"/skills/*/SKILL.md; do
  extra="$(awk '
    NR == 1 && /^---$/ { fm = 1; next }
    fm && /^---$/ { exit }
    fm && /^[A-Za-z_][A-Za-z0-9_-]*:/ && !/^(name|description):/ { print }
  ' "$f")"
  if [[ -n "$extra" ]]; then
    echo "FATAL: $f keeps frontmatter keys other than name and description: $extra" >&2; fail=1
  fi
  if grep -q 'version-check' "$f"; then
    echo "FATAL: $f still has a version-check block." >&2; fail=1
  fi
done

# The checks directory_safe exists for. If one fails, a skill changed the text
# it matches: update directory_safe, not the check.
while IFS= read -r -d '' f; do
  case "$(basename "$f" | tr '[:upper:]' '[:lower:]')" in
    agents.md|claude.md|claude.local.md)
      echo "FATAL: $f has a name the directory refuses." >&2; fail=1 ;;
  esac
  # No environment reads of any kind, and no $NAME ending in KEY, SECRET or
  # TOKEN. Placeholders and a bare `NAME` in backticks are fine.
  reads="$(awk '
    { line = $0; gsub(/YOUR_[A-Z0-9_]+|`[A-Z0-9_]+`/, "", line) }
    line ~ /os[.]environ|getenv[(]|process[.]env|Deno[.]env|env::var|import[.]meta[.]env|ENV[[]|[$]env:/ ||
    line ~ /[$][{]?[A-Z0-9_]*(KEY|SECRET|TOKEN)/ { print "  " FNR ": " $0 }
  ' "$f")"
  if [[ -n "$reads" ]]; then
    echo "FATAL: $f still reads a credential from the environment:" >&2
    echo "$reads" >&2; fail=1
  fi
  if grep -nE 'curl[^`]*skills\.opper\.ai|raw\.githubusercontent\.com/opper-ai/opper-skills|skills\.opper\.ai/guides/|npx skills add' "$f" >&2; then
    echo "FATAL: $f still fetches skills, points at an unshipped guide or installs the repo (lines above)." >&2; fail=1
  fi
  if grep -nE 'references/agents\.md|\]\((\./)?agents\.md|\[agents\.md\]' "$f" >&2; then
    echo "FATAL: $f links to agents.md, which ships as agent-frameworks.md (lines above)." >&2; fail=1
  fi
done < <(find "$OUT" -type f -name '*.md' -print0)

# The content policy: nothing that generates media or launches or wires up an agent.
if grep -rniE 'opper-multimodal|opper launch|music|sound effect|voice clon|/v3/(images|videos|audio)|(image|video) generate|launch(es|ing)? (an |coding )?agents?|own (model traffic|inference)|(^|[^a-z])media([^a-z]|$)|realtime|speech|(^|[^a-z])tts([^a-z]|$)|coding assistant|code editors?|editors (list|opencode|continue)' \
    --include='*.md' --include='*.json' "$OUT" >&2; then
  echo "FATAL: the lines above point at media generation or opper launch; extend content_policy." >&2; fail=1
fi
[[ $fail -eq 0 ]] || exit 1

echo "Built the Claude plugin into $OUT/ with ${#SKILLS[@]} skills:"
printf '  - %s\n' "${SKILLS[@]}"
