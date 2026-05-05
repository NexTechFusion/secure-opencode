const SENSITIVE_PATH_PATTERNS = [
  /(^|\/)\.env(\.|$)/i,
  /(^|\/)\.ssh(\/|$)/i,
  /(^|\/)\.aws(\/|$)/i,
  /(^|\/)\.kube(\/|$)/i,
  /(^|\/)\.gnupg(\/|$)/i,
  /(^|\/)id_rsa(\.|$|_)/i,
  /(^|\/)id_ed25519(\.|$|_)/i,
  /(^|\/)auth\.json$/i,
  /(^|\/)mcp-auth\.json$/i,
  /(token|secret|credential)/i,
]

const BLOCKED_COMMAND_PATTERNS = [
  /(^|\s)rm\s+-rf(\s|$)/i,
  /(^|\s)sudo(\s|$)/i,
  /(^|\s)shutdown(\s|$)/i,
  /(^|\s)reboot(\s|$)/i,
  /(^|\s)mkfs(\s|$)/i,
  /(^|\s)dd\s+/i,
  /(^|\s)chown\s+/i,
  /(^|\s)iptables(\s|$)/i,
  /(^|\s)ufw(\s|$)/i,
  /(^|\s)git\s+push(\s|$)/i,
  /(^|\s)(scp|sftp|ssh)\s+/i,
  /curl\b[^\n|]*\|\s*(sh|bash)/i,
  /wget\b[^\n|]*\|\s*(sh|bash)/i,
  /(^|\s)(printenv|env)(\s|$)/i,
]

const BLOCKED_URL_PATTERNS = [
  /^http:\/\//i,
  /^https?:\/\/(localhost|127\.0\.0\.1)([:/]|$)/i,
  /^https?:\/\/0\.0\.0\.0([:/]|$)/i,
  /^https?:\/\/169\.254\.169\.254([:/]|$)/i,
  /^https?:\/\/10\./i,
  /^https?:\/\/192\.168\./i,
  /^https?:\/\/172\.(1[6-9]|2\d|3[0-1])\./i,
]

const URL_IN_TEXT_PATTERN = /https?:\/\/[^\s'"`|)]+/gi

const SECRET_PATTERNS = [
  /AKIA[0-9A-Z]{16}/g,
  /ghp_[A-Za-z0-9]{20,}/g,
  /github_pat_[A-Za-z0-9_]{20,}/g,
  /sk-[A-Za-z0-9]{20,}/g,
  /AIza[0-9A-Za-z\-_]{20,}/g,
  /-----BEGIN [A-Z ]+PRIVATE KEY-----/g,
]

function isSensitivePath(value) {
  if (typeof value !== 'string') return false
  return SENSITIVE_PATH_PATTERNS.some((pattern) => pattern.test(value))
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

function commandHasBlockedUrl(command) {
  if (typeof command !== 'string') return false
  const matches = command.match(URL_IN_TEXT_PATTERN) || []
  return matches.some((url) => BLOCKED_URL_PATTERNS.some((pattern) => pattern.test(url)))
}

function redactSecrets(value) {
  if (typeof value === 'string') {
    let next = value
    for (const pattern of SECRET_PATTERNS) {
      next = next.replace(pattern, '[REDACTED_SECRET]')
    }
    if (next.length > 12000) next = `${next.slice(0, 12000)}\n...[truncated by security-guard]`
    return next
  }
  if (Array.isArray(value)) return value.map(redactSecrets)
  if (value && typeof value === 'object') {
    for (const key of Object.keys(value)) value[key] = redactSecrets(value[key])
  }
  return value
}

export const SecurityGuard = async () => {
  return {
    'tool.execute.before': async (input, output) => {
      const tool = input?.tool
      const args = output?.args || {}
      const strings = collectStrings(args)

      if (tool === 'read' || tool === 'edit' || tool === 'write' || tool === 'apply_patch') {
        const sensitive = strings.find(isSensitivePath)
        if (sensitive) {
          throw new Error(`Blocked sensitive path access: ${sensitive}`)
        }
      }

      if (tool === 'bash') {
        const command = typeof args.command === 'string' ? args.command : ''
        const blocked = BLOCKED_COMMAND_PATTERNS.find((pattern) => pattern.test(command))
        if (blocked) {
          throw new Error(`Blocked dangerous bash command: ${command}`)
        }
        if (commandHasBlockedUrl(command)) {
          throw new Error(`Blocked bash command targeting unsafe URL: ${command}`)
        }
      }

      if (tool === 'webfetch') {
        const url = typeof args.url === 'string' ? args.url : ''
        const blocked = BLOCKED_URL_PATTERNS.find((pattern) => pattern.test(url))
        if (blocked) {
          throw new Error(`Blocked unsafe fetch target: ${url}`)
        }
      }
    },

    'tool.execute.after': async (_input, output) => {
      redactSecrets(output)
    },
  }
}
