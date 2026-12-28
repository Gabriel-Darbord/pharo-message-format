# Licences of what comes from somewhere else

The code of this repository is under the MIT licence, in [LICENSE](../LICENSE). These parts keep their own licence, the Unicode License V3:

| Here | From | Version | Licence |
| --- | --- | --- | --- |
| `data/` | [cldr-json](https://github.com/unicode-org/cldr-json), made smaller by `MFDataBuilder` | CLDR 49.1.0 | [unicode-cldr-json.txt](unicode-cldr-json.txt) |
| the sections `unitConversions` and `unitPreferences` of `data/supplemental.jsonl`, the signs and patterns of digits that a language does not use in `data/`, and `test-data/cldr/` | [CLDR](https://github.com/unicode-org/cldr), `common/supplemental/units.xml`, `common/main`, `common/testData/units`, and `UnitConverter.java` of its tools for the scale of Beaufort | release 49.1 | [unicode-cldr.txt](unicode-cldr.txt) |
| the section `ummAlQura` of `data/supplemental.jsonl`, and the computation in `MFAstronomer` and `MFChineseCalendar` | [ICU](https://github.com/unicode-org/icu), `islamcal.cpp`, `astro.cpp`, `chnsecal.cpp` and `dangical.cpp` | tag `release-78.3` | [unicode-icu.txt](unicode-icu.txt) |
| `test-data/icu/` | [ICU](https://github.com/unicode-org/icu), `icu4c/source/test/testdata` | tag `release-78.3` | [unicode-icu.txt](unicode-icu.txt) |
| `test-data/message-format-wg/` | [message-format-wg](https://github.com/unicode-org/message-format-wg/tree/LDML48.2/test) | tag `LDML48.2` | [unicode-message-format-wg.txt](unicode-message-format-wg.txt) |
| `test-data/conformance/` | [conformance](https://github.com/unicode-org/conformance), directory `testgen` | commit `5e4ef35` | [unicode-conformance.txt](unicode-conformance.txt) |

The library needs only `data/` when it runs.
