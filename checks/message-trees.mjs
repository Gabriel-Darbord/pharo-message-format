// Write random messages with the tree or the error of the npm package `messageformat`,
// one JSON object on each line.
//
//   npm ci --prefix checks
//   node checks/message-trees.mjs [COUNT] [SEED] > messages.jsonl
//
// Half of the messages follow the grammar of the standard. In the others a few characters
// are changed, and most of them are broken. The class MFTreeComparison of the package
// MessageFormat-Conformance reads the file and compares.
import { MessageSyntaxError, parseMessage, validate } from 'messageformat'
import { randomFrom } from './random.mjs'

const [, , count = '10000', seed = '1'] = process.argv
const { below, pick, chance } = randomFrom(seed)
const times = (max, make) => Array.from({ length: below(max + 1) }, make)

const spaces = [' ', ' ', ' ', '  ', '\n', '\t', '\r\n', '\u3000', '\u200e ', ' \u2066']
const s = () => pick(spaces)
const o = () => (chance(0.6) ? '' : pick([...spaces, '\u200f', '\u061c']))

const starts = 'abcxyzABC_+éßñжあ中'
const others = starts + '0189-.'
const plainName = () => pick([...starts]) + times(3, () => pick([...others])).join('')
// Few names, so that some are used twice.
const name = () => {
  const text = chance(0.7) ? pick(['a', 'b', 'count', 'n', 'x']) : plainName()
  return chance(0.05) ? `\u2068${text}\u2069` : text
}
const identifier = () => (chance(0.15) ? `${name()}:${name()}` : name())
const variable = () => `$${name()}`

const escapes = ['\\\\', '\\{', '\\|', '\\}']
const quoted = () => `|${times(5, () => pick(['a', ' ', '1', '{', '}', '.', '@', '"', '\n', '🎉', 'é', ...escapes])).join('')}|`
const unquoted = () => pick(['0', '1', '-1.5', 'one', 'other', 'a.b', '2026-01-02', plainName()])
const literal = () => (chance(0.4) ? quoted() : unquoted())

const option = () => `${identifier()}${o()}=${o()}${chance(0.7) ? literal() : variable()}`
const attribute = () => `@${identifier()}${chance(0.5) ? `${o()}=${o()}${literal()}` : ''}`
const list = (max, make) => times(max, () => s() + make()).join('')
const func = () => `:${pick(['number', 'string', 'integer', 'date', identifier()])}${list(2, option)}`

const withOperand = operand => `{${o()}${operand}${chance(0.6) ? s() + func() : ''}${list(1, attribute)}${o()}}`
const variableExpression = () => withOperand(variable())
const expression = () => {
  const kind = below(3)
  if (kind === 0) return withOperand(literal())
  if (kind === 1) return variableExpression()
  return `{${o()}${func()}${list(1, attribute)}${o()}}`
}
const markup = () =>
  chance(0.6)
    ? `{${o()}#${identifier()}${list(2, option)}${list(1, attribute)}${o()}${chance(0.4) ? '/' : ''}}`
    : `{${o()}/${identifier()}${list(1, option)}${list(1, attribute)}${o()}}`

const text = () => pick(['Hello', ' ', 'a.b', 'x|y', '$a', ':b', '\n', '日本', '🎉', '@', '.input', 'You have ', ...escapes])
const pattern = () =>
  times(5, () => {
    const kind = below(8)
    return kind < 4 ? text() : kind < 7 ? expression() : markup()
  }).join('')
const simple = () => {
  const result = pattern()
  return /^[\s\u3000\u200e\u200f\u061c\u2066-\u2069]*\./.test(result) ? `!${result}` : result
}

const declaration = () =>
  chance(0.5) ? `.input${o()}${variableExpression()}` : `.local${s()}${variable()}${o()}=${o()}${expression()}`
const quotedPattern = () => `{{${pattern()}}}`
const key = () => (chance(0.3) ? '*' : literal())
function matcher() {
  const size = 1 + below(2)
  const names = Array.from({ length: size }, name)
  const inputs = names.filter(() => chance(0.8)).map(each => `.input {$${each} :${pick(['number', 'string'])}}${o()}`)
  const variants = times(3, () => Array.from({ length: chance(0.95) ? size : 1 + below(3) }, key).join(s()) + o() + quotedPattern())
  if (chance(0.9)) variants.push(Array(size).fill('*').join(s()) + o() + quotedPattern())
  if (!variants.length) variants.push('*{{}}')
  return `${inputs.join('')}.match${names.map(each => `${s()}$${each}`).join('')}${s()}${variants.join(o())}`
}
const complex = () => o() + times(2, () => declaration() + o()).join('') + (chance(0.5) ? quotedPattern() : matcher()) + o()
const valid = () => (chance(0.4) ? simple() : complex())

const alphabet = [...'{}|\\$:#/@=*. \n', 'a', '1', '{{', '}}', '.input ', '.local ', '.match ', '\u0000', '\u200e', '\ufdd0']
function broken() {
  const characters = [...valid()]
  const changes = 1 + below(3)
  for (let index = 0; index < changes; index++) {
    const place = below(characters.length + 1)
    const kind = below(3)
    if (kind === 0) characters.splice(place, 1)
    else if (kind === 1) characters.splice(place, 0, pick(alphabet))
    else characters.splice(place, 1, pick(alphabet))
  }
  return characters.join('')
}

// The package calls the function of an expression `functionRef`, the standard `function`.
const asStandard = tree =>
  JSON.parse(JSON.stringify(tree), (key, value) => {
    if (value?.type === 'expression' && 'functionRef' in value) {
      const { functionRef, ...rest } = value
      return { ...rest, function: functionRef }
    }
    return value
  })

const standardNames = { 'key-mismatch': 'variant-key-mismatch', 'missing-fallback': 'missing-fallback-variant' }

for (let index = 0; index < Number(count); index++) {
  const source = chance(0.5) ? valid() : broken()
  const result = { source }
  try {
    const message = parseMessage(source)
    const errors = new Set()
    validate(message, type => errors.add(standardNames[type] ?? type))
    result.tree = asStandard(message)
    result.errors = [...errors].sort()
  } catch (error) {
    if (!(error instanceof MessageSyntaxError)) throw error
    result.errors = [error.type]
  }
  console.log(JSON.stringify(result))
}
