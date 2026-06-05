# prompt-fixer (Claude Code & Antigravity plugin)

Cleans up rough prompts before the assistant acts on them: fixes typos, expands terse
asks into clear instructions, repairs broken `{{template}}` placeholders, and
strips filler openers like "can you / please".

Unlike the original CLI, all the actual fixing is done by **the AI's own
judgment** — there's no Node engine to install. The plugin just gives the assistant the
methodology and knows when to apply it.

## What's inside

| Component | What it does |
|-----------|-------------|
| **Skill** `prompt-fixer` | The fixing methodology. Auto-invoked when a prompt looks rough. |
| **Command** `/fix-prompt <prompt>` | On-demand. Shows `ORIGINAL` → `FIXED` → list of changes, then asks before acting. |
| **Hook** `UserPromptSubmit` | A lightweight shell pre-filter. Fires only when a prompt looks rough (typos, filler opener, vague one/two-word ask, or unclosed `{{`) and nudges the assistant to apply the skill. **Never blocks or rewrites** your prompt. |

## Install

### For Claude Code

From a Claude Code session, add this repo as a marketplace and install:

```
/plugin marketplace add Soumya7681/prompt-fixer
/plugin install prompt-fixer@prompt-fixer-marketplace
```

> Installing from a local clone instead? Point `marketplace add` at the
> checkout directory: `/plugin marketplace add /path/to/prompt-fixer`.

### For Antigravity (agy)

Run the following from your terminal:

```
agy plugin install Soumya7681/prompt-fixer
```

> Installing from a local clone instead? Run: `agy plugin install /path/to/prompt-fixer`

### Verification

Then check it loaded:

```
/reload-plugins # to reload the plugins (Claude Code only)
/help          # /fix-prompt should appear
/plugin        # prompt-fixer should be listed/enabled
```

## Usage

```
# On demand — preview the fix, confirm before acting
/fix-prompt can you sumamrize this {{file

# Auto — just type a rough prompt; the hook nudges Claude to clean it up first
genrate tests
```

## How "auto" mode works (and its limit)

A `UserPromptSubmit` hook is a shell command. It **cannot** silently
rewrite the text in your input box — it can only add context or block. So this
plugin's hook detects rough prompts and injects a one-line instruction asking
the assistant to apply the `prompt-fixer` skill before answering. The assistant does the
rewriting in its reasoning and acts on the cleaned version (noting the
interpretation when it meaningfully changed your ask).

This is intentionally non-intrusive: well-formed prompts trigger nothing, and the
hook never discards or alters what you typed.

## Requirements

- `jq` (used by the hook to parse the prompt payload). If `jq` is missing, the
  hook degrades silently and your prompts are unaffected — you just lose the
  auto-nudge. The command and skill still work.

## Tuning

- **Detection rules** (which prompts count as "rough"): edit
  `hooks/prompt-check.sh`.
- **Fixing behavior** (typo list, expansions, guardrails): edit
  `skills/prompt-fixer/SKILL.md`.
- **Turn off auto mode** entirely: disable the hook, or remove
  `hooks/hooks.json`.

## License

MIT
