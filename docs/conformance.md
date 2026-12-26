# Conformance

The library is compared with the tests of the Unicode project, and with two other
implementations. A difference counts as a failure unless its reason is written down
here and in the code that compares.

## The official cases of MessageFormat

`MFStandardConformanceTest` runs the 461 cases of
[message-format-wg](https://github.com/unicode-org/message-format-wg/tree/LDML48.2/test) at
the tag `LDML48.2`, and all agree. No case is left out.

For each case the test compares all that the case says: the text, the parts and
the types of the errors. A case with a valid message is also written back as text and
read again, which must give the same tree.

Of the 461 cases, 203 give no text to compare. For most of them the case says which error
must come, and the test compares that. For the others, such as many dates, the case says
only that the message can be formatted.

| File | Cases | Without a text |
| --- | --- | --- |
| `syntax.json` | 114 | 0 |
| `syntax-errors.json` | 133 | 133 |
| `data-model-errors.json` | 23 | 22 |
| `pattern-selection.json` | 22 | 0 |
| `fallback.json` | 8 | 0 |
| `bidi.json` | 27 | 3 |
| `u-options.json` | 10 | 0 |
| `functions/number.json` | 41 | 2 |
| `functions/integer.json` | 13 | 0 |
| `functions/percent.json` | 13 | 9 |
| `functions/currency.json` | 12 | 11 |
| `functions/offset.json` | 16 | 7 |
| `functions/string.json` | 9 | 3 |
| `functions/date.json` | 7 | 5 |
| `functions/time.json` | 6 | 4 |
| `functions/datetime.json` | 7 | 4 |

## The conformance data

The files come from [conformance](https://github.com/unicode-org/conformance) at the commit
`5e4ef35`. The tests run with the data of CLDR 49.1 that the library ships, so a change of
CLDR shows as a difference. Each one has its reason in the test.

### Plurals and ordinals, ICU 78

`MFPluralConformanceTest` reads the samples of `plurals.xml` and `ordinals.xml`, for all
languages. With the data of CLDR 48 there is no difference. The rules of these languages
changed in CLDR 49:

| Language | File | CLDR 48 | CLDR 49 |
| --- | --- | --- | --- |
| `vi` | plurals | only `other` | `one` too, for i = 0 or n = 1 |
| `gl` | plurals | no `many` | `many` for 1000000, as in Spanish |
| `af` | ordinals | only `other` | `few` too |
| `bg` | ordinals | only `other` | `one`, `two` and `few` too |
| `es` | ordinals | only `other` | `one` too |

`MFPluralConformanceTest` also reads `pluralRanges.xml`, the plural forms of ranges such as "1–3". All agree.

### Number patterns, ICU 78

`MFNumberConformanceTest` reads `dcfmtest.txt`: patterns with all ways of rounding. All agree.

`MFNumberSkeletonConformanceTest` reads `numberpermutationtest.txt`, which puts the settings of ICU
together. The only difference is the short form of the unit `percent` in `es-MX`: CLDR 48 has
the pattern `{0} %`, and CLDR 49 has no space there.

### Currencies and decimals, ICU 79

`MFNumberConformanceTest` reads the 13 tables. All rows agree, with two exceptions:

- `my`, currencies by name: CLDR 48 and 49 have the pattern `{1} {0}`, first the name. The
  file `curr/my.txt` of ICU does not have it, and ICU writes the pattern of the root.
- `fy`, without a currency: the pattern of CLDR for accountants is `#,##0.00;#,##0.00-`. ICU
  uses the one with a currency, which has parentheses.

In the column without a currency, ICU keeps a space that does not break and marks of the direction
from the place of the sign. The test compares these texts without them.

### Left out

- `numberformattestspecification.txt`: no program of that repository reads it, and its cases have
  settings that no longer exist in ICU.
- Relative times, lists and dates: the repository has no file of cases for them, only programs that
  make cases with ICU. The comparison with `Intl` below stands in their place.

## The units of CLDR

`MFUnitConformanceTest` reads the files that CLDR 49.1 ships in
[testData/units](https://github.com/unicode-org/cldr/tree/release-49-1/common/testData/units), and all agree:

| File | What it checks |
| --- | --- |
| `unitsTest.txt` | The factor of each unit to its base unit, and what it measures |
| `unitPreferencesTest.txt` | The unit that fits a usage and a region, with the converted amount |
| `unitLocalePreferencesTest.txt` | The same for a name of a language with the extensions `mu`, `ms` and `rg` |

`Intl` in Node takes no `usage`, so the units have no other comparison.

## Intl, at random

`checks/intl-cases.mjs` makes random cases with what `Intl` answers in Node, with random values and options, over all
languages that both have. `MFIntlComparison` reads the cases. The same seed gives the same cases.

Node 26.0.0 has ICU 78.3 and the time zones 2026a. The data in ICU 78.3 are the ones of CLDR 48.2, although Node itself
says 48.0. So our side runs with data that the builder of this repository makes from CLDR 48.2, and a difference never
comes from the release.

| Subject | What is asked for |
| --- | --- |
| messages | Plural form, ordinal, number, percent, currency, unit and date, also in the compact, scientific and engineering forms |
| relative-times | `Intl.RelativeTimeFormat` |
| lists | `Intl.ListFormat` |
| number-ranges | `formatRange` of numbers, percents, currencies and units, and `selectRange` of `Intl.PluralRules` |
| date-ranges | `formatRange` of `Intl.DateTimeFormat` |
| calendars | `Intl.DateTimeFormat` with each of 14 calendars |
| calendar-ranges | `formatRange` with each of them |
| digits | Numbers, ranges and relative times in the digits of another numbering system |

CI runs 21,000 cases of each subject with the seed 1. Other seeds were run by hand. No difference is without a reason:

| Subject | Seed | Cases | Differences without a reason |
| --- | --- | --- | --- |
| each of the eight | 1 | 21,000 | 0 |
| each of the eight | 2 | 21,000 | 0 |
| messages | 63 | 119,990 | 0 |
| relative-times | 51 | 60,000 | 0 |
| lists | 52 | 60,000 | 0 |
| number-ranges | 53 | 59,994 | 0 |
| date-ranges | 54 | 40,000 | 0 |
| calendars | 55 | 60,000 | 0 |
| calendar-ranges | 56 | 40,000 | 0 |
| digits | 57 | 99,664 | 0 |

They cover 563 locales of 183 languages. `Intl.ListFormat` has fewer: 491 locales of 136 languages.

### Each day from 1900 to 2100

`checks/calendar-days.mjs` writes the 73,414 days of these years in each of the 14 calendars, as `Intl` names them.
`MFCalendarComparison` converts each day to the calendar and back. All 1,027,796 agree in both directions.

### The reasons of the differences

These are the reasons for the cases of CI, and how often each one comes. The job of CI writes the same tables in its
summary. Each reason is a method of `MFIntlComparison` with the pragma `reason:kinds:`, which says how the difference is
recognised: our side writes the text again with the habit of ICU, and it must then be the text of `Intl`.

#### Messages

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 1,057 |
| ICU has no zone names before 1970 | 203 |
| ICU keeps signs with the pattern that a currency has of its own | 82 |
| ICU writes the unit percent as :percent does, not with the pattern of the unit | 11 |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 11 |
| ICU writes all currencies in pt-CV with the signs of the escudo | 5 |
| ICU tries the plural rule of many before the one of one, and a negative exponent fits both | 4 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 3 |
| The files of ICU for fr-ML lack the pattern that joins a date and a time | 3 |
| JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese | 1 |
| ICU always writes the name of a currency after the amount in Burmese | 1 |
| The files of ICU lack the long compact forms that a language gets from the root | 1 |

#### Relative times

| Reason | Cases |
| --- | --- |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 42 |
| ICU rounds a relative time to two digits before it looks for a word | 1 |

#### Lists

| Reason | Cases |
| --- | --- |
| LDML writes `u` before 11 thousand and before 11 with a fraction in Spanish, and ICU only before 11 itself | 20 |

#### Ranges of numbers

| Reason | Cases |
| --- | --- |
| CLDR names no plural category for this pair in pluralRanges. LDML then takes the one of the second number, and ICU takes other | 207 |
| ICU keeps signs with the pattern that a currency has of its own | 111 |
| ICU writes the unit percent as :percent does, not with the pattern of the unit | 61 |
| Two numbers with the same digits are written once, with the plural of one number. Intl.PluralRules answers the one of the pair in pluralRanges | 27 |
| V8 writes a range in the default digits of the language when the digits latn are asked for | 14 |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 9 |
| ICU writes all currencies in pt-CV with the signs of the escudo | 5 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 4 |
| The files of ICU lack the long compact forms that a language gets from the root | 1 |
| ICU chooses the word after a compact number from the whole number, not from its rounded digits | 1 |

#### Ranges of dates

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 4,048 |
| ICU shortens a zone name, because the skeletons in intervalFormats have one v | 497 |
| ICU has no zone names before 1970 | 378 |
| ICU searches intervalFormats with the letters L, c and Y of a month, weekday or year in the pattern of one date, and CLDR has M, E and y there | 232 |
| ICU forgets the two digits asked for in a date with two times when no skeleton in intervalFormats fits the times, such as with seconds | 143 |
| V8 makes a second skeleton from the pattern of one date. ICU then finds a style of timeFormats or dateFormats in the place of the pattern in availableFormats | 93 |
| Several habits of ICU and V8 in ranges of dates together, see MFIntlDateRangeFormat | 64 |
| The files of ICU for fr-ML lack the pattern that joins a date and a time | 17 |
| ICU keeps the short weekday of a pattern in intervalFormats when a long one is asked for | 11 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 8 |
| ICU keeps one pattern for a and B in intervalFormats, and names the finer parts of the day when the language has B there or in the pattern h of availableFormats | 2 |
| JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese | 1 |

#### Calendars

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 3,738 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes the ones of the Gregorian calendar | 1,018 |
| ICU has no zone names before 1970 | 606 |
| The root of ICU has a copy of timeFormats in the generic calendar, where CLDR has an alias to the ones of the Gregorian calendar | 65 |
| CLDR 48 has other letters for the era 0 of ethiopic-amete-alem than for the same era of ethiopic, and CLDR 49 the same | 14 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 7 |
| The files of ICU for fr-ML lack the pattern that joins a date and a time | 5 |
| Several gaps in the files of ICU for the calendars other than the Gregorian one, see MFIntlCalendar | 3 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes dateTimeFormats without a type when the language has none with it in the Gregorian calendar either | 3 |
| In CLDR the short months of dangi are the ones of chinese, which are an alias to the long ones there. ICU follows the alias inside dangi | 2 |

#### Ranges of dates in the calendars

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 3,336 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes the ones of the Gregorian calendar | 1,552 |
| ICU shortens a zone name, because the skeletons in intervalFormats have one v | 437 |
| V8 makes a second skeleton from the pattern of one date. ICU then finds a style of timeFormats or dateFormats in the place of the pattern in availableFormats | 334 |
| ICU has no zone names before 1970 | 330 |
| ICU searches intervalFormats with the letters L, c and Y of a month, weekday or year in the pattern of one date, and CLDR has M, E and y there | 195 |
| ICU takes the cycles of 60 years of the Chinese calendar for eras, and CLDR has no era in it | 144 |
| The root of ICU has a copy of timeFormats in the generic calendar, where CLDR has an alias to the ones of the Gregorian calendar | 142 |
| ICU forgets the two digits asked for in a date with two times when no skeleton in intervalFormats fits the times, such as with seconds | 141 |
| Several habits of ICU and V8 in ranges of dates together, see MFIntlDateRangeFormat | 119 |
| ICU has one table for the four dateFormats of a calendar. When a parent of the language has one of its own there, ICU takes the other ones from this parent too | 36 |
| CLDR 48 has other letters for the era 0 of ethiopic-amete-alem than for the same era of ethiopic, and CLDR 49 the same | 26 |
| ICU finds no pattern in intervalFormats for two eras when a month was asked for without a year, or when no skeleton has the lengths asked for, and writes no eras | 11 |
| Several gaps in the files of ICU for the calendars other than the Gregorian one, see MFIntlCalendar | 10 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 8 |
| ICU keeps the short weekday of a pattern in intervalFormats when a long one is asked for | 4 |
| ICU has a list of single years after 1501 in which the Persian calendar leaves the cycle of 33 years, and CLDR does not have it | 4 |
| ICU keeps one pattern for a and B in intervalFormats, and names the finer parts of the day when the language has B there or in the pattern h of availableFormats | 2 |
| The files of ICU for fr-ML lack the pattern that joins a date and a time | 2 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes dateTimeFormats without a type when the language has none with it in the Gregorian calendar either | 2 |
| CLDR has the letter Y in some patterns of the generic calendar, and ICU writes the Gregorian year for it in some calendars | 2 |
| ICU takes a leap month for the month before it, because both have the same number | 1 |
| JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese | 1 |
| In CLDR the short months of dangi are the ones of chinese, which are an alias to the long ones there. ICU follows the alias inside dangi | 1 |

#### Other digits

| Reason | Cases |
| --- | --- |
| ICU keeps signs with the pattern that a currency has of its own | 166 |
| ICU writes the unit percent as :percent does, not with the pattern of the unit | 39 |
| CLDR names no plural category for this pair in pluralRanges. LDML then takes the one of the second number, and ICU takes other | 20 |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 13 |
| V8 writes a range in the default digits of the language when the digits latn are asked for | 12 |
| ICU writes all currencies in pt-CV with the signs of the escudo | 6 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 4 |
| ICU tries the plural rule of many before the one of one, and a negative exponent fits both | 3 |
| ICU chooses the word after a compact number from the whole number, not from its rounded digits | 3 |
| ICU always writes the name of a currency after the amount in Burmese | 2 |
| ICU chooses the plural of a number over 2^53 from a Float | 2 |
| ICU has one unitPattern of currencyFormats for all numbering systems of a language | 2 |
| JavaScript drops the rounding of compact forms when roundingPriority stands alone | 1 |

#### The entries of CLDR behind them

Both sides have the data of the same release, CLDR 48.2, so no reason is a change between two releases. ICU does not take
some entries, or reads them in another way:

| Entry of CLDR | What it says | What ICU or JavaScript does |
| --- | --- | --- |
| `timeFormats`, `availableFormats` | U+202F stands before the period of the day, as in `h:mm a` | V8 replaces it by a plain space |
| `metaZones`, `usesMetazone` | The first name of a zone has no start, so it also counts before 1970 | ICU starts the names in 1970, and writes an offset before |
| `currencies/EUR/pattern` in `en-150`, `currencies/TRY/pattern` in `tr` | A pattern for one currency | ICU reads the signs of `symbols` together with this pattern, and keeps them when other signs are asked for |
| `currencies/CVE/decimal` in `pt-CV` | The escudo has `$` as its decimal sign | ICU uses the sign for all currencies |
| `units/percent/unitPattern` | A pattern for the unit | ICU takes `percentFormats` |
| `parentLocales` | `pt-AO` has the parent `pt-PT`, and `hi-Latn` has `en-IN` | ICU cuts the name to find the rules in `plurals` |
| `plurals`, `many` in `fr` and `pt` | The rule does not say how it goes with `one` for a negative exponent | ICU tries `many` first |
| `pluralRanges` | No entry for some pairs. LDML then says to take the second form | ICU takes `other` |
| `currencyFormats/unitPattern` in `my` | `{1} {0}`: the name comes first | ICU puts the amount first |
| `currencyFormats/unitPattern` of each numbering system | Chinese has another one for the digits `hanidec` | ICU has one for the language |
| `decimalFormats/decimalFormatLength-long` | `ast`, `ps` and `wo` get some of its forms from the root | The files of ICU lack them |
| `listPatterns`, with the rules of LDML for `es` | `u` before each number that is read as "once" | ICU looks for 11 alone |
| `dateTimeFormats` of `fr`, the parent of `fr-ML` | The pattern that joins a date and a time | The files of ICU for `fr-ML` lack it |
| `sr-Cyrl-ME` | Names of its own, with the parent `sr-Cyrl` | ICU goes to `sr-Latn-ME` |
| `availableFormats/h` in `ja` | `aK時`: from 0 to 11 | V8 counts from 12 to 11 |
| `intervalFormats` | The skeletons have `M`, `E` and one `v`, and no seconds | ICU searches with `L`, `c` or `vvvv`, and so finds another pattern or loses a width |
| `intervalFormats/hm` in `zh-Hant-HK` | A pattern for `a` and another one for `B` | ICU has one place for both, and takes the one for `B` |
| `availableFormats/yMMM` in `gd` | `LLL Y` in CLDR 48, and `LLL y` in CLDR 49 | ICU searches with `Y`, finds no year, and adds the day and the year |
| `intervalFormats/yMMM` of `generic` in `fa` | `LLL تا MMM y G`, with two letters for a month | ICU looks for the same letter to find the second month, and V8 then writes the first date alone |
| `dateTimeFormats` with `type="atTime"` in the root | An alias from each calendar to `generic`, and from there to `gregorian` | The root of ICU lacks this alias |
| `timeFormats` of `generic` in the root | An alias to the ones of `gregorian` | The root of ICU has a copy |
| `months` of `dangi` and `chinese` in the root | The short ones of `dangi` are the short ones of `chinese`, which are its long ones | ICU goes to the long ones of `dangi` |
| `eras` of `ethiopic-amete-alem` in `ff` and `sc` | Other letters than in `ethiopic` for the era 0 in CLDR 48, and the same in CLDR 49 | ICU keeps the ones of CLDR 48 here, and this library takes the ones of `ethiopic` |
| `availableFormats` of `generic` with the letter `Y` | The year of the week, which only the Gregorian calendar has | ICU writes the Gregorian year in the place of the year of the calendar |
| `calendar-chinese` | It has no `eras` | ICU treats a cycle of 60 years as an era |

The other reasons have no entry of CLDR, because they come from the computation: a float over 2^53, the digits before the
search for a word, and the list of Persian years.

Reasons that only other seeds found:

- JavaScript chooses a compact plural with the short forms of the language, not of its script: the ones of `bs` for `bs-Cyrl`.
- ICU writes the symbol beside the name when the currency has a pattern of its own.
- ICU writes a sign or a compact form that both numbers of a range share before the unit, and the one of a single number after
  it.
- ICU has one table for the four `dateFormats` of a calendar. When a parent of the language has one of its own there, ICU takes
  the other ones from this parent too. In CLDR 48.2 `zh` has only the full one for `ethiopic`, so ICU takes the short one of
  `zh` in `zh-Hans-HK`, and CLDR the one of `generic` in `zh-Hans-HK`.
- ICU finds the second date of a pattern in `intervalFormats` by a letter that comes again. A pattern with `L` for the first
  month and `M` for the second one has none, and V8 then writes the first date alone.

The comments of `MFIntlDateRangeFormat` and `MFIntlCalendar` explain the habits of ICU in ranges of dates and in calendars,
with the entries of CLDR.

### What is not compared

- How many digits a scientific amount has when nobody asks for a number of them. ICU and this library keep the digits of the
  currency, 1.50E0, and JavaScript writes 1.5E0.
- The choice of the unit from two dates, which `Intl` does not have.

### Run it again

Node 26.0.0 must be the `node` of the shell. The program fetches CLDR 48.2 and the time zones, and makes the cases:

```bash
checks/intl.sh /path/to/intl
```

A number of cases and a seed can follow. Start an image that has the group `Tests`, with the variable `MESSAGEFORMAT_INTL`
of the environment set to this directory, and run `MFIntlConformanceTest`. The first run also makes the data from CLDR 48.2,
which takes a few minutes. The tables are then in the directory `reports`. For one file of cases:

```smalltalk
data := MFLocaleData on: '/path/to/intl/data' asFileReference.
data loadAll; loadAllCalendars.
comparison := MFIntlComparison new.
comparison data: data.
comparison compareFile: '/path/to/intl/cases/lists.jsonl' asFileReference.
comparison differences.
comparison explained
```

The time zones of the computer can give a few differences for old dates when they are of another version.
`MFTimeZoneFiles default:` takes the ones of the directory `zoneinfo`.

## messageformat, at random

`checks/message-trees.mjs` makes random messages, valid and broken, with the tree or the errors of the npm
package [messageformat](https://www.npmjs.com/package/messageformat) 4.1.0. `MFTreeComparison` reads
them. Both must have the same tree and the same errors of the data model, or both a syntax error.

| Seed | Messages | Valid | Data model errors | Syntax errors | Differences without a reason |
| --- | --- | --- | --- | --- | --- |
| 1 | 10,000 | 4,792 | 1,345 | 3,863 | 0 |
| 2026 | 50,000 | 23,907 | 6,957 | 19,136 | 0 |

The package accepts three things that the grammar of the standard forbids, and this library does not:

| Reason | Seed 1 | Seed 2026 |
| --- | --- | --- |
| The character U+0000 | 35 | 194 |
| A variant without a key | 2 | 16 |
| More than one mark of the direction beside a name | 0 | 3 |

To run it again:

```bash
npm ci --prefix checks
node checks/message-trees.mjs 10000 1 > messages.jsonl
```

```smalltalk
comparison := MFTreeComparison new.
comparison compareFile: 'messages.jsonl' asFileReference.
comparison differences
```

## The sample

[Ten messages in six languages](sample.md) stand beside what `messageformat` and `Intl` write.
