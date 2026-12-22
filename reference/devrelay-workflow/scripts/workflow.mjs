import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { approvedLessons } from './lessons.mjs';

const diagnostic = new URL('../integration/skills/diagnose/SKILL.md', import.meta.url);
const profiles = {
  feature: {
    instruction: 'Deliver the smallest useful change. Demonstrate the agreed user journey and a failure case.',
    check: 'user-journey'
  },
  diagnose: {
    instruction: 'Investigate before editing. Keep the fix local to confirmed causes.',
    check: 'diagnostic-replay'
  },
  optimize: {
    instruction: 'Profile the actual bottleneck. Compare identical inputs under the same conditions and preserve results.',
    check: 'performance-comparison'
  },
  review: {
    instruction: 'Review only. Leave the checkout untouched. Give reproducible findings with file references and distinguish residual risks.',
    check: 'review-evidence'
  }
};

export function route(story, override = 'auto') {
  if (override !== 'auto') {
    assert(Object.hasOwn(profiles, override), 'Unknown workflow');
    return override;
  }
  const title = story.match(/^title:\s*(.+)$/mi)?.[1] ?? story.match(/^# (.+)$/m)?.[1] ?? story.split('\n')[0];
  const intent = title.trim().replace(/^["']/, '');
  if (/^(review|audit|inspect)\b/i.test(intent)) return 'review';
  if (/^(optimi[sz]e|speed up|profile|reduce (latency|memory|runtime|cost))\b/i.test(intent)) return 'optimize';
  if (/\b(fix|repair|diagnose|debug|troubleshoot|broken|regression|incorrect|failing)\b/i.test(intent)) return 'diagnose';
  return 'feature';
}

export function workflow(story, plan, directory) {
  const name = route(story, plan.workflow);
  const { instruction, check } = profiles[name];
  const lessons = approvedLessons(directory, plan.lessonFolder, name, story);
  const blocks = [instruction];
  if (name === 'diagnose') blocks.push(readFileSync(diagnostic, 'utf8'));
  for (const item of lessons) blocks.push('Approved practice (' + item.id + '): ' + item.practice);
  const rules=[...new Set(lessons.map(item=>item.rule).filter(Boolean))];
  return { name, check, rules, lessons: lessons.map(item => item.id), guidance: blocks.join('\n\n') };
}

const text = value => typeof value === 'string' && value.trim().length > 0;
const evidence = {
  'user-journey': row => text(row.journey) && row.success === true && row.failureHandled === true,
  'diagnostic-replay': row => text(row.stage) && text(row.cause) && text(row.input) &&
    text(row.before) && text(row.expected) && row.before !== row.expected && row.after === row.expected,
  'performance-comparison': row => text(row.metric) && text(row.input) && row.sameOutput === true &&
    Number.isFinite(row.before) && Number.isFinite(row.after) && row.before > 0 && row.after >= 0 &&
    (row.direction === 'lower' ? row.after < row.before : row.direction === 'higher' && row.after > row.before),
  'review-evidence': row => text(row.scope) && text(row.command) && text(row.observation)
};

// An independent operator runs the project-specific checks. The gate validates their evidence shape.
export function evaluate(name, bytes) {
  const check = profiles[name]?.check;
  assert(check, 'Unknown workflow');
  const rows = JSON.parse(bytes);
  assert(Array.isArray(rows) && rows.length && rows.every(row => row && evidence[check](row)),
    'Insufficient evidence for ' + check);
}
