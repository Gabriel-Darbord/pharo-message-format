# Development

## Load all of it

```smalltalk
Metacello new
	baseline: 'MessageFormat';
	repository: 'github://Gabriel-Darbord/pharo-message-format:main/src';
	load: 'all'.
```

The tests need the files of the repository, `data/` and `test-data/` among them.

## The packages

| Package | What it has |
| --- | --- |
| `MessageFormat-Locales` | The data of CLDR, the parents of languages, plural rules, lists |
| `MessageFormat-Numbers` | Decimals, patterns, currencies, units and their conversion, compact forms, ranges, and the reading of numbers |
| `MessageFormat-Dates` | Skeletons and patterns of dates, ranges, calendars, relative times, time zones |
| `MessageFormat-Core` | The parser, the tree, the functions, and the class `MessageFormat` |
| `MessageFormat-Catalogs` | Catalogs of messages and their check |
| `MessageFormat-Inspector` | The panes of the inspector |
| `MessageFormat-DataBuilder` | The builder of `data/` |
| `MessageFormat-Tests` | The tests of the library |
| `MessageFormat-Conformance` | The tests with the data of others, the sample and the benchmarks |

A package needs only the ones above it. `MessageFormat-Core` also needs the group `Normalization` of
[pharo-unicode-segmentation](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation), which puts names and keys in
the normal form C. The baseline loads it at a pinned commit.

## Tests

The tests also run the examples of the class comments and of these pages: `MFDocumentationTest`. A block of code
with the language `smalltalk` is compiled. When a comment such as `">>> 3"` follows a line, the value is compared.

CI runs all tests on Linux with Pharo 13 and 14, and with Pharo 15 in a workflow of its own that no change waits for.
Pharo 15 is in development, and a change there can break something here.

`MFIntlConformanceTest` compares random cases with `Intl`, and the reading of random texts with ICU4J. CI makes the
cases with a pinned Node and a pinned ICU4J, and runs it with Pharo 14. Without the cases the test is skipped. The comparison with `messageformat` is run by hand. See
[Conformance](conformance.md) for both.

## Add a reason for a difference

A test that reads the data of others compares with `compare:with:for:in:` and ends with `assertNoDifferences`. When the
difference comes from the data, name its subject with `explain:because:`. An explanation that no case needs fails
the test too, so old ones do not stay.
