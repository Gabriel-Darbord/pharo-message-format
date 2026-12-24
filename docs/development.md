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
| `MessageFormat-Locales` | The data of CLDR, the parents of languages, plural rules |
| `MessageFormat-Numbers` | Decimals, patterns, currencies, units, compact forms |
| `MessageFormat-Dates` | Skeletons and patterns of dates, time zones |
| `MessageFormat-Core` | The parser, the tree, the functions, and the class `MessageFormat` |
| `MessageFormat-Catalogs` | Catalogs of messages and their check |
| `MessageFormat-Inspector` | The panes of the inspector |
| `MessageFormat-DataBuilder` | The builder of `data/` |
| `MessageFormat-Tests` | The tests of the library |
| `MessageFormat-Conformance` | The tests with the data of others, the sample and the benchmarks |

A package needs only the ones above it.

## Tests

The tests also run the examples of the class comments and of these pages: `MFDocumentationTest`. A block of code
with the language `smalltalk` is compiled. When a comment such as `">>> 3"` follows a line, the value is compared.

CI runs all tests on Linux with Pharo 13 and 14, and with Pharo 15 in a workflow of its own that no change waits for.
Pharo 15 is in development, and a change there can break something here.

The comparisons with `Intl` and `messageformat` at random need Node, and are run by hand: see
[Conformance](conformance.md).

## Add a reason for a difference

A test that reads the data of others compares with `compare:with:for:in:` and ends with `assertNoDifferences`. When the
difference comes from the data, name its subject with `explain:because:`. An explanation that no case needs fails
the test too, so old ones do not stay.
