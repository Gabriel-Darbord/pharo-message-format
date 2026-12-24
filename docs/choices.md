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
- CLDR has compact forms for exactly 1. They are not used for -1.
- With `pharo:notation`, the plural form is the one of the whole number, as in ICU:
  "1E6 files" and "1K files", although English writes 1 before the letter. For a
  number below 1, such as 5E-1, French and Portuguese take `one` as for 0.5. ICU
  takes `many`, because it tries that rule first.
- An amount in the scientific form keeps the digits of its currency, "1.50E0 euros",
  as in ICU. JavaScript writes "1.5E0 euros".
- Digits of another numbering system bring its signs: Arabic digits have `٫` and `٬`
  in English too, as the root of CLDR says. Some languages have signs or patterns of
  their own for digits that they do not use, such as French for Arabic digits. The
  JSON files of CLDR leave these out, so the library writes the signs of the root.
- The unit `percent` of `:unit` uses the pattern of the unit, which can be
  different from `:percent`.
- `usage` of `:unit` is reported as `unsupported-operation`, and the unit stays.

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
- Another calendar than `gregory` is an error `unsupported-operation`, and the date
  is written in the Gregorian calendar. This is also what languages get whose own
  calendar is another one, such as Thai.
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
