# Data of the tests

The files of the Unicode project are copies. Nothing in them was changed. Their licences are in [licenses](../licenses).

| Directory | What it holds | Where it comes from |
| --- | --- | --- |
| `message-format-wg` | The official cases of Unicode MessageFormat | [message-format-wg](https://github.com/unicode-org/message-format-wg/tree/LDML48.2/test), tag `LDML48.2` |
| `conformance/icu78` | Plurals, ordinals, plurals of ranges, number patterns and number skeletons | [conformance](https://github.com/unicode-org/conformance), commit `5e4ef35`, for ICU 78 |
| `conformance/icu79` | Tables of currencies and decimals in many languages | the same commit, for ICU 79 |
| `cldr/units` | Conversions of units, and the units that fit a region or a locale | [CLDR](https://github.com/unicode-org/cldr/tree/release-49-1/common/testData/units), tag `release-49-1` |
| `icu` | Numbers written and read, in many patterns | [ICU](https://github.com/unicode-org/icu/blob/release-78.3/icu4c/source/test/testdata/numberformattestspecification.txt), tag `release-78.3` |

`sample.json` is our own: `checks/sample.mjs` writes it, with what the npm package `messageformat` and `Intl` answer for the messages of [examples](../examples).

[docs/conformance.md](../docs/conformance.md) says what the tests read, what is left out, and why a result can be different.
