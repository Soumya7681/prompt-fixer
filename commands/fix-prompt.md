---
description: Fix and improve a rough prompt — show the cleaned version and the changes before acting on it
argument-hint: <your rough prompt>
---

The user wants this prompt cleaned up and improved:

$ARGUMENTS

Apply the **prompt-fixer** skill's methodology (template repair → auto-correct → clarity). Then output exactly:

1. `ORIGINAL:` — the prompt as given.
2. `FIXED:` — the improved prompt.
3. `CHANGES:` — a bullet for each change you made (typo fixed, opener removed, placeholder closed, expanded, etc.). If nothing needed fixing, say "No changes needed — the prompt is already clear."

Then ask: **"Want me to act on the fixed version?"** Do not act on it until the user confirms.

If `$ARGUMENTS` is empty, ask the user to paste the prompt they want fixed.
