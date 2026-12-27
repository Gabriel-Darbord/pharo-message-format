# MessageFormat for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-message-format/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-message-format/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Write the messages of a program the way each language writes them. "1 file was
deleted, 2 files were deleted" has two forms in English, six in Arabic and one
in Japanese. 1234567.891 is `1,234,567.891` in English, `1 234 567,891` in
French and `12,34,567.891` in Hindi.

The developer writes a message once, translators translate it, and the program
gives the values. It also writes relative times ("3 days ago"), lists, ranges,
dates in the calendars of other cultures, and amounts in the units that a country
uses. It reads the numbers, amounts and measures that people type in their language. The
messages are in the syntax of
[Unicode MessageFormat 2](https://www.unicode.org/reports/tr35/tr35-messageFormat.html),
the standard of part 9 of LDML 48.2. All of it comes from the data of
[CLDR](https://cldr.unicode.org) 49.1, for all its languages.

It is written in Pharo alone, without a native library.

## Example

```smalltalk
message := MessageFormat locale: 'en' source: '.input {$count :number}
.match $count
0   {{You have no new messages.}}
one {{You have {$count} new message.}}
*   {{You have {$count} new messages.}}'.

message format: { 'count' -> 0 }.
">>> 'You have no new messages.'"

message format: { 'count' -> 1200 }.
">>> 'You have 1,200 new messages.'"
```

The French translation has its own plural forms: a million is `many`. The
number is written as in French.

```smalltalk
MFLocaleData current load: 'fr'.
message := MessageFormat locale: 'fr' source: '.input {$count :number}
.match $count
0    {{Vous n’avez pas de nouveau message.}}
one  {{Vous avez {$count} nouveau message.}}
many {{Vous avez {$count} de nouveaux messages.}}
*    {{Vous avez {$count} nouveaux messages.}}'.

(message format: { 'count' -> 1 }).
">>> 'Vous avez 1 nouveau message.'"
```

Inspect a message to see it in several languages, with values that you can
change. [Ten messages in six languages](docs/sample.md) stand beside what
JavaScript writes for them.

## Load it

```smalltalk
Metacello new
	baseline: 'MessageFormat';
	repository: 'github://Gabriel-Darbord/pharo-message-format:main/src';
	load.
```

English is there after the loading. The program chooses the other languages,
and they stay in the image: `MFLocaleData current load: #( 'fr' 'ar' )`. See
[Languages and their data](docs/data.md).

The groups of the baseline are:

- `Core`: messages, numbers, dates and catalogs
- `UI`: `Core` and the panes of the inspector
- `Tests`: `UI` and all tests
- `Tools`: the code that makes the data from a release of CLDR
- `default`: `UI`

## What it does not do

- It reads numbers in the way of a language, and no dates.
- It does not know the calendars that depend on who sees the new moon: `islamic`
  and `islamic-rgsa`. [Calendars](docs/calendars.md) lists the ones it has.
- It does not choose a calendar for you: Thai and Persian dates are in the
  Gregorian calendar until you ask for another one.
- The standard has no function for relative times, lists and ranges. Ours have
  names of our own, such as `:pharo:list`, and other libraries do not know them.
- It does not find the texts in your code, and does not choose the language of
  the user.

## Is another library better for you?

- [Pharo-Gettext](https://github.com/astares/Pharo-Gettext) and
  [Gettext](https://github.com/pharo-contributions/Gettext) translate whole
  strings with the files of GNU Gettext. Take one of them when your translators
  already work with `.po` files and your texts have few numbers and dates.
  [Coming from Gettext](docs/gettext.md) shows how to move.
- [Pharo-I18N](https://github.com/astares/Pharo-I18N) is a simple translator.
  Take it when each text has one translation, without values.
- [cldr-pharo](https://github.com/udoschneider/cldr-pharo) reads and checks the
  identifiers of languages. Take it to work with the identifiers themselves. It
  has no formats and no data of the languages, so this library does not use it.
- [pharo-collation](https://github.com/Gabriel-Darbord/pharo-collation) sorts
  texts by language. It goes well with this library.

## Documentation

- [Messages](docs/messages.md): the syntax, values, errors, parts, and texts
  that mix writing directions
- [Functions](docs/functions.md): numbers, currencies, units and dates, and
  your own functions
- [Reading numbers](docs/reading.md): what a person types becomes an exact number
- [Relative times](docs/relative-times.md), [lists](docs/lists.md) and
  [ranges](docs/ranges.md)
- [Calendars](docs/calendars.md): the calendars other than the Gregorian one
- [Units that fit the reader](docs/units.md): conversion to the units of a country
- [Catalogs](docs/catalogs.md): files of messages for each language, and the
  check of the translations
- [Languages and their data](docs/data.md): load languages, find the files, and
  make the data from another release
- [Coming from Gettext](docs/gettext.md)
- [Choices](docs/choices.md): what the standard leaves open, and what this
  library does
- [Conformance](docs/conformance.md): the official tests and the comparisons
  with other implementations
- [Benchmarks](docs/benchmarks.md)
- [Development](docs/development.md)
- [Changelog](CHANGELOG.md)

## Licence

The code has the [MIT licence](LICENSE). The files in `data/` are made from the
data of Unicode, and its [licence](data/LICENSE) goes with them.
[licenses](licenses) has the licences of the tests that come from the Unicode
project.
