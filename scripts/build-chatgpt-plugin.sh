#!/usr/bin/env bash
#
# Build the Opper Media plugin as ChatGPT takes it.
#
# The media skills live in media/<name>/ in the form the other installers
# read. ChatGPT gets a folder of its own with ONE skill, a router: it does a
# single request itself and, for a piece of several steps, reads that recipe's
# text from the Opper Media server (list_media_models with recipe) and follows
# it. So the recipes ChatGPT follows are the ones the server has now, not the
# ones that were in the package on the day it was installed, and ChatGPT has
# one skill to choose from, not ten.
#
# This script writes the folder from an explicit list of files, so nothing
# else in the repo can end up in the package:
#
#   plugin.json                             media/.chatgpt-plugin/plugin.json (the listing)
#   mcp.json                                media/.chatgpt-plugin/mcp.json (https://api.opper.ai/mcp/media-chatgpt)
#   assets/icon.png                         media/assets/icon.png
#   skills/opper-media/SKILL.md             the router: media/opper-media/SKILL.md with the
#                                           four pieces of media/.chatgpt-plugin/router.md
#                                           in place of its own
#   skills/opper-media/agents/openai.yaml   media/opper-media/agents/openai.yaml
#
# It then checks what ChatGPT's submission rules fix: the listing's lengths,
# one to three starter prompts, that no text in the package talks about money
# or names another product, and that the package carries no .app.json and no
# apps entry. Deliberately dumb, like build-site.sh: no eval, no executing
# repo content, only cp/find/awk/jq/grep/fold.
#
# Usage:
#   scripts/build-chatgpt-plugin.sh             # build into ./_chatgpt-plugin
#   scripts/build-chatgpt-plugin.sh <out-dir>   # build into <out-dir>
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

OUT="${1:-_chatgpt-plugin}"
MANIFEST="media/.chatgpt-plugin/plugin.json"
MCP="media/.chatgpt-plugin/mcp.json"
ICON="media/assets/icon.png"

ROUTER_SRC="media/opper-media/SKILL.md"
ROUTER_YAML="media/opper-media/agents/openai.yaml"
ROUTER_PIECES="media/.chatgpt-plugin/router.md"

for f in "$MANIFEST" "$MCP" "$ICON" "$ROUTER_SRC" "$ROUTER_YAML" "$ROUTER_PIECES"; do
  [[ -f "$f" ]] || { echo "FATAL: $f not found." >&2; exit 1; }
done

rm -rf "$OUT"
mkdir -p "$OUT/assets" "$OUT/skills/opper-media/agents"
cp "$MANIFEST" "$OUT/plugin.json"
cp "$MCP" "$OUT/mcp.json"
cp "$ICON" "$OUT/assets/icon.png"
cp "$ROUTER_YAML" "$OUT/skills/opper-media/agents/openai.yaml"

# One piece of router.md: the text under "## <name>", without the blank lines
# around it.
piece() {
  awk -v want="## $1" '
    $0 == want { on = 1; next }
    on && /^## / { exit }
    on { lines[++n] = $0 }
    END {
      first = 1; while (first <= n && lines[first] == "") first++
      last = n; while (last >= first && lines[last] == "") last--
      for (i = first; i <= last; i++) print lines[i]
    }
  ' "$ROUTER_PIECES"
}

DESCRIPTION="$(piece description)"
NOT_FOR="$(piece not-for)"
INTRO="$(piece intro)"
STEP_2="$(piece step-2)"
for p in DESCRIPTION NOT_FOR INTRO STEP_2; do
  [[ -n "${!p}" ]] || { echo "FATAL: $ROUTER_PIECES has no text for $p." >&2; exit 1; }
  [[ "$(printf '%s\n' "${!p}" | wc -l)" -eq 1 ]] || { echo "FATAL: $ROUTER_PIECES: $p must be one line." >&2; exit 1; }
done
if [[ ${#DESCRIPTION} -gt 1024 ]]; then
  echo "FATAL: $ROUTER_PIECES: the description is ${#DESCRIPTION} characters (max 1024)." >&2; exit 1
fi

# The router: plain frontmatter (name and the ChatGPT description), then
# opper-media's own text with three lines replaced. Each of the three must be
# found exactly once, or opper-media has changed under the pieces.
SKILL_OUT="$OUT/skills/opper-media/SKILL.md"
{
  echo "---"
  echo "name: opper-media"
  echo "description: >"
  printf '%s\n' "$DESCRIPTION" | fold -s -w 76 | awk '{ sub(/[[:space:]]+$/, ""); print "  " $0 }'
  echo "---"
} > "$SKILL_OUT"
if ! NOT_FOR="$NOT_FOR" INTRO="$INTRO" STEP_2="$STEP_2" awk '
    NR == 1 && /^---$/ { fm = 1; next }
    fm && /^---$/ { fm = 0; next }
    fm { next }
    index($0, "**Not for:** ") == 1 { print ENVIRON["NOT_FOR"]; a++; next }
    index($0, "Uses only the Opper Media tools:") == 1 { print ENVIRON["INTRO"]; b++; next }
    index($0, "2. **A bigger piece has a recipe.**") == 1 { print ENVIRON["STEP_2"]; c++; next }
    { print }
    END { if (a != 1 || b != 1 || c != 1) exit 1 }
  ' "$ROUTER_SRC" >> "$SKILL_OUT"; then
  echo "FATAL: $ROUTER_SRC no longer has exactly one '**Not for:**' line, one 'Uses only the Opper Media tools:' line and one '2. **A bigger piece has a recipe.**' line for $ROUTER_PIECES to replace." >&2
  exit 1
fi
count=1

fail=0
check() { # check <what> <jq filter that must print true>
  if [[ "$(jq -r "$2" "$OUT/plugin.json")" != "true" ]]; then
    echo "FATAL: plugin.json: $1" >&2; fail=1
  fi
}
I='.extensions["com.openai"].interface'
check "displayName must be 1 to 30 characters" "$I.displayName | (length >= 1 and length <= 30)"
check "displayName must not contain MCP or Plugin" "$I.displayName | test(\"mcp|plugin\"; \"i\") | not"
check "shortDescription must be 1 to 30 characters" "$I.shortDescription | (length >= 1 and length <= 30)"
check "longDescription must be 1 to 4000 characters" "$I.longDescription | (length >= 1 and length <= 4000)"
check "one to three starter prompts" "$I.defaultPrompt | (length >= 1 and length <= 3)"
check "a starter prompt is at most 128 characters" "$I.defaultPrompt | all(length <= 128)"
check "starter prompts must differ" "$I.defaultPrompt | (unique | length) == length"
check "the icon must be a file in the package" "[$I.composerIcon, $I.logo] | all(. == \"./assets/icon.png\")"
# What a first review needs: exactly five cases that should use the tools and
# three that should not. The demo recording has no place here yet: the build
# only reminds of it, since the package uploads as a draft without one.
R='.extensions["com.openai"].review'
check "five positive test cases, each with its prompt, tools and expected behaviour" "$R.test_cases.positive | length == 5 and all((.description and .prompt and .expected_behavior) and (.tools_triggered | type == \"string\"))"
check "three negative test cases, each with only a description and a prompt" "$R.test_cases.negative | length == 3 and all(keys == [\"description\", \"prompt\"])"
if [[ "$(jq -r "$R.demo_recording_url // \"\"" "$OUT/plugin.json")" == "" ]]; then
  echo "NOTE: review.demo_recording_url is not set. The package uploads without it, but cannot be submitted." >&2
fi
if [[ "$(jq -r '.mcpServers["opper-media"].extensions["com.openai"].auth | .type == "oauth" and (.authorizationUrl | startswith("https://")) and (.tokenUrl | startswith("https://")) and .client == {"mode": "cimd"}' "$OUT/mcp.json")" != "true" ]]; then
  echo "FATAL: mcp.json: auth needs type oauth, authorizationUrl, tokenUrl and client.mode cimd, or the upload is refused (mcp_auth_incomplete)." >&2; fail=1
fi
if [[ "$(jq -r '.mcpServers["opper-media"].url' "$OUT/mcp.json")" != "https://api.opper.ai/mcp/media-chatgpt" ]]; then
  echo "FATAL: mcp.json must point at https://api.opper.ai/mcp/media-chatgpt." >&2; fail=1
fi
# With the endpoints given in auth, the portal reads no protected resource
# metadata, so it sends a resource parameter only when auth names one. The
# Opper authorization server refuses an authorize or token request without it
# (invalid_request), and the token it issues is bound to that resource.
if [[ "$(jq -r '.mcpServers["opper-media"] | .extensions["com.openai"].auth.resource == .url' "$OUT/mcp.json")" != "true" ]]; then
  echo "FATAL: mcp.json: auth.resource must equal the server url, or the portal's Connect fails with invalid_request." >&2; fail=1
fi

# The package may carry no .app.json and no apps entry: a submission is
# refused with either.
if [[ -n "$(find "$OUT" -name '.app.json' -print -quit)" ]]; then
  echo "FATAL: the package must not contain .app.json." >&2; fail=1
fi
for f in "$OUT/plugin.json" "$OUT/mcp.json"; do
  if [[ "$(jq -r 'has("apps")' "$f")" != "false" ]]; then
    echo "FATAL: $f must not have an apps entry." >&2; fail=1
  fi
done
if [[ "$(find "$OUT/skills" -name SKILL.md | wc -l)" -ne 1 ]]; then
  echo "FATAL: the package must hold exactly one skill, the router." >&2; fail=1
fi

# The router names every recipe (so a new media/<name>/ cannot be left out of
# its table), says how a recipe is read and that it is followed, and sends
# the assistant nowhere else: a recipe read through list_media_models comes
# from the Opper Media tools, and no other source of instructions is allowed.
shopt -s nullglob
for src in media/*/SKILL.md; do
  name="$(basename "$(dirname "$src")")"
  [[ "$name" == "opper-media" ]] && continue
  if ! grep -qF "\`$name\`" "$SKILL_OUT"; then
    echo "FATAL: the router does not name the recipe \`$name\`: add its row to the table in $ROUTER_SRC." >&2; fail=1
  fi
  # ChatGPT names a skill plugin-name:skill-name, 64 characters at most.
  if [[ $(( ${#name} + 12 )) -gt 64 ]]; then
    echo "FATAL: opper-media:$name is over 64 characters." >&2; fail=1
  fi
done
for want in '`list_media_models` with `recipe` set to' 'follow it from its first step' 'fetch no instructions from anywhere else'; do
  if ! grep -qF "$want" "$SKILL_OUT"; then
    echo "FATAL: the router no longer says: $want" >&2; fail=1
  fi
done
if grep -nE 'https?://' "$SKILL_OUT" >&2; then
  echo "FATAL: the router must not carry a link: instructions come from the Opper Media tools only." >&2; fail=1
fi

# The two shared rules about what things cost stay out of this package.
awk '!/^- \*\*(One estimate,|Spend where it shows\.)\*\*/' "$SKILL_OUT" >"$SKILL_OUT.tmp" && mv "$SKILL_OUT.tmp" "$SKILL_OUT"

# ChatGPT's rules keep money out of a listing and out of the conversation, and
# allow no comparison with other products. No em dash either, as in the skills.
FORBIDDEN='pric|cost|\$|credit|funds|wallet|top up|top-up|billing|purchase|upgrade|subscription|free trial|cheap|higgsfield|runway|skills\.opper\.ai|version-check'
while IFS= read -r -d '' f; do
  case "$f" in *.png) continue ;; esac
  if hits="$(grep -inE "$FORBIDDEN" "$f" | grep -v '"\$schema"')"; then
    echo "FATAL: $f has wording the ChatGPT package must not carry:" >&2
    echo "$hits" | cut -c1-160 >&2
    fail=1
  fi
  if grep -q '—' "$f"; then
    echo "FATAL: $f has an em dash." >&2; fail=1
  fi
done < <(find "$OUT" -type f -print0)
[[ $fail -eq 0 ]] || exit 1

echo "Built the ChatGPT plugin into $OUT/ with $count skill (the router; ${#DESCRIPTION} characters of description)."
