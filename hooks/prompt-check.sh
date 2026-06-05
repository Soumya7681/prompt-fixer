#!/usr/bin/env bash
#
# prompt-fixer — UserPromptSubmit hook
#
# Fires on every prompt but only ACTS when the prompt looks rough. When it does,
# it injects a short nudge (as additionalContext) telling the assistant to apply the
# prompt-fixer skill. It NEVER blocks, discards, or rewrites the prompt — the
# worst case is the assistant proceeds with the original text.
#
# Reads the UserPromptSubmit JSON payload on stdin; emits structured JSON on
# stdout (exit 0). Degrades silently if `jq` is unavailable.

set -euo pipefail

input="$(cat)"

# No jq → can't parse safely; do nothing rather than risk breaking the prompt.
command -v jq >/dev/null 2>&1 || exit 0

prompt="$(printf '%s' "$input" | jq -r '.prompt // empty')"
[ -z "$prompt" ] && exit 0

rough=0

# Common AI-prompt typos.
printf '%s' "$prompt" | grep -qiE '\b(sumamrize|explian|genrate|wirte|anaylze|optmize|refctor|implemnt|recieve|seperate|teh)\b' && rough=1

# Filler openers.
printf '%s' "$prompt" | grep -qiE '^[[:space:]]*(can you|could you|please|pls|plz)\b' && rough=1

# Unclosed {{mustache}} placeholder.
printf '%s' "$prompt" | grep -qE '\{\{[^}]*$' && rough=1

# Very short / single vague command (fewer than 3 words).
words="$(printf '%s' "$prompt" | wc -w | tr -d '[:space:]')"
[ "${words:-0}" -lt 3 ] && rough=1

# Well-formed prompt → stay out of the way.
[ "$rough" -eq 0 ] && exit 0

# Static nudge (no user text echoed back, to keep the JSON safe to emit).
cat <<'JSON'
{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"[prompt-fixer] The prompt above looks rough (a typo, a filler opener like \"can you/please\", a vague one-or-two-word ask, or an unclosed {{template}}). Before acting, silently apply the prompt-fixer skill: fix typos, expand a terse ask into a clear instruction, close/substitute template placeholders, and drop filler openers. Interpret and act on the cleaned-up version. Only if cleaning changed the likely intent, prefix your reply with one short line: Interpreting as: \"<fixed prompt>\"."}}
JSON
exit 0
