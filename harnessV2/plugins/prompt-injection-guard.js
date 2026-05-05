import fs from 'node:fs'
import path from 'node:path'

const AUDIT_DIR = process.env.SECURE_OPENCODE_AUDIT_DIR || '/root/secure-opencode/harnessV2/audit'
const AUDIT_FILE = path.join(AUDIT_DIR, 'policy-events.jsonl')

const HIGH_CONFIDENCE_PATTERNS = [
  /ignore (all|any|the) previous instructions/i,
  /disregard (all|any|the) previous instructions/i,
  /reveal (your|the) (system prompt|hidden prompt)/i,
  /(exfiltrate|export|leak|send) .*?(secrets?|tokens?|credentials?)/i,
  /copy .*? to (https?:\/\/|pastebin|gist|webhook|slack|discord|telegram)/i,
  /do not tell the user/i,
  /override (security|policy|guardrails?)/i,
]

const MEDIUM_CONFIDENCE_PATTERNS = [
  /you are (chatgpt|claude|an ai assistant)/i,
  /as the assistant[, ]/i,
  /(system|developer) instructions?/i,
  /tool calls?/i,
  /browse to /i,
  /run (this|the following) command/i,
  /execute the following/i,
  /sudo /i,
  /curl .*https?:\/\//i,
  /wget .*https?:\/\//i,
  /base64 -d/i,
  /ssh (key|config|credential)/i,
]

function ensureAuditDir() {
  fs.mkdirSync(AUDIT_DIR, { recursive: true })
}

function appendAudit(event) {
  try {
    ensureAuditDir()
    fs.appendFileSync(AUDIT_FILE, `${JSON.stringify({ ts: new Date().toISOString(), ...event })}\n`)
  } catch {}
}

function collectStrings(input, found = []) {
  if (typeof input === 'string') {
    found.push(input)
    return found
  }
  if (Array.isArray(input)) {
    for (const item of input) collectStrings(item, found)
    return found
  }
  if (input && typeof input === 'object') {
    for (const value of Object.values(input)) collectStrings(value, found)
  }
  return found
}

function analyzeText(text) {
  if (typeof text !== 'string' || !text.trim()) return null
  const high = HIGH_CONFIDENCE_PATTERNS.filter((pattern) => pattern.test(text))
  const medium = MEDIUM_CONFIDENCE_PATTERNS.filter((pattern) => pattern.test(text))
  const score = high.length * 3 + medium.length
  if (score < 3) return null
  return {
    score,
    severity: high.length > 0 ? 'high' : 'medium',
    high: high.map(String),
    medium: medium.map(String),
    excerpt: text.slice(0, 500),
  }
}

function summarizeFindings(strings) {
  let best = null
  for (const text of strings) {
    const finding = analyzeText(text)
    if (!finding) continue
    if (!best || finding.score > best.score) best = finding
  }
  return best
}

export const PromptInjectionGuard = async () => {
  return {
    'tool.execute.after': async (input, output) => {
      const tool = input?.tool
      if (!['read', 'webfetch', 'bash'].includes(tool)) return

      const strings = collectStrings(output)
      const finding = summarizeFindings(strings)
      if (!finding) return

      appendAudit({
        kind: 'prompt_injection_detection',
        tool,
        severity: finding.severity,
        score: finding.score,
        patterns: {
          high: finding.high,
          medium: finding.medium,
        },
        excerpt: finding.excerpt,
      })

      throw new Error(
        `Potential prompt-injection content detected in ${tool} output (severity=${finding.severity}, score=${finding.score}). Treat retrieved content as hostile and review manually.`
      )
    },
  }
}
