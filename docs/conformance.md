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
- `pluralRanges.xml`: the plural form of a range such as "1–3". The library has no ranges.

## Intl, at random

`checks/intl-cases.mjs` makes random cases with what `Intl` answers in Node: plural form, ordinal,
number, percent, currency, unit and date, with random values and options, over all languages that
both have. Plurals, numbers, currencies and units also come in the compact, scientific and engineering
forms, and all numbers in the digits of other numbering systems. `MFIntlComparison` reads the cases. Node 26
has ICU 78.3, whose data is the one of CLDR 48.2, so our side runs with that data too.

The last runs:

| Seed | Cases | Differences without a reason |
| --- | --- | --- |
| 51 | 129,981 | 0 |
| 2026 | 129,982 | 0 |
| 7 | 299,960 | 0 |

They cover 563 locales. These are the reasons for the other differences, and how often they come in the
first run:

| Reason | Cases |
| --- | --- |
| V8 writes a plain space in the place of U+202F, before PM | 6,596 |
| ICU has no zone names before 1970 | 1,124 |
| ICU keeps signs with the pattern that a currency has of its own: the euro in English, the lira in Turkish | 531 |
| The JSON of CLDR lacks the signs and patterns of a language for digits that it does not use | 125 |
| ICU searches plural rules by cutting the name, not by the parents of CLDR | 68 |
| ICU writes the unit `percent` as a percent, not with the pattern of the unit | 49 |
| ICU tries the plural rule of `many` before the one of `one`. With a negative exponent, French and Portuguese fit both | 49 |
| ICU writes all currencies in `pt-CV` with the signs of the escudo: 1$50 € | 30 |
| ICU takes the names of `sr-Cyrl-ME` from `sr-Latn-ME` | 27 |
| The files of ICU for `fr-ML` lack the pattern that joins a date and a time | 21 |
| JavaScript drops the rounding of compact forms when `roundingPriority` stands alone | 9 |
| ICU chooses the word after a compact number from the whole number, not from its rounded digits: 762,194 and not 762,000 for "762K" | 4 |
| The files of ICU lack the long compact forms that `ast`, `ps` and `wo` get from the root | 4 |
| ICU always writes the name of a currency after the amount in Burmese | 4 |
| ICU chooses the plural of a number over 2^53 from a float | 2 |
| When twelve hours are asked for, JavaScript counts from 12 to 11, and CLDR from 0 to 11 in Japanese | 1 |

The other two runs have two more reasons: JavaScript chooses a compact plural in `bs-Cyrl` with the short forms
of `bs`, and ICU writes the symbol beside the name when the currency has a pattern of its own. Each reason is
a method of `MFIntlComparison` with the pragma `reason:kinds:`.

One thing is not compared: how many digits a scientific amount has when nobody asks for a number of them. ICU
and this library keep the digits of the currency, 1.50E0, and JavaScript writes 1.5E0.

Both sides must have the same time zones. `intl-cases.mjs` prints the version that Node has, 2026a in these runs.
Another version of the computer can give a few differences for old dates; `MFTimeZoneFiles default:` takes the
files of the same version, for example from the package [tzdata](https://pypi.org/project/tzdata/).

To run it again:

```bash
scripts/fetch-cldr.sh release 48.2.0
```

```smalltalk
MFDataBuilder new
	source: 'release/cldr' asFileReference;
	unicode: 'release/ucd' asFileReference;
	target: 'release/data' asFileReference;
	build.
data := MFLocaleData on: 'release/data' asFileReference.
'release/locales.txt' asFileReference writeStreamDo: [ :stream |
	data availableNames do: [ :each | stream nextPutAll: each; lf ] ]
```

```bash
node checks/intl-cases.mjs release/locales.txt 130000 51 > release/cases.jsonl
```

```smalltalk
data := MFLocaleData on: 'release/data' asFileReference.
data loadAll.
comparison := MFIntlComparison new.
comparison data: data.
comparison compareFile: 'release/cases.jsonl' asFileReference.
comparison differences.
comparison explained
```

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
