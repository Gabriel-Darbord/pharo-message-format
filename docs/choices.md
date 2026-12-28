# Choices

The standard leaves some of the output open. Where it does, CLDR decides, and
then ICU. This page names what was open, and what the library does.

## Messages

- The library accepts the syntax of LDML 48.2, and all of its functions,
  `:percent`, `:unit` and the functions for dates included.
- An option with a wrong value is reported and ignored. The function goes on.
  An unknown option is ignored without an error.
- When a minimum is greater than its maximum on the same function, the maximum
  is the wrong one.
- A declaration is evaluated only when its variable is used. An error in one that
  is never used is not reported.
- `:string` with no value is an error, and not an empty text.
- A block of the program that fails gives an error of the type
  `function-error`. The standard has no name for it.

## Values

- A number, date or string without a function is written as with `:number`,
  `:datetime`, `:date`, `:time` or `:string`.
- A Boolean is the text `true` or `false`.
- An object of another class is no value for a message, and gives an error
  `bad-operand`. Its `printString` could show something that the program did not
  want to show.
- A message can read an object only through a list that the program gives.

## Numbers

- `:integer` rounds half away from zero, as `:number` does. A number that rounds
  to zero from below loses its sign.
- A key such as `1` is compared with the shortest text of the number in decimals:
  1.0 is chosen by the key `1`.
- A number may have an exponent up to 1000. A larger one is a wrong operand, so
  that a translation cannot fill the memory.
- An amount that knows its currency keeps it. Another currency in the message is
  an error `bad-option`.
- `currencyDisplay=never` writes the pattern of CLDR for amounts without a
  currency.
- A currency can have its own decimal sign in a language. It is used also when the
  name of the currency is written.
- CLDR has special patterns for a currency whose sign is a letter. The library
  uses the rule for the space between a letter and a digit instead, as ICU does.
- In compact forms, a group sign needs two digits before it: 1000T, 10,000T.
- A few patterns of CLDR have no groups, such as `0%` in Sindhi with the digits of Persian.
  `useGrouping=always` then makes groups of three digits, as ICU does.
- CLDR has compact forms for exactly 1. They are not used for -1.
- With `pharo:notation`, the plural form is the one of the whole number, as in ICU:
  "1E6 files" and "1K files", although English writes 1 before the letter. For a
  number below 1, such as 5E-1, French and Portuguese take `one` as for 0.5. ICU
  takes `many`, because it tries that rule first.
- An amount in the scientific form keeps the digits of its currency, "1.50E0 euros",
  as in ICU. JavaScript writes "1.5E0 euros".
- Digits of another numbering system bring its signs: Arabic digits have `٫` and `٬`
  in English too, as the root of CLDR says. A language that has signs or patterns of
  its own for these digits, such as French for Arabic digits, uses them.
- Digits without a name for their patterns in a language use the patterns of its default
  digits.
- The unit `percent` of `:unit` uses the pattern of the unit, which can be
  different from `:percent`.

## Reading numbers

- The answer is an integer or a fraction. A `Float` cannot hold 0.1, and the program can
  still ask for one.
- The whole text must be the number. ICU reads the beginning and says where it stopped, so
  a program that does not look at this place takes `1,23` for 1 in English.
- A text with two meanings is an error, also when one of them is more likely. ICU takes one
  of the currencies that share a symbol.
- A symbol means the currency for which the language writes it. In English `$5` is an
  amount in US dollars, and a format for Canadian dollars refuses it, unless its display is
  `#narrowSymbol`.
- The group signs can be missing, because people often do not type them. A sign at a wrong
  place is an error. The lenient mode of ICU ignores such signs, and reads `1,23` as 123.
- `0,123` with a group sign is an error, although ICU reads 123.
- Digits 0 to 9 in a language with digits of its own have the signs that CLDR gives for
  them: `1,234.5` in the Arabic of Egypt. The signs of the own digits count too.
- The Arabic comma `،` and the comma are the same sign for the reader. Urdu with the digits
  `arab` is the exception: there CLDR has `،` for the decimal sign and `,` for the groups.
- The number before an exponent has no groups in the scientific form, unless the format
  writes some.
- An exponent over 1000 is an error, as in a message.
- An amount without a currency is an error, unless the display is `#never`.
- Only a format in the compact form reads words such as `Mio.`: `5 M` can also be a
  mistake for `5 m`.
- `5 mb` is an error when the program does not say which unit it expects, although `mb`
  are millibars in the narrow form of English. A name that the format does not write
  itself must have one meaning without a look at the capital letters.
- The word of a unit that hides the number is read only when it stands for one number, as in
  the Arabic for two days. The Hebrew for one degree is an error, because
  CLDR writes the same word for half a degree. A sign can stand before the word.
- Two names together make a unit, as in `3 liters per hour`. The text can also be the name of
  one unit, or be put together from two other ones. It has two meanings when the format writes
  the same text for both units: `5 كم/س` in Arabic are kilometers per hour or kilometers per
  siemens, and `5m/s` in the narrow form of English are meters or minutes per second. The
  short form writes `5 m/s` only for meters per second, and reads it so. The text also
  has two when the name comes from another width: `5 km/t` are kilometers per tonne in the
  short form of Danish, and kilometers per hour in the narrow one. A format that knows its
  unit reads such a text.
- A unit with a name of its own is not taken for a mistake in the capital letters. `5 km/h`
  are kilometers per hour in each width of English, although `km/H` are kilometers per henry.
  `5 KM/H` can be both, and is an error, but a format for kilometers per hour reads it.
- Spaces beside a slash do not change a unit: `5 km / h` are kilometers per hour. Between two
  names without a slash the space must be the one of the language, as within one name. In
  Hebrew the long name of dots per inch is also two names that say points per inch. If
  a second space were accepted between two names only, it would change the unit.
- `3 g/ppm` is not read. In LDML `gram-per-part-per-1e6` are grams per part and per million,
  and no name says grams per (part per million). For the same reason the library writes no
  text for a unit with two `per`, although ICU writes `3 g/ppm` for this one.
- A unit is read without the usage of the format. Feet and inches in one text are not read.
- Brackets, as in `[1.5E3]`, are not read. CLDR has them in the scientific pattern of a few
  languages of India, and neither this library nor `Intl` writes them.

## Dates and times

- A program that gives no time zone gets the date as the value has it, with its own
  offset. The library does not read the time zone of the computer.
- A value without an offset is never moved to another zone. The zone of the program
  or of the message only gives its name.
- A value that is only a time is never written with a zone.
- A `Date` for `:time` is midnight. A `Time` for `:date` or `:datetime` is an error
  `bad-operand`.
- A `timeZone` that is unknown is an error `bad-option`, and the message writes the
  placeholder: a time in a wrong zone would be worse than none.
- An offset such as `+05:30` is at most 14 hours, the limit that XML Schema has for
  the values, and has less than 60 minutes. A larger one is an unknown `timeZone`,
  or a wrong operand when it is part of a value. A program that gives a `Duration`
  or a text beyond the limit gets `MFMissingData`.
- `timeZone=input` for a value that has no zone is an error `bad-operand`.
- The Gregorian calendar is used for all years, also before 1582.
- The hours are the first of the allowed ones in CLDR, as the standard says for
  skeletons without a wish. `Intl` uses the preferred ones, which can be different:
  Hindi has "शाम 6:30" here and "6:30 pm" there. The extension `-u-hc-` of the
  language and the option `hour12` are stronger.
- A short year has two digits only from 1950 to 2049, and a year before 1000 has its era.
  The standard asks for a clear year, and these limits are the ones of ICU4X.
- Fractions of a second are cut, not rounded.
- A local time that a change of the clocks skips is moved on by the change. One that
  happens twice is the first of the two.
- A zone without a name for the summer in a language is written as an offset from GMT.
- Zone names are also used for dates before 1970, for which ICU writes an offset.
- The period "midnight" is not used, because it can be read as the start or as the end
  of a day.

## Calendars

- The calendar is the Gregorian one when nobody asks for another, also in the languages
  of countries that prefer another one. The standard leaves it open, and `Intl` writes
  Thai dates in the Buddhist calendar.
- The names of the other calendars are loaded on demand. When they are not in the image,
  or when the calendar cannot be computed, the error is `unsupported-operation`, and the
  date is written in the Gregorian calendar.
- `islamic` and `islamic-rgsa` are refused, because a month in them starts when people see
  the moon. `Intl` takes a table or a computation for them without saying so.
- A calendar without patterns of its own for a date and a time together takes the ones that
  CLDR names, through the aliases of its root. The files of ICU lack some of these aliases.
- When a pattern of the calendar and one that all calendars share are equally near to what
  was asked for, the one of the calendar wins, as in ICU.
- The Persian calendar has the rule of 33 years for all years. ICU has a list of single years
  after 1501 AP, from 2123 on, that leave this rule.
- Umm al-Qura has the table of ICU for the years 1300 to 1600 AH. Other years are the ones
  of `islamic-civil`. CLDR has the name of this calendar and no table, and no rule can
  compute it, so this is the only data that do not come from CLDR.
- The positions of the sun and the moon, for the Chinese and the Korean calendar, are
  computed as ICU does it.

## Relative times

- `MFRelativeTime from:to:` has a [rule of our own](relative-times.md#the-unit-from-two-dates),
  because neither CLDR nor `Intl` has one.
- The words such as "yesterday" are used only when the program asks for them, as in `Intl`.
- A number is rounded to three digits after the sign for decimals. A half goes to the even
  digit, as in ICU.
- Infinity and `NaN` are no distance in time. They are an error `bad-operand` in a message, as they
  are an error in `Intl`.
- A number looks for a word with its exact value: 1.001 with `numeric=auto` is "in 1.001
  days".

## Lists

- Before a word that starts with the sound of "i", Spanish writes `e`, and before "o" it writes
  `u`. Hebrew puts a hyphen after its "and" when no Hebrew letter follows. These rules are
  the ones of LDML. ICU writes `u` before 11, and LDML also before 11 thousand.
- Each element has its own marks of the direction.
- A collection without an order, such as a `Set`, is an error `bad-operand`: the text would
  change from one run to the next.

## Ranges

- The option for the end of a range is our own, `pharo:to`. An end with a currency or a unit of its
  own needs a start with the same one. Otherwise the error is `bad-option`, and only the start is
  written.
- Arabic and Hebrew have a word for one day and for two days that says the number too. A range
  whose plural form is this one takes the form `other`, because both numbers must be seen.
  A single number with a sign does the same: minus two days is `-2 يوم`. ICU writes `يومان`,
  and the sign is lost.
- A language can lack the plural form of a pair in `pluralRanges`. LDML then takes the form of
  the second number. ICU takes `other`.
- Two numbers that look the same are written once, with the sign "~" of the language, and with
  the plural form of one number.
- Two numbers with different signs stay two numbers, also when `signDisplay` hides the signs, as
  in ICU: -3 to 3 is `3–3`, and -0.4 to 0.4 without fraction digits is `0–0`. Only -0 and 0
  themselves are the same number.
- A sign that stands in both numbers is shared when it has more than one character, as in ICU:
  `USD 3.00–5.00`, but `$3.00 – $5.00`. The spaces around the sign of a range are the ones of
  ICU too.
- A range that ends before it starts is written as it is given.
- A long name of a time zone stays long in a range. The skeletons of `intervalFormats` have only
  the short one, and ICU shortens the name.
- When a language has no pattern for the range, the two dates stand in full, with the sign
  between them.
- A range over two eras shows the year and the era on both sides, also when the message asked
  only for a day and a month. ICU forgets them when the message asks for seconds too, and both
  sides can then look the same.
- A few patterns of CLDR have the number of the day in the week, such as `e` in Korean. The week
  starts on the day that `weekData` gives for the region.

## Units for the reader

- The rule is the one of LDML, part 6: the extension `mu` of the language, then `ms`, then `rg`,
  then its region.
- An unknown `usage` is an error `bad-option`. One that is not for the quantity of the unit is an
  error `unsupported-operation`. The amount then keeps its unit.
- Without a wish for the digits, a converted amount is rounded to a whole number, or to two digits
  when the whole number has only one: 6.2 miles and 62 miles. When CLDR has a step for the
  usage, such as 50 feet, it is a multiple of this step. The options of the message for the digits
  replace both.
- In an amount with several units, all but the last are whole numbers, and the ones that are
  zero are not written.
- A conversion needs two units that measure the same. Liters for 100 kilometers have the base units
  of an area, and are no area.
- The larger end of a range chooses the unit for both.
- A number of the scale of Beaufort is converted from the middle of its range of speeds, as
  in ICU. It is not combined with other units.

## Catalogs

- A text of a parent, such as `es` for `es-MX`, has the formats of the language that
  was asked for. A text of the source language has the formats of the source
  language.
- A translation with an error in its syntax counts as missing.
- The check finds missing plural forms by trying numbers: all from 0 to 120, a
  million, and some with a fraction. It gives a hint and no error, because a text can
  be right without a form.
- The numbers get the options of the message. With `minimumFractionDigits=2` Polish
  writes 2.00, so the check asks for no `few`. An option whose value is a variable is
  not known to the check, which goes on without it.
- A catalog with the same key twice in one group, or with text after its end, is an
  error. JSON leaves it open what a repeated key means, and one of the two texts would
  be lost.
