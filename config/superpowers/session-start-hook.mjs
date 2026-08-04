// Superpowers SessionStart hook (portable Node replacement for the bash/cmd polyglot).
// Reads the using-superpowers dispatcher skill and injects it into every session's
// context, so the agent is reminded to consult skills before acting.
// Wired via ~/.claude/settings.json -> hooks.SessionStart. Emits the JSON shape
// Claude Code consumes: hookSpecificOutput.additionalContext.
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const root = dirname(fileURLToPath(import.meta.url));
let skill;
try {
  skill = await readFile(join(root, 'skills', 'using-superpowers', 'SKILL.md'), 'utf8');
} catch {
  // Fail open: never block session start if the file is missing.
  process.stdout.write('{}');
  process.exit(0);
}

const context =
  '<EXTREMELY_IMPORTANT>\n' +
  'You have superpowers.\n\n' +
  "**Below is the full content of your 'superpowers:using-superpowers' skill - " +
  "your introduction to using skills. For all other skills, use the 'Skill' tool:**\n\n" +
  skill +
  '\n</EXTREMELY_IMPORTANT>';

process.stdout.write(JSON.stringify({
  hookSpecificOutput: {
    hookEventName: 'SessionStart',
    additionalContext: context,
  },
}));
