// Write random cases with what Intl answers, one JSON object on each line.
//
//   node checks/intl-cases.mjs LOCALES-FILE [COUNT] [SEED] [KINDS] > cases.jsonl
//
// LOCALES-FILE has the name of one locale on each line. KINDS are names of `makers`
// below, with commas between them. The class MFIntlComparison of the package
// MessageFormat-Conformance reads the cases and compares.
import { readFileSync } from 'node:fs'
import { randomFrom } from './random.mjs'

const defaultKinds = 'cardinal,ordinal,number,number,number,percent,currency,currency,unit,date,date,date'
const [, , localesFile, count = '120000', seed = '1', kindNames = defaultKinds] = process.argv
const { random, below, pick, chance } = randomFrom(seed)

// Intl.PluralRules knows only languages, and has the same rules for all regions but pt-PT.
const language = name => name.split('-')[0]
const locales = readFileSync(localesFile, 'utf8').split('\n').filter(name => {
  if (!name) return false
  try {
    return new Intl.NumberFormat(name).resolvedOptions().locale === name &&
      new Intl.DateTimeFormat(name).resolvedOptions().locale === name &&
      language(new Intl.PluralRules(name).resolvedOptions().locale) === language(name)
  } catch { return false }
})
console.error(`${locales.length} locales, node ${process.version}, ICU ${process.versions.icu}, CLDR ${process.versions.cldr}, time zones ${process.versions.tz}`)

function decimal() {
  const digits = n => Array.from({ length: n }, () => below(10)).join('')
  const kind = below(6)
  let text
  if (kind === 0) text = String(below(30))
  else if (kind === 1) text = String(below(3000000))
  else if (kind === 2) text = `${below(2000)}.${digits(1 + below(4))}`
  else if (kind === 3) text = `0.${digits(1 + below(8))}`
  else if (kind === 4) text = `${1 + below(9)}${digits(below(18))}`
  else text = `${1 + below(9)}${digits(below(12))}.${digits(1 + below(6))}`
  return (chance(0.2) ? '-' : '') + text
}

const modes = ['ceil', 'floor', 'expand', 'trunc', 'halfCeil', 'halfFloor', 'halfExpand', 'halfTrunc', 'halfEven']

function digitOptions() {
  const options = {}
  if (chance(0.15)) options.minimumIntegerDigits = 1 + below(6)
  const kind = below(5)
  if (kind === 1 || kind === 3) {
    const min = below(5)
    if (chance(0.7)) options.minimumFractionDigits = min
    if (chance(0.7)) options.maximumFractionDigits = min + below(4)
  }
  if (kind === 2 || kind === 3) {
    const min = 1 + below(5)
    if (chance(0.7)) options.minimumSignificantDigits = min
    if (chance(0.7)) options.maximumSignificantDigits = min + below(6)
  }
  if (kind === 3 && chance(0.7)) options.roundingPriority = pick(['auto', 'morePrecision', 'lessPrecision'])
  if (chance(0.2)) options.roundingMode = pick(modes)
  if (chance(0.15)) options.trailingZeroDisplay = pick(['auto', 'stripIfInteger'])
  return options
}

function numberOptions() {
  const options = digitOptions()
  if (chance(0.25)) options.signDisplay = pick(['auto', 'always', 'exceptZero', 'negative', 'never'])
  if (chance(0.2)) options.useGrouping = pick(['auto', 'always', 'never', 'min2'])
  return options
}

// Intl has other names for a few values, and wants false for "never".
function forIntl(options) {
  const result = { ...options }
  if (result.useGrouping === 'never') result.useGrouping = false
  if (result['pharo:notation']) { result.notation = result['pharo:notation']; delete result['pharo:notation'] }
  if (result['pharo:compactDisplay']) { result.compactDisplay = result['pharo:compactDisplay']; delete result['pharo:compactDisplay'] }
  if (result['pharo:numberingSystem']) { result.numberingSystem = result['pharo:numberingSystem']; delete result['pharo:numberingSystem'] }
  return result
}

// The digits of another numbering system. Its signs can come from the root.
const usualSystems = ['arab', 'arab', 'arabext', 'arabext', 'latn', 'deva', 'beng', 'thai', 'fullwide']
const allSystems = Intl.supportedValuesOf('numberingSystem')
let everySystem = false
const system = () => pick(everySystem ? allSystems : usualSystems)
const hasSystem = () => chance(everySystem ? 0.9 : 0.1)

const currencies = ['EUR', 'USD', 'JPY', 'INR', 'BRL', 'CHF', 'KWD', 'PLN', 'GBP', 'CNY', 'XOF', 'HUF', 'MXN', 'TRY', 'ILS', 'CLP', 'KRW', 'RUB', 'THB', 'EGP']
const units = Intl.supportedValuesOf('unit')
const zones = ['UTC', 'Europe/Paris', 'Europe/London', 'America/New_York', 'America/Los_Angeles', 'Asia/Tokyo', 'Asia/Kolkata',
  'Australia/Sydney', 'America/Sao_Paulo', 'Africa/Cairo', 'Asia/Kathmandu', 'Europe/Dublin', 'America/St_Johns', 'Pacific/Auckland', 'Asia/Dubai']

// The options of Intl for some fields of a date, and the skeleton that asks CLDR for the same.
function dateOptions(calendar = 'gregory') {
  const options = { calendar, timeZone: pick(zones) }
  let skeleton = ''
  const add = (name, values) => { const [value, letters] = pick(values); options[name] = value; skeleton += letters }
  const kind = below(3)
  if (kind !== 1) {
    const fields = pick(['y', 'yM', 'yMd', 'yMd', 'yMd', 'yMEd', 'yMEd', 'Md', 'MEd', 'E', 'M', 'd', 'GyMd', 'Ed'])
    const month = [['numeric', 'M'], ['2-digit', 'MM'], ['short', 'MMM'], ['long', 'MMMM']]
    if (fields.includes('G')) add('era', [['short', 'GGG'], ['long', 'GGGG']])
    if (fields.includes('y')) add('year', [['numeric', 'y'], ['2-digit', 'yy']])
    if (fields.includes('M')) add('month', month)
    if (fields.includes('E')) add('weekday', [['short', 'EEE'], ['long', 'EEEE'], ['narrow', 'EEEEE']])
    if (fields.includes('d')) add('day', [['numeric', 'd'], ['2-digit', 'dd']])
  }
  if (kind !== 0) {
    const cycle = below(4)
    const letter = cycle === 0 ? 'h' : cycle === 1 ? 'H' : 'j'
    if (cycle === 0) options.hourCycle = 'h12'
    if (cycle === 1) options.hourCycle = 'h23'
    add('hour', [['numeric', letter]])
    const precision = below(3)
    if (precision > 0) add('minute', [['numeric', 'm']])
    if (precision > 1) add('second', [['numeric', 's']])
    if (chance(0.3)) add('timeZoneName', [['short', 'z'], ['long', 'zzzz']])
  }
  return { skeleton, options }
}

// From 1900 to 2099.
function randomSecond() {
  return Math.floor(-2208988800 + random() * (4102444800 + 2208988800))
}

function isoText(second) {
  return new Date(second * 1000).toISOString().replace('.000', '')
}

const makers = {
  cardinal: locale => plural(locale, 'cardinal'),
  ordinal: locale => plural(locale, 'ordinal'),
  number(locale) {
    const options = numberOptions()
    if (chance(0.25)) {
      options['pharo:notation'] = pick(['compact', 'compact', 'scientific', 'engineering'])
      if (options['pharo:notation'] === 'compact') options['pharo:compactDisplay'] = pick(['short', 'long'])
    }
    if (hasSystem()) options['pharo:numberingSystem'] = system()
    return number(locale, options, forIntl(options))
  },
  percent(locale) {
    const options = numberOptions()
    delete options.minimumIntegerDigits
    if (chance(0.2)) options['pharo:notation'] = pick(['compact', 'scientific', 'engineering'])
    if (hasSystem()) options['pharo:numberingSystem'] = system()
    return number(locale, options, { ...forIntl(options), style: 'percent' })
  },
  currency(locale) {
    const options = { currency: pick(currencies) }
    const intl = { style: 'currency', currency: options.currency }
    if (chance(0.7)) options.currencyDisplay = intl.currencyDisplay = pick(['symbol', 'narrowSymbol', 'name', 'code'])
    if (chance(0.3)) options.currencySign = intl.currencySign = 'accounting'
    if (chance(0.3)) options.fractionDigits = intl.minimumFractionDigits = intl.maximumFractionDigits = below(5)
    if (chance(0.2)) {
      options.useGrouping = pick(['auto', 'always', 'never', 'min2'])
      intl.useGrouping = options.useGrouping === 'never' ? false : options.useGrouping
    }
    if (hasSystem()) options['pharo:numberingSystem'] = intl.numberingSystem = system()
    if (chance(0.2)) {
      options['pharo:notation'] = intl.notation = pick(['compact', 'scientific', 'engineering'])
      // Without a wish, ICU writes 1.50E0 dollars and JavaScript 1.5E0.
      if (intl.notation !== 'compact') options.fractionDigits = intl.minimumFractionDigits = intl.maximumFractionDigits = below(5)
    }
    return number(locale, options, intl)
  },
  unit(locale) {
    const options = { unit: pick(units), unitDisplay: pick(['short', 'narrow', 'long']) }
    if (chance(0.2)) options['pharo:notation'] = pick(['compact', 'scientific', 'engineering'])
    if (hasSystem()) options['pharo:numberingSystem'] = system()
    return number(locale, options, { style: 'unit', ...forIntl(options) })
  },
  date: locale => date(locale, dateOptions()),
  dateRange: locale => dateRange(locale, dateOptions()),
  calendar(locale) {
    const calendar = pick(calendars)
    return withCalendar(calendar, date(locale, dateOptions(calendar)))
  },
  calendarRange(locale) {
    const calendar = pick(calendars)
    return withCalendar(calendar, dateRange(locale, dateOptions(calendar)))
  },
  relativeTime(locale) {
    const options = { unit: pick(relativeUnits), style: pick(widths) }
    if (chance(0.6)) options.numeric = pick(['auto', 'auto', 'always'])
    if (hasSystem()) options['pharo:numberingSystem'] = system()
    // Words such as "yesterday" are for small whole numbers only.
    const value = chance(0.5) ? pick(['-3', '-2', '-1', '-0', '0', '1', '2', '3']) : shortDecimal()
    const { unit, ...intl } = forIntl(options)
    return { value, options, text: new Intl.RelativeTimeFormat(locale, intl).format(Number(value), unit) }
  },
  list(locale) {
    const options = { type: pick(Object.keys(listTypes)), style: pick(widths) }
    const value = Array.from({ length: below(6) }, () => pick(words))
    return { value, options, text: new Intl.ListFormat(locale, { ...options, type: listTypes[options.type] }).format(value) }
  },
  // Any kind of number, in the digits of any numbering system.
  digits(locale) {
    const kind = pick(['number', 'percent', 'currency', 'currency', 'unit', 'numberRange', 'currencyRange', 'unitRange', 'relativeTime'])
    everySystem = true
    try { return { kind, ...makers[kind](locale) } } finally { everySystem = false }
  },
  // The options are the ones of a single number of the same kind.
  numberRange: locale => range(makers.number, locale),
  percentRange: locale => range(makers.percent, locale),
  currencyRange: locale => range(makers.currency, locale),
  unitRange: locale => range(makers.unit, locale),
  cardinalRange(locale) {
    const options = digitOptions()
    const value = twoDecimals()
    const text = new Intl.PluralRules(locale, forIntl(options)).selectRange(...value.map(Number))
    return { value, options, text }
  }
}

// `number` makes the format of the case; here it takes two numbers.
let formatOne = (format, value) => format.format(value)
function range(maker, locale) {
  const formatNumber = formatOne
  let value
  formatOne = format => format.formatRange(...(value = twoDecimals()))
  try { return { ...maker(locale), value } } finally { formatOne = formatNumber }
}

function twoDecimals() {
  if (chance(0.3)) return pick(smallRanges)
  const start = shortDecimal()
  // Two numbers that are nearly the same are often one number after rounding.
  const end = chance(0.15) ? start : chance(0.2) ? String(Number(start) + 0.001) : shortDecimal()
  return Number(start) > Number(end) ? [end, start] : [start, end]
}
// These have many plural categories.
const smallRanges = [['0', '1'], ['1', '2'], ['0', '2'], ['1', '3'], ['2', '3'], ['3', '4'], ['2', '5'], ['1', '5'], ['5', '11'],
  ['11', '21'], ['5', '21'], ['3', '100'], ['10', '102'], ['0', '1.5'], ['1.5', '2'], ['1', '1000000'], ['2', '2000000'],
  ['-3', '-1'], ['-1', '1'], ['-5', '5'], ['0', '0'], ['-0', '0']]

const listTypes = { and: 'conjunction', or: 'disjunction', unit: 'unit' }
// Spanish and Hebrew look at the start of the last word.
const words = ['iglesia', 'Irene', 'hijo', 'HIPO', 'hielo', 'hiato', 'Hiena', 'y', 'yate', 'orca', 'hoy', 'Oslo', 'uva', 'h', 'hi',
  '8', '80', '8 km', '11', '11.000', '11,5', '11 km', '110', '1100', '11000', '011', '1', '-8', '3 kg', '', ' ', 'Anna', 'Ben', 'Éric',
  'שעה', 'דקות', 'שלום', 'أحمد', 'مريم', 'Анна', 'Ελένη', '東京', '서울', 'กรุงเทพ', 'दिल्ली', '😀', '(a)', '{0}', '{1}']

const widths = ['long', 'short', 'narrow']
const relativeUnits = ['year', 'quarter', 'month', 'week', 'day', 'hour', 'minute', 'second']

// A number that a double holds with all its digits.
function shortDecimal() {
  let value = decimal()
  while (value.replace(/\D/g, '').length > 15) value = decimal()
  return value
}

// Every calendar that MFCalendar can compute.
const calendars = ['buddhist', 'japanese', 'roc', 'persian', 'hebrew', 'coptic', 'ethiopic', 'ethioaa', 'indian',
  'islamic-civil', 'islamic-tbla', 'islamic-umalqura', 'chinese', 'dangi']

function withCalendar(calendar, result) {
  return { ...result, options: { ...result.options, calendar } }
}

function date(locale, { skeleton, options }) {
  const value = isoText(randomSecond())
  return { value, options: { skeleton, timeZone: options.timeZone }, text: new Intl.DateTimeFormat(locale, options).format(new Date(value)) }
}

function dateRange(locale, { skeleton, options }) {
  const start = randomSecond()
  // As many ranges inside a minute as over years.
  const end = start + below(pick([60, 3600, 12 * 3600, 5 * 86400, 60 * 86400, 1000 * 86400, 30000 * 86400]))
  const value = [isoText(start), isoText(end)]
  const text = new Intl.DateTimeFormat(locale, options).formatRange(...value.map(each => new Date(each)))
  return { value, options: { skeleton, timeZone: options.timeZone }, text }
}

function number(locale, options, intl) {
  const value = decimal()
  return { value, options, text: formatOne(new Intl.NumberFormat(locale, intl), value) }
}

function plural(locale, type) {
  const options = digitOptions()
  // select() takes a double: longer numbers would be other numbers.
  const value = String(Number(shortDecimal()))
  if (chance(0.25)) options['pharo:notation'] = pick(['compact', 'scientific', 'engineering'])
  const text = new Intl.PluralRules(locale, { type, ...forIntl(options) }).select(Number(value))
  return { value, options: type === 'ordinal' ? { select: 'ordinal', ...options } : options, text }
}

// Node writes a list in English for a language that only has the patterns of the root.
const localesFor = { list: locales.filter(name => new Intl.ListFormat(name).resolvedOptions().locale === name) }

const kinds = kindNames.split(',')
const total = Number(count)
let done = 0
let broken = 0
while (done < total) {
  const kind = kinds[done % kinds.length]
  const names = localesFor[kind] ?? locales
  const locale = names[(Math.floor(done / kinds.length)) % names.length]
  let result
  try { result = makers[kind](locale) } catch (error) {
    if (error instanceof RangeError) continue
    throw error
  }
  // ICU 78 mixes the halves of the characters in exponents of the Adlam script.
  if (!result.text.isWellFormed()) { broken++; done++; continue }
  process.stdout.write(JSON.stringify({ kind, locale, ...result }) + '\n')
  done++
}
console.error(`${done - broken} cases, ${broken} left out because Intl answered no valid text`)
