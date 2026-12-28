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

- `numberformattestspecification.txt`: no program of that repository reads it. The copy of ICU is
  read [below](#the-parse-cases-of-icu).
- Relative times, lists and dates: the repository has no file of cases for them, only programs that
  make cases with ICU. The comparison with `Intl` below stands in their place.

## Reading numbers

### The parse cases of ICU

`MFReadConformanceTest` reads the lines of
[numberformattestspecification.txt](https://github.com/unicode-org/icu/blob/release-78.3/icu4c/source/test/testdata/numberformattestspecification.txt)
that have a text to parse, 526 of them. The others only write numbers, with settings that no
longer exist in ICU. 344 agree. The other ones have a reason, and each reason is a method of
`MFIcuParseCase` that shows it for the case:

| Reason | Cases |
| --- | --- |
| ICU reads the beginning of a text and forgets the rest. Here the whole text must be a number | 45 |
| The lenient mode of ICU does not need the whole text that the pattern has around the number | 35 |
| The lenient mode of ICU takes group signs and spaces at any place | 29 |
| The strict mode of ICU takes the sign, the currency and the spaces only where the pattern has them | 24 |
| The answer is infinity, no number, or has an exponent over the limit of 1000. This library reads exact numbers only | 15 |
| The case has a setting that this library does not have: only integers, no exponent, a decimal sign exactly when the pattern has one, capital letters as different ones, or no group signs | 15 |
| The symbol belongs to several currencies in this language, and ICU takes one of them | 10 |
| ICU does not always take the symbols of the root, such as US$ in English, or takes them in capital letters only. This library knows them as another form | 5 |
| ICU takes the digits of all scripts. This library takes the ones of the language and 0 to 9 | 3 |
| ICU itself has another answer than its file, which says so in the column breaks | 1 |

### ICU4J, at random

`checks/ReadingCases.java` makes random texts with ICU4J 78.3: numbers, percents, scientific numbers and
amounts in all languages that both have, written by ICU, with the signs of a keyboard, or with one or two mistakes. Each
line has what ICU4J reads in its strict mode. `MFReadingComparison` reads the texts with data that the builder makes from
CLDR 48.2, as [the comparison with Intl](#intl-at-random) does. Both must read the same number and the same currency, or
both must refuse the text.

| Seed | Texts | Both read | Both refuse | Different | Without a reason |
| --- | --- | --- | --- | --- | --- |
| 1 | 21,000 | 9,740 | 8,642 | 2,618 | 0 |
| 2 | 20,000 | 9,225 | 8,183 | 2,592 | 0 |
| 3 | 20,000 | 9,250 | 8,209 | 2,541 | 0 |
| 6 | 100,000 | 46,512 | 40,774 | 12,714 | 0 |
| 8 | 200,000 | 92,809 | 82,166 | 25,025 | 0 |
| 9 | 100,000 | 46,099 | 41,229 | 12,672 | 0 |
| 11 | 20,000 | 9,275 | 8,160 | 2,565 | 0 |
| 12 | 100,000 | 46,533 | 40,668 | 12,799 | 0 |
| 29127 | 20,000 | 9,292 | 8,144 | 2,564 | 0 |

CI runs 21,000 texts with the seed 1. These are the reasons, methods of `MFRandomReadingCase` that show the habit for each text:

| Reason | Cases |
| --- | --- |
| The strict mode of ICU takes a sign, a currency and a space only where the pattern has them. Its lenient mode reads the same as this library, and the digits alone are right for the strict mode | 2,260 |
| ICU does not know the name of the currency as the text has it. It needs the special spaces, marks and apostrophes of the data, takes no narrow symbol and no word before the name, as in 20 de euro, and knows the code of a currency only when the language has a name or a symbol for it | 217 |
| ICU reads and writes the amounts of all currencies with the signs of the currency of the region, such as the ones of the euro in the English of Europe. This library uses them for this currency only, as the data asks | 44 |
| ICU finds a shorter name at the start of the name of the currency, and stops there: the code EUR in euros, or the symbol R in R$. The rest of the name is then an error | 33 |
| The pattern for scientific numbers has brackets in some languages of India, as [#E0]. ICU4J writes them and reads them. This library writes none, as Intl.NumberFormat, and so reads none | 23 |
| Where the language has its own sign for the exponent, ICU does not take an E, nor the 10 of the sign in the digits 0 to 9 | 15 |
| The digits come from two numbering systems. ICU takes them, and this library refuses them | 9 |
| The first group starts with a zero, as in 0,182. No language writes this, and in many countries it is a decimal number, so this library refuses it. With another first digit it reads the text | 9 |
| ICU needs the same space between all groups. This library takes any space each time, because people cannot see the difference | 5 |
| ICU takes spaces, apostrophes and the Arabic group sign for one another | 1 |
| This library reads no exponent over 1000, because the exact number would fill the memory | 1 |
| Several currencies have the symbol. ICU takes the one of the region, and this library says that the text has two meanings | 1 |

These reasons came with other seeds:

- ICU takes the signs of all rupees and of the rupiah for one another, so it finds the currency of the region where this
  library finds another rupee, or two of them.
- For 0 to 9 in a language with other digits, CLDR has signs such as `1,234.5`, and this library reads these. ICU takes only
  the signs of the own digits, and a comma for the decimal one.
- ICU reads an exponent after the currency or the percent sign, as in `37 JPYe2`.

No reason counts for a number or a currency that the text does not say. `MFRandomReadingCase` works out the number itself,
from the digits, the groups and the signs of the text, and looks for the currency in the data, both without the reader.

`testPlantedFaultsInReading` puts a fault in the reader, such as a wrong decimal sign or a group sign at any place. Each one
leaves differences without a reason.

### What the library writes

`MFReadBackTest` writes random numbers with random options in all languages, and reads the text again. The answer must be the
rounded number, exactly. An amount is also read without saying its currency. Its symbol can then belong to several currencies,
which is an error, but it is never read as another currency.

Only this test reads compact numbers and units at random, because ICU4J does not parse them. Half of the units are put
together from two names, such as `liter-per-hour`. When such a text is also the one of a unit with a name, it is read as this
unit, or it has two meanings. The words that say the number themselves are all tried, also with a sign. Three kinds of texts
are not read back, or not as the same number:

- The word of a unit hides the number, and stands for several: the Hebrew for one degree is also the one for half a degree.
  Such a text is an error.
- The short words of Bengali are the same for ten million and for a hundred thousand million. Such a text has two meanings,
  and is an error.
- Traditional Chinese writes 5 decades as `50 年`, which are also 50 years. Only a format that knows its unit reads it.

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
says 48.0. The library ships CLDR 49.1. So each case is written twice:

- With data that the builder of this repository makes from CLDR 48.2. A difference from `Intl` is then a habit of ICU or
  V8, and has [a reason](#the-reasons-of-the-differences).
- With the data that the library ships. A difference from the first text then comes from the release, and has
  [an entry of CLDR](#the-changes-between-the-two-releases).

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

CI runs 21,000 cases of each subject with the seed 1. Other seeds were run by hand. No difference is without a
reason, and no changed text without an entry:

| Subject | Seed | Cases of each | Without a reason or an entry |
| --- | --- | --- | --- |
| each of the eight | 1 | 21,000 | 0 |
| each of the eight | 2 | 21,000 | 0 |
| date-ranges, calendar-ranges | 4 | 21,000 | 0 |
| calendars, calendar-ranges | 5 | 21,000 | 0 |
| relative-times | 51 | 60,000 | 0 |
| lists | 52 | 60,000 | 0 |
| number-ranges | 53 | 59,993 | 0 |
| date-ranges | 54 | 40,000 | 0 |
| calendars | 55 | 60,000 | 0 |
| calendar-ranges | 56 | 40,000 | 0 |
| digits | 57 | 59,729 | 0 |
| messages | 63 | 59,992 | 0 |

They cover 563 locales of 183 languages. `Intl.ListFormat` has fewer: 491 locales of 136 languages.

### Each day from 1900 to 2100

`checks/calendar-days.mjs` writes the 73,414 days of these years in each of the 14 calendars, as `Intl` names them.
`MFCalendarComparison` converts each day to the calendar and back, and compares the era, the year, the month and the day.
All 1,027,796 agree in both directions.

### The reasons of the differences

These are the reasons for the cases of CI, and how often each one comes. The job of CI writes the same tables in its
summary. Each reason is a method of `MFIntlComparison` with the pragma `reason:kinds:`, which says how the difference is
recognised: our side writes the text again with the habit of ICU, and it must then be the text of `Intl`, sign by sign.
Three habits can come together with each other reason of a date and are then not counted: V8's plain space in the place of
U+202F, its hour with one digit, and the offset of ICU before 1970.

A reason must not hide a fault of the library:

- A habit counts only where the options and the data of CLDR have a place for it. For a pair of plural forms, `pluralRanges`
  must really lack the pair, and the library must have the form that LDML asks for.
- `MFRandomComparisonTest` changes texts of `Intl`, and `MFPlantedFault` changes the answer of a method of the library while a
  test runs. `MFIntlConformanceTest>>testPlantedFaults` does this with the random cases, for example with a wrong plural form
  for all ranges. Each of these faults leaves differences without a reason.

#### Messages

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 1,076 |
| ICU has no metazones before 1970, and writes the distance from UTC in the place of their names | 117 |
| ICU writes all currencies with the pattern and signs that the currency of the region has of its own | 82 |
| V8 asks ICU for an hour with one digit. Only the patterns of availableFormats for this skeleton keep their two digits, and a time with seconds and a zone comes from timeFormats | 59 |
| ICU tries the plural rule of many before the one of one, and a negative exponent fits both | 9 |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 8 |
| ICU writes the unit percent as :percent does, not with the pattern of the unit | 5 |
| ICU keeps signs with the pattern that a currency has of its own, and writes the symbol beside the name then | 3 |
| The files of ICU for fr-ML lack its dateTimeFormats, which join a date and a time with a comma | 2 |
| ICU chooses the word after a compact number from the whole number, not from its rounded digits | 2 |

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
| CLDR names no plural category for this pair in pluralRanges. LDML then takes the one of the second number, and ICU takes other | 213 |
| ICU writes all currencies with the pattern and signs that the currency of the region has of its own | 108 |
| ICU writes the unit percent as :percent does, not with the pattern of the unit | 56 |
| Several of these habits of ICU and V8 together, see MFIntlLocale | 25 |
| V8 writes a range in the default digits of the language when the digits latn are asked for | 25 |
| ICU keeps signs with the pattern that a currency has of its own, and writes the symbol beside the name then | 16 |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 8 |
| ICU chooses the word after a compact number from the whole number, not from its rounded digits | 3 |
| ICU writes a sign or a compact form that both numbers of a range share before the unit, and the one of a single number after it | 1 |

#### Ranges of dates

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 4,016 |
| ICU shortens a zone name, because the skeletons in intervalFormats have one v | 481 |
| ICU adds no day, month, year or era to a range of dates with a time when no skeleton in intervalFormats fits the time, such as with seconds. Both dates can then look the same | 445 |
| ICU has no metazones before 1970, and writes the distance from UTC in the place of their names | 351 |
| ICU searches intervalFormats with the letters L, c and Y of a month, weekday or year in the pattern of one date, and CLDR has M, E and y there | 232 |
| ICU forgets the two digits asked for in a date with two times when no skeleton in intervalFormats fits the times, such as with seconds | 129 |
| V8 makes a second skeleton from the pattern of one date. ICU then finds a style of timeFormats or dateFormats in the place of the pattern in availableFormats | 92 |
| Several habits of ICU and V8 in ranges of dates together, see MFIntlDateRangeFormat | 33 |
| The files of ICU for fr-ML lack its dateTimeFormats, which join a date and a time with a comma | 16 |
| ICU keeps the short weekday of a pattern in intervalFormats when a long one is asked for | 11 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 2 |
| ICU keeps one pattern for a and B in intervalFormats, and names the finer parts of the day when the language has B there or in the pattern h of availableFormats | 2 |
| V8 asks ICU for an hour with one digit. Only the patterns of availableFormats for this skeleton keep their two digits, and a time with seconds and a zone comes from timeFormats | 1 |

#### Calendars

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 3,778 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes the ones of the Gregorian calendar | 1,012 |
| ICU has no metazones before 1970, and writes the distance from UTC in the place of their names | 399 |
| V8 asks ICU for an hour with one digit. Only the patterns of availableFormats for this skeleton keep their two digits, and a time with seconds and a zone comes from timeFormats | 192 |
| The root of ICU has a copy of timeFormats in the generic calendar, where CLDR has an alias to the ones of the Gregorian calendar | 51 |
| CLDR 48 has other eras for ethiopic-amete-alem than for ethiopic in two languages. CLDR 49 has the same, and the data are built from the ones of ethiopic | 12 |
| Several gaps in the files of ICU for the calendars other than the Gregorian one, see MFIntlCalendar | 9 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 3 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes dateTimeFormats without a type when the language has none with it in the Gregorian calendar either | 3 |
| In CLDR the short months of dangi are the ones of chinese, which are an alias to the long ones there. ICU follows the alias inside dangi | 2 |

#### Ranges of dates in the calendars

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F | 3,366 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes the ones of the Gregorian calendar | 1,428 |
| ICU shortens a zone name, because the skeletons in intervalFormats have one v | 426 |
| ICU adds no day, month, year or era to a range of dates with a time when no skeleton in intervalFormats fits the time, such as with seconds. Both dates can then look the same | 419 |
| V8 makes a second skeleton from the pattern of one date. ICU then finds a style of timeFormats or dateFormats in the place of the pattern in availableFormats | 312 |
| ICU has no metazones before 1970, and writes the distance from UTC in the place of their names | 304 |
| Several habits of ICU and V8 in ranges of dates together, see MFIntlDateRangeFormat | 288 |
| ICU searches intervalFormats with the letters L, c and Y of a month, weekday or year in the pattern of one date, and CLDR has M, E and y there | 195 |
| ICU takes the cycles of 60 years of the Chinese calendar for eras, and CLDR has no era in it | 144 |
| ICU forgets the two digits asked for in a date with two times when no skeleton in intervalFormats fits the times, such as with seconds | 121 |
| Several gaps in the files of ICU for the calendars other than the Gregorian one, see MFIntlCalendar | 37 |
| The root of ICU has a copy of timeFormats in the generic calendar, where CLDR has an alias to the ones of the Gregorian calendar | 35 |
| CLDR 48 has other eras for ethiopic-amete-alem than for ethiopic in two languages. CLDR 49 has the same, and the data are built from the ones of ethiopic | 21 |
| ICU has one table for the four dateFormats of a calendar. When a parent of the language has one of its own there, ICU takes the other ones from this parent too | 12 |
| ICU finds no pattern in intervalFormats for two eras, or for two years, when CLDR has none with the era or the year added to the nearest skeleton, and writes neither | 11 |
| ICU keeps the short weekday of a pattern in intervalFormats when a long one is asked for | 4 |
| CLDR 48 has the letter Y, the year of a week, in some patterns without a week. ICU writes this year, and LDML has y for the year of the date | 2 |
| ICU keeps one pattern for a and B in intervalFormats, and names the finer parts of the day when the language has B there or in the pattern h of availableFormats | 2 |
| The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes dateTimeFormats without a type when the language has none with it in the Gregorian calendar either | 2 |
| ICU takes a leap month for the month before it, because both have the same number | 1 |
| ICU takes the names of sr-Cyrl-ME from sr-Latn-ME | 1 |
| ICU has a list of single years after 1501 in which the Persian calendar leaves the cycle of 33 years, and CLDR does not have it | 1 |
| JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese | 1 |
| In CLDR the short months of dangi are the ones of chinese, which are an alias to the long ones there. ICU follows the alias inside dangi | 1 |

#### Other digits

| Reason | Cases |
| --- | --- |
| ICU writes all currencies with the pattern and signs that the currency of the region has of its own | 156 |
| ICU writes the unit percent as :percent does, not with the pattern of the unit | 36 |
| CLDR names no plural category for this pair in pluralRanges. LDML then takes the one of the second number, and ICU takes other | 19 |
| ICU keeps signs with the pattern that a currency has of its own, and writes the symbol beside the name then | 14 |
| V8 writes a range in the default digits of the language when the digits latn are asked for | 13 |
| ICU tries the plural rule of many before the one of one, and a negative exponent fits both | 6 |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 6 |
| ICU chooses the word after a compact number from the whole number, not from its rounded digits | 4 |
| ICU has one unitPattern of currencyFormats for all numbering systems of a language | 3 |
| ICU always writes the name of a currency after the amount in Burmese | 1 |

#### The entries of CLDR behind them

Both sides have the data of the same release here, CLDR 48.2. ICU does not take some entries, or reads them in another
way:

| Entry of CLDR | What it says | What ICU or JavaScript does |
| --- | --- | --- |
| `timeFormats`, `availableFormats` | U+202F stands before the period of the day, as in `h:mm a` | V8 replaces it by a plain space |
| `metaZones`, `usesMetazone` | The first name of a zone has no start, so it also counts before 1970 | ICU starts the names in 1970, and writes an offset before |
| `availableFormats/H`, `availableFormats/Hms`, `timeFormats` | Two digits for the hour in many languages, also when one is asked for | V8 asks for one digit, and ICU changes the patterns that do not come from the skeleton itself |
| `currencies/EUR/pattern` in `en-150`, `currencies/TRY/pattern` in `tr` | A pattern for one currency | ICU reads the signs of `symbols` together with this pattern, and keeps them for all currencies and all digits |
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
| `intervalFormats` | The skeletons have `M`, `E` and one `v`, and no seconds | ICU searches with `L`, `c` or `vvvv`, and so finds another pattern or loses a width. With seconds it finds none, and adds no date |
| `intervalFormats/hm` in `zh-Hant-HK` | A pattern for `a` and another one for `B` | ICU has one place for both, and takes the one for `B` |
| `availableFormats/yMMM` in `gd` | `LLL Y` in CLDR 48, and `LLL y` in CLDR 49 | ICU searches with `Y`, finds no year, and adds the day and the year |
| `intervalFormats/yMMM` of `generic` in `fa` | `LLL تا MMM y G`, with two letters for a month | ICU looks for the same letter to find the second month, and V8 then writes the first date alone |
| `dateTimeFormats` with `type="atTime"` in the root | An alias from each calendar to `generic`, and from there to `gregorian` | The root of ICU lacks this alias |
| `timeFormats` of `generic` in the root | An alias to the ones of `gregorian` | The root of ICU has a copy |
| `dateFormats` of `ethiopic` in `zh` | Only the full one. `zh-Hans-HK` has the short one of `generic` | ICU has one table for the four, and takes the short one of `zh` |
| `months` of `dangi` and `chinese` in the root | The short ones of `dangi` are the short ones of `chinese`, which are its long ones | ICU goes to the long ones of `dangi` |
| `eras` of `ethiopic-amete-alem` in `ff` and `sc` | Other letters than in `ethiopic` for the era 0 in CLDR 48, and the same in CLDR 49 | ICU keeps the ones of CLDR 48 here, and this library takes the ones of `ethiopic` |
| `availableFormats` with the letter `Y`, in `my` and `te` of `generic`, and in `gd`, `sc`, `ksh` and `de-CH` | The year of the week, by mistake: the patterns have no week, and CLDR 49 has `y` there | ICU writes the year of the week, so 30 December 2024 is in 2025. In calendars with the months of the Gregorian one it writes the Gregorian year |
| `intervalFormats` of `generic` in `en-IN` and `hi-Latn` | `MMMEEEEd` without `yMMMEEEEd` in CLDR 48. CLDR 49 has both | ICU writes `MMMMEEEEd` for two years without a year. LDML takes the nearest pattern with a year |
| `calendar-chinese` | It has no `eras` | ICU treats a cycle of 60 years as an era |

The other reasons have no entry of CLDR, because they come from the computation: a float over 2^53, the digits before the
search for a word, a leap month taken for the month before it, and the list of Persian years.

Reasons that only other seeds found:

- ICU chooses the plural of a number over 2^53 from a float.
- The files of ICU lack the long compact forms that a language gets from the root.
- JavaScript drops the rounding of compact forms when `roundingPriority` stands alone.
- Two numbers with the same digits are written once, with the plural of one number. `Intl.PluralRules` answers the one of
  the pair in `pluralRanges`.
- ICU writes a range with the form of a unit that has no place for a number: in Nepali, 0 to 1 miles is the word for mile
  alone. It writes a number with a sign so too: minus two days in Arabic is the word for two days. This library takes the
  form `other`, which has the numbers and the sign.

The comments of `MFIntlDateRangeFormat` and `MFIntlCalendar` explain the habits of ICU in ranges of dates and in calendars,
with the entries of CLDR.

### The changes between the two releases

The library ships CLDR 49.1, and Node has 48.2. `MFReleaseComparison` writes each case with the data of both. When the
texts differ, it takes the changed entries of 49.1 into 48.2, one group after the other, until it knows the few that change
the old text into the new one, sign by sign. So each changed text has the entry that changed it, and a text that no entry
explains is a failure. There is none:

| Subject | Changed texts | Entries | The most frequent ones |
| --- | --- | --- | --- |
| messages | 538 | 99 | `numbers.latn.symbols.group` 60, `dates.available.H` 39, `numbers.system` 39 |
| relative-times | 278 | 79 | `numbers.latn.symbols.group` 81, `numbers.system` 31, `relativeTimes.narrow.second.future.other` 15 |
| lists | 67 | 28 | `lists.or.narrow.end` 11, `lists.unit.long.end` 10, `lists.unit.short.end` 10 |
| number-ranges | 247 | 46 | `numbers.latn.symbols.group` 96, `currencies.CHF.narrow` 33, `numbers.system` 28 |
| date-ranges | 1,827 | 141 | `dateRanges.fallback` 338, `dates.available.H` 146, `dates.available.yMd` 118 |
| calendars | 801 | 125 | `calendar-generic.dates.available.yyyyMd` 52, `zones.gmt` 50, `calendar-generic.dates.append` 40 |
| calendar-ranges | 1,110 | 195 | `calendar-generic.dates.available.yyyyMd` 147, `zones.gmt` 74, `calendar-generic.dateRanges.fallback` 64 |
| digits | 302 | 64 | `numbers.latn.symbols.group` 116, `currencies.CHF.narrow` 50, `numbers.latn.symbols.decimal` 21 |

The job of CI writes all entries in its summary, each with its languages and with the old and the new text of one case. The
file is `reports/lists-releases.md` for the lists, and so on.

An entry has the name that it has in the files of this repository. The first words say which element of CLDR it is:

| Name | Element of CLDR |
| --- | --- |
| `numbers.latn.symbols`, `numbers.latn.currency` | `symbols` and `currencyFormats` with this `numberSystem` |
| `numbers.latn.range` | `miscPatterns/pattern` with the type `range` |
| `numbers.system` | `defaultNumberingSystem` |
| `currencies.CHF.narrow` | `currency/symbol` with `alt="narrow"` |
| `units.narrow` | `unitLength` with the type `narrow` |
| `lists.or.narrow` | `listPattern` with the type `or-narrow` |
| `relativeTimes.narrow.second` | `field` with the type `second-narrow` |
| `dates.available`, `dates.append` | `availableFormats` and `appendItems` |
| `dates.date`, `dates.time` | `dateFormats` and `timeFormats` |
| `dates.both`, `dates.atTime` | `dateTimeFormats`, without a type and with the type `atTime` |
| `dates.periods`, `dates.days`, `dates.months`, `dates.eras` | `dayPeriods`, `days`, `months` and `eras` |
| `dateRanges.patterns`, `dateRanges.fallback` | `intervalFormats` and its `intervalFormatFallback` |
| `calendar-generic.dates.available` | The same in the `calendar` with the type `generic` |
| `zones.gmt` | `gmtFormat` |
| `zones.zones`, `zones.groups` | `zone` and `metazone` |
| `zoneGroups` | `metaZones/metazoneInfo` |
| `hours` | `timeData` |
| `plurals`, `ordinals` | `pluralRules` |

Some of the changes:

| Entry | Languages | CLDR 48.2 | CLDR 49.1 |
| --- | --- | --- | --- |
| `lists.and.long.end` | `hi` | a comma before `और` | no comma |
| `lists.or.narrow.end` | `to` | `A, B, pē C` | `A pē B pē C` |
| `relativeTimes.long.year.future.other` | `az` | `2 il ərzində` | `2 il sonra` |
| `numbers.latn.symbols.group` | `fr-RW` | `1 546 862` | `1,546,862` |
| `numbers.system` | `bn-IN` | the digits `beng` | the digits `latn` |
| `dates.available.H` | `fr`, `it` | `10 h` | `10` |
| `dates.available.yMd` | `ko` | `2044. 5. 28.` | `2044/5/28` |
| `zones.gmt` | `pt` | `GMT-8` | `-8 GMT` |
| `hours` | `AR`, `CL`, `PY`, `UY`, `ZM` | twelve hours | 24 hours |
| `currencies.CHF.narrow` | most | `CHF` | `Fr.` |

### What is not compared

- How many digits a scientific amount has when nobody asks for a number of them. ICU and this library keep the digits of the
  currency, 1.50E0, and JavaScript writes 1.5E0.
- The choice of the unit from two dates, which `Intl` does not have.

### Run it again

Node 26.0.0 must be the `node` of the shell, and `java` must be 17 or later. The program fetches CLDR 48.2, the time zones
and ICU4J, and makes the cases:

```bash
checks/intl.sh /path/to/intl
```

A number of cases and a seed can follow. Start an image that has the group `Tests`, with the variable `MESSAGEFORMAT_INTL`
of the environment set to this directory, and run `MFIntlConformanceTest`. The first run also makes the data from CLDR 48.2,
which takes a few minutes. The tables are then in the directory `reports`: `lists.md` has the reasons, and
`lists-releases.md` the entries that changed. For one file of cases:

```smalltalk
data := MFLocaleData on: '/path/to/intl/data' asFileReference.
data loadAll; loadAllCalendars.
comparison := MFReleaseComparison older: data newer: MFLocaleData current.
comparison compareFile: '/path/to/intl/cases/lists.jsonl' asFileReference.
comparison intl differences.
comparison intl explained.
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
