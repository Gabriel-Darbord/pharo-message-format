# Benchmarks

`MFBenchmark` measures these times. They are from one run on a laptop with an
arm64 processor, with Pharo 14, on 24 December 2026. The computer did other work
at the same time. Look at the sizes to each other, not at one number.

The messages are in French, and each one is read again and again without a cache:

| Message | Read 100000 times (ms) | Format 100000 times (ms) |
| --- | --- | --- |
| Text only | 331 | 60 |
| A name | 439 | 499 |
| A number | 576 | 2141 |
| A plural | 2742 | 1651 |
| An amount | 870 | 2733 |
| A date and a time | 1643 | 3142 |

A program reads a message once and keeps it. The first time that a language writes
a number or a date, the library also reads a section of the data.

| Load | Time (ms) | Locales in the image | Weight in the image (KiB) |
| --- | --- | --- | --- |
| The root and English | 58 | 125 | 82 |
| French after them | 29 | 171 | 107 |
| All other languages after them | 2556 | 657 | 2078 |

The weight is the one of all data in the image so far, compressed. What messages use is
also there as objects, until `MFLocaleData current flush`.

Measure again in an image that has the group `Tests`:

```smalltalk
MFLocaleData current load: 'fr'.
MFBenchmark new
	run;
	tables
```
