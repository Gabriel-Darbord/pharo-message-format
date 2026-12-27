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
| `×10^` before an exponent | `E` or `e` |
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
  `5 eur`.
- Parentheses for a negative amount need `isAccounting: true`.
- Infinity and `NaN` are errors. An exponent can be 1000 at most.

A format with a pattern of the program reads what the pattern writes:

```smalltalk
(MFNumberFormat pattern: '#,##0.0 ''kWh'';(#)' locale: 'en') read: '(1,234.5)'.
">>> (-2469/2)"
```

The options for the digits do not limit what is read: a format with two decimals
also reads three. Check the number afterwards when the program needs a limit.

[Choices](choices.md#reading-numbers) says why, and
[Conformance](conformance.md#reading-numbers) compares the reader with ICU.
