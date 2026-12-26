# Functions

A placeholder such as `{$price :currency currency=EUR}` gives a value to a
function, with options. The options have the names and values of
[the standard](https://www.unicode.org/reports/tr35/tr35-messageFormat.html),
and most of them are the ones of `Intl` in JavaScript.

An option with a wrong value is an error `bad-option`, and has no effect. An
option that the function does not know has no effect, and is no error.

## Numbers

`:number` writes a number, and `:integer` rounds it first.

| Option | Values | Without it |
| --- | --- | --- |
| `select` | `plural`, `ordinal`, `exact` | `plural`: how `.match` chooses |
| `minimumFractionDigits`, `maximumFractionDigits` | 0 to 99 | 0 and 3 |
| `minimumIntegerDigits` | 0 to 99 | 1 |
| `minimumSignificantDigits`, `maximumSignificantDigits` | 1 to 99 | No limit |
| `signDisplay` | `auto`, `always`, `exceptZero`, `negative`, `never` | `auto` |
| `useGrouping` | `auto`, `always`, `never`, `min2` | `auto` |
| `roundingMode` | `ceil`, `floor`, `expand`, `trunc`, `halfCeil`, `halfFloor`, `halfExpand`, `halfTrunc`, `halfEven` | `halfExpand` |
| `roundingIncrement` | 1, 2, 5, 10, 20, 25, 50, and so on to 5000 | 1 |
| `roundingPriority` | `auto`, `morePrecision`, `lessPrecision` | `auto` |
| `trailingZeroDisplay` | `auto`, `stripIfInteger` | `auto` |

These options are not in the standard, so they have a namespace:

| Option | Values |
| --- | --- |
| `pharo:notation` | `standard`, `compact`, `scientific`, `engineering` |
| `pharo:compactDisplay` | `short` (1.2M), `long` (1.2 million) |
| `pharo:numberingSystem` | A name of CLDR, such as `arab` or `deva` |

```smalltalk
(MessageFormat locale: 'hi' source: '{1234567.891 :number pharo:numberingSystem=deva}') format.
">>> '१२,३४,५६७.८९१'"

(MessageFormat locale: 'en' source: '{$n :number pharo:notation=compact pharo:compactDisplay=long}')
	format: { 'n' -> 1234567 }.
">>> '1.2 million'"
```

The arithmetic is exact. A float has the value that Pharo prints: 0.1 is one
tenth.

`:percent` writes 0.25 as 25%, and 25 is the number that chooses a variant. It
has the options of `:number` for the digits, the sign and the groups.

`:offset` adds a small number with `add`, or subtracts it with `subtract`:
`{$count :offset subtract=1}`.

## Currencies

`:currency` needs the option `currency`, or an amount that knows its currency.
A message cannot change the currency of such an amount.

```smalltalk
(MessageFormat locale: 'en' source: 'You pay {$price :currency}.')
	format: { 'price' -> (MFAmount number: 12.50s2 currency: 'EUR') }.
">>> 'You pay €12.50.'"
```

| Option | Values | Without it |
| --- | --- | --- |
| `currency` | A code of three letters | An error `bad-operand` |
| `currencyDisplay` | `symbol`, `narrowSymbol`, `name`, `code`, `never` | `symbol` |
| `currencySign` | `standard`, `accounting` | `standard` |
| `fractionDigits` | `auto`, 0 to 99 | `auto`: 2 for the euro, 0 for the yen |

`useGrouping`, `minimumIntegerDigits`, `trailingZeroDisplay` and the options for
rounding are the ones of `:number`.

## Units

`:unit` is a draft of the standard, and can change. The unit comes from the
option `unit`, or from a `MFMeasure`. The names are the ones of CLDR:
`kilometer`, `kilometer-per-hour`, `megabyte`.

```smalltalk
(MessageFormat locale: 'en' source: '{$way :unit unitDisplay=long} to go')
	format: { 'way' -> (MFMeasure number: 3 unit: 'kilometer') }.
">>> '3 kilometers to go'"
```

`unitDisplay` is `short`, `narrow` or `long`. The option `usage`, such as `road` or
`person-height`, converts the amount to the unit that fits the reader: see
[Units that fit the reader](units.md).

## Dates and times

A message says how much of the date to show, and the language decides how.

| Function | Options |
| --- | --- |
| `:date` | `fields`, `length` |
| `:time` | `precision`, `timeZoneStyle` |
| `:datetime` | `dateFields`, `dateLength`, `timePrecision`, `timeZoneStyle` |

| Option | Values | Without it |
| --- | --- | --- |
| `fields`, `dateFields` | `weekday`, `day-weekday`, `month-day`, `month-day-weekday`, `year-month-day`, `year-month-day-weekday` | `year-month-day` |
| `length`, `dateLength` | `long`, `medium`, `short` | `medium` |
| `precision`, `timePrecision` | `hour`, `minute`, `second` | `minute` |
| `timeZoneStyle` | `long`, `short` | No time zone in the text |

These options must stand in the message, not in a variable. All three functions
also have `timeZone` and `calendar`, and the two with a time have `hour12`
(`true` or `false`). These may come from a variable. [Calendars](calendars.md) says which
ones there are, and how to load their names.

```smalltalk
(MessageFormat locale: 'fr' source: 'Fermé le {$day :date fields=month-day-weekday length=long}.')
	format: { 'day' -> (Date year: 2026 month: 12 day: 25) }.
">>> 'Fermé le vendredi 25 décembre.'"
```

The value is a `Date`, `Time` or `DateAndTime`, or a text such as
`2026-01-02T15:04:05+01:00`.

### Time zones

The program says in which time zone it wants to see the dates. A message can
say it too, with `timeZone=|Europe/Paris|`:

```smalltalk
(MessageFormat locale: 'de' source: '{$start :datetime timeZoneStyle=short}')
	timeZone: 'Europe/Paris';
	format: { 'start' -> (DateAndTime fromString: '2026-12-24T17:30:00Z') }.
">>> '24.12.2026, 18:30 MEZ'"
```

Without a time zone, a `DateAndTime` is written with its own offset. A `Date`, a
`Time`, and a text without an offset are never moved to another zone.

The rules of the time zones are read from the files of the system, in
`/usr/share/zoneinfo`. Windows has no such files: unpack the package `tzdata` of
a Linux distribution, and give its directory:

```smalltalk
MFTimeZoneFiles default: (MFTimeZoneFiles on: 'zoneinfo' asFileReference)
```

## Ranges

The standard has no ranges. The functions for numbers, currencies, units, dates and
times take the option `pharo:to` with the end of a range, or a value that is a
`MFRange`: see [Ranges](ranges.md).

```smalltalk
(MessageFormat locale: 'en' source: '{$low :integer pharo:to=$high} files')
	format: { ('low' -> 3). ('high' -> 5) }.
">>> '3–5 files'"
```

## Relative times and lists

The standard has no functions for these two, so ours have a namespace:

- `:pharo:relativeTime` writes "3 days ago" and "yesterday": see
  [Relative times](relative-times.md).
- `:pharo:list` writes "Anna, Ben, and Carla": see [Lists](lists.md).

## Your own functions

A function has a name with a namespace, so that a later standard cannot take the
same name. Add it to a copy of the standard functions:

```smalltalk
functions := MFFunctionRegistry standard copy.
functions at: 'my:initials' put: [ :person |
	String streamContents: [ :stream |
		person substrings do: [ :each | stream nextPut: each first; nextPut: $. ] ] ].

(MessageFormat locale: 'en' source: 'Written by {$author :my:initials}')
	functions: functions;
	isolatesDirections: false;
	format: { 'author' -> 'Ada Lovelace' }.
">>> 'Written by A.L.'"
```

The block is given the object of the program, of any class. It answers a string,
a number, a date, or a `MFValue`. A block with two arguments is also given the
`MFFunctionCall`, which knows the options and the language:

```smalltalk
functions := MFFunctionRegistry standard copy.
functions at: 'my:pad' put: [ :value :call |
	value padLeftTo: (call integerAt: 'size' ifAbsent: [ 5 ]) with: $. ].

(MessageFormat locale: 'en' source: '{$name :my:pad size=6}')
	functions: functions;
	isolatesDirections: false;
	format: { 'name' -> 'Ada' }.
">>> '...Ada'"
```

An error in the block becomes an error `function-error`, and the message writes
the placeholder. For more, such as a value that chooses a variant, make a
subclass of `MFFunction`.

A translation chooses functions and options, and nothing more. Only what is in
the registry can run, so do not add a function that a translator must not call.
