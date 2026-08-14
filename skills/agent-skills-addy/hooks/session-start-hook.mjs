// agent-skills SessionStart hook (Windows-compatible Node.js replacement for bash hook).
// Reads the using-agent-skills meta-skill and injects it into every session's
// context, so the agent discovers and applies the right skill before acting.
// Wired via ~/.claude/settings.json -> hooks.SessionStart.
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const root = dirname(fileURLToPath(import.meta.url));
const skillsDir = join(root, '..', 'skills');
let skill;
try {
  skill = await readFile(join(skillsDir, 'using-agent-skills', 'SKILL.md'), 'utf8');
} catch {
  process.stdout.write('{}');
  process.exit(0);
}

const context =
  '<EXTREMELY_IMPORTANT>\n' +
  'You have agent-skills loaded.\n\n' +
  "**Below is the full content of your 'using-agent-skills' meta-skill — " +
  "your skill discovery and routing system. For all other skills, use the 'Skill' tool:**\n\n" +
  skill +
  '\n</EXTREMELY_IMPORTANT>';

process.stdout.write(JSON.stringify({
  hookSpecificOutput: {
    hookEventName: 'SessionStart',
    additionalContext: context,
  },
}));
