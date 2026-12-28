# Reading numbers

A person types `1 234,50 €` in a form. The program reads it with the format that
would write it:

```smalltalk
MFLocaleData current load: 'fr'.
(MFNumberFormat locale: 'fr') read: '1 234,5'.
">>> (2469/2)"

(MFPercentFormat locale: 'fr') read: '12,5 %'.
">>> (1/8)"

(MFCurrencyFormat locale: 'fr') currency: 'EUR'; read: '1 234,50 €'.
">>> (2469/2)"
```

The answer is exact: an integer or a fraction, and never a `Float`. `0.1` is one
tenth.

## Amounts

`read:` needs a format that knows its currency, and refuses another one. A form
that takes any currency asks for an `MFAmount`, which has the number and the code:

```smalltalk
amount := (MFCurrencyFormat locale: 'en') readAmount: '1,234.50 euros'.
amount number.
">>> (2469/2)"
amount currency.
">>> 'EUR'"
```

The currency is required, before or after the number. The code, the symbol and
the names of the language count, and also the symbols that the parents of the
language have, such as `US$` in English. A format with `display: #never` reads
the number alone.

## Compact numbers

A format in the compact form reads the words of the language, short or long, and
also a number without a word:

```smalltalk
MFLocaleData current load: 'de'.
format := (MFNumberFormat locale: 'de') compact: 'short'; yourself.
format read: '1,2 Mio.'.
">>> 1200000"
format read: '1,2 Millionen'.
">>> 1200000"
format read: '1.200.000'.
">>> 1200000"
```

Percentages and amounts can have this form too: `€1.2M`. Other formats do not
know the words: `1.2M` is an error for them.

## Units

`read:` needs a format that knows its unit. `readMeasure:` takes each unit that
the language has a name for, and answers an `MFMeasure` with the number and the
unit of CLDR:

```smalltalk
(MFUnitFormat locale: 'en') unit: 'kilometer'; read: '3.5 km'.
">>> (7/2)"

measure := (MFUnitFormat locale: 'en') readMeasure: '90 kilometers per hour'.
measure number.
">>> 90"
measure unit.
">>> 'kilometer-per-hour'"
```

- The names of all three widths count, and the international ones such as `km` in
  a language with another script.
- A unit is not converted: a format for kilometers refuses `3 m`. The message
  `asUnit:` of the measure converts it.
- Two names together make a unit too: `3 liters per hour` is 3 of the unit
  `liter-per-hour`, although no language has a name for it. The second name must be one
  unit: `3 g/ppm` is an error, because CLDR has no name for this unit.
- One text can be the name of a unit and also the name of two others together. `5 كم/س` in
  Arabic are kilometers per hour, but the library writes kilometers per siemens in the same
  way. This is an error for `readMeasure:`. Give the format its unit with `unit:` to read it.
- A word can say the number too, as `يومان` in Arabic, which is two days. `-يومان` is
  minus two days. The Hebrew word for one degree also stands for half a degree, so it is
  an error.
- A unit that CLDR has under two names has one answer: `300 Cal` in English are 300
  of the unit `kilocalorie`.
- A format with a `usage` does not read, because its texts can have another unit, or
  two of them.

## When it is no number

A text that is not a number in the language signals an `MFReadError`. A text with
two possible meanings does the same: the library does not guess. `1,23` is no
number in English, and it is not 123 either.

```smalltalk
[ (MFNumberFormat locale: 'en') read: '1,23' ]
	on: MFReadError
	do: [ :error | { error start. error kind } ].
">>> #( 2 #group )"

[ (MFCurrencyFormat locale: 'en') readAmount: '5 kr' ]
	on: MFReadError
	do: [ :error | error description ].
">>> 'At 3: this can be 5 DKK or 5 ISK.'"

[ (MFUnitFormat locale: 'en') readMeasure: '5 mb' ]
	on: MFReadError
	do: [ :error | error description ].
">>> 'At 3: this can be 5 megabit or 5 megabyte.'"

(MFNumberFormat locale: 'en') read: 'twelve' ifError: [ nil ].
">>> nil"
```

`start` is the place of the first character that has no meaning, and one more
than the size when something is missing at the end. The description is in English. A
program that shows its own words takes `kind`. The comment of `MFReadError` lists
the kinds.

## What it accepts

The whole text must be the number. Spaces at its ends do not count.

People do not have all signs of CLDR on their keyboard, so these are the same:

| In CLDR | Also accepted |
| --- | --- |
| The spaces U+00A0 and U+202F | A normal space |
| The minus sign U+2212 | A hyphen, and the other signs that look like it |
| The apostrophe `’`, as in Swiss German | `'` |
| The digits of the language, such as `١٢٣` | 0 to 9, with the signs that CLDR has for them |
| `×10^` before an exponent, with the digits of the language | `×10^` with 0 to 9, `E` or `e` |
| Marks of the writing direction | No marks |

These rules are the same for all languages:

- The group signs can be missing. When there is one, all must be there and at the
  right places: `1234567` and `1,234,567`, but not `1234,567`.
- A group sign after a zero is an error, because `0,123` is a decimal number in
  half of the world.
- Digits of two numbering systems in one number are an error.
- The sign of the number stands directly before the digits or before everything,
  or where the language writes it.
- The currency and the percent sign can stand on the other side, with a space or
  without.
- Capital and small letters are the same when the text has no meaning otherwise:
  `5 eur`. `5 Mb` and `5 MB` are two units, and `5 mb` could be both.
- A text that the format itself writes wins over another meaning: `5 m` are meters
  in the short form of English, and `m` stands for minutes only in the narrow form.
- Spaces beside a slash do not count: `5 km / h` is `5 km/h`. Other spaces in the
  name of a unit must be the ones of the language, so `3 liters  per hour` with two
  spaces is an error.
- Parentheses for a negative amount need `isAccounting: true`.
- Infinity and `NaN` are errors. An exponent can be 1000 at most.

A format with a pattern of the program reads what the pattern writes:

```smalltalk
(MFNumberFormat pattern: '#,##0.0 ''kWh'';(#)' locale: 'en') read: '(1,234.5)'.
">>> (-2469/2)"
```

The options for the digits do not limit what is read: a format with two decimals
also reads three. Check the number afterwards when the program needs a limit.

A format with a `scale` divides by it, exactly. A scale of zero or less is an `MFError`.

[Choices](choices.md#reading-numbers) says why, and
[Conformance](conformance.md#reading-numbers) compares the reader with ICU.
