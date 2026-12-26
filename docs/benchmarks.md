# Benchmarks

`MFBenchmark` measures these times. They are from one run on a laptop with an
arm64 processor, with Pharo 14, on 26 December 2026. The computer did other work
at the same time. Look at the sizes to each other, not at one number.

The messages are in French, and each one is read again and again without a cache:

| Message | Read 100000 times (ms) | Format 100000 times (ms) |
| --- | --- | --- |
| Text only | 329 | 70 |
| A name | 458 | 481 |
| A number | 544 | 2221 |
| A plural | 2570 | 1716 |
| An amount | 833 | 2613 |
| A date and a time | 1521 | 2980 |

A program reads a message once and keeps it. The first time that a language writes
a number or a date, the library also reads a section of the data.

| Load | Time (ms) | Locales in the image | Weight in the image (KiB) |
| --- | --- | --- | --- |
| The root and English | 66 | 125 | 94 |
| French after them | 29 | 171 | 121 |
| All other languages after them | 2493 | 657 | 2296 |

The weight is the one of all data in the image so far, compressed. What messages use is
also there as objects, until `MFLocaleData current flush`.

## What each part weighs

The weight of the data in the image, compressed, for English alone, for English and French, and for
all languages:

| Part | English (KiB) | English and French (KiB) | All languages (KiB) |
| --- | --- | --- | --- |
| Relative times | 1.7 | 2.5 | 103.7 |
| Lists | 0.4 | 0.6 | 21.3 |
| Ranges | 4.0 | 5.2 | 70.3 |
| Conversion of units | 4.6 | 4.6 | 4.6 |
| Rules of the calendars | 1.0 | 1.0 | 1.0 |

A program that writes no date in another calendar carries nothing more. The names and patterns of the
calendars come only with `MFLocaleData current loadCalendar: 'hebrew'`:

| Part | English (KiB) | English and French (KiB) | All languages (KiB) |
| --- | --- | --- | --- |
| Patterns that all calendars share, once | 5.6 | 7.2 | 127.0 |
| `buddhist` | 0.4 | 1.0 | 75.5 |
| `chinese` | 4.6 | 5.5 | 72.5 |
| `coptic` | 0.3 | 0.8 | 12.0 |
| `dangi` | 4.5 | 5.4 | 71.8 |
| `ethiopic` | 0.2 | 0.6 | 12.2 |
| `hebrew` | 1.9 | 2.3 | 16.7 |
| `indian` | 0.3 | 0.7 | 16.0 |
| `islamic` | 2.6 | 3.0 | 25.8 |
| `japanese` | 4.4 | 5.0 | 79.1 |
| `persian` | 0.2 | 0.6 | 13.2 |
| `roc` | 0.5 | 1.0 | 73.8 |

The signs and patterns for digits that a language does not use by default are in the same section as its
other numbers. They add about 10 KiB for all languages, and almost nothing for English.

Measure again in an image that has the group `Tests`:

```smalltalk
MFLocaleData current load: 'fr'.
MFBenchmark new
	run;
	tables
```
