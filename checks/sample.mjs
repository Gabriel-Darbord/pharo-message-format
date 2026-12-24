// Format the ten messages of `examples` with the npm package `messageformat` and the values
// alone with `Intl`, in six languages. The result stands beside ours in `docs/sample.md`.
//
//   npm ci --prefix checks
//   node checks/sample.mjs > test-data/sample.json
import { readFileSync } from 'node:fs'
import { MessageFormat } from 'messageformat'
import { DraftFunctions } from 'messageformat/functions'

const read = name => JSON.parse(readFileSync(new URL(`../examples/${name}.json`, import.meta.url)))

function intlText(locale, values, { value, date, subtract = 0, options }) {
  if (date) return new Intl.DateTimeFormat(locale, options).format(new Date(values[date]))
  return new Intl.NumberFormat(locale, options).format(values[value] - subtract)
}

const cases = []
for (const language of ['en', 'fr', 'ar', 'hi', 'pl', 'ja']) {
  const messages = read(`messages/${language}`)
  for (const { key, values, intl } of read('values')) {
    const errors = []
    const message = new MessageFormat(language, [messages[key]].flat().join('\n'), { functions: DraftFunctions })
    cases.push({
      language,
      key,
      values,
      messageformat: message.format(values, error => errors.push(error.type)),
      errors,
      intl: intl.map(each => intlText(language, values, each)),
    })
  }
}
const { version } = JSON.parse(readFileSync(new URL('node_modules/messageformat/package.json', import.meta.url)))
const { node, icu } = process.versions
console.log(JSON.stringify({ messageformat: version, node, icu, cases }, null, 1))
