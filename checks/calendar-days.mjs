// Write the months of each calendar as Intl knows them, one JSON object on each line.
//
//   node checks/calendar-days.mjs [FIRST-YEAR] [LAST-YEAR] [CALENDARS] > days.jsonl
//
// A month is given with its first day in the Gregorian calendar and its length, so the
// lines say the date of every day. The class MFCalendarComparison of the package
// MessageFormat-Conformance reads them and compares each day, in both directions.
const allCalendars = 'buddhist,japanese,roc,persian,hebrew,coptic,ethiopic,ethioaa,indian,islamic-civil,islamic-tbla,islamic-umalqura,chinese,dangi'
const [, , first = '1900', last = '2100', names = allCalendars] = process.argv
const day = 86400000

for (const calendar of names.split(',')) {
  const format = options => new Intl.DateTimeFormat(`en-u-nu-latn-ca-${calendar}`, { timeZone: 'UTC', ...options })
  const numbers = format({ era: 'short', year: 'numeric', month: 'numeric', day: 'numeric' })
  // English writes the Hebrew month as a name in every date, so the number is asked for alone.
  const number = format({ month: 'numeric' })
  const name = format({ month: 'long' })
  let month
  for (let time = Date.UTC(first, 0, 1); time < Date.UTC(Number(last) + 1, 0, 1); time += day) {
    const parts = Object.fromEntries(numbers.formatToParts(time).map(part => [part.type, part.value]))
    const { era, year, relatedYear, yearName, day: dayOfMonth } = parts
    const fields = { era, year: year ?? relatedYear, yearName, number: number.format(time), name: name.format(time) }
    const key = JSON.stringify(fields)
    // An era of Japan can begin inside a month.
    if (key === month?.key && Number(dayOfMonth) === month.day + month.days) month.days++
    else {
      write(month)
      month = { key, calendar, start: new Date(time).toISOString().slice(0, 10), ...fields, day: Number(dayOfMonth), days: 1 }
    }
  }
  write(month)
}

function write(month) {
  if (!month) return
  const { key, ...fields } = month
  process.stdout.write(JSON.stringify(fields) + '\n')
}
console.error(`node ${process.version}, ICU ${process.versions.icu}, CLDR ${process.versions.cldr}`)
