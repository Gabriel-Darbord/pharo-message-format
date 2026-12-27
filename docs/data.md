# Languages and their data

The directory `data/` has the data of CLDR 49.1 that messages need, for all its
languages: one file for each locale, and `supplemental.jsonl` for what belongs
to all. A program loads the languages that it wants, and they stay in the image.
A program that is delivered as an image does not need the files.

## Load a language

```smalltalk
MFLocaleData current load: 'fr'.
MFLocaleData current load: #( 'ar' 'pt-BR' ).
MFLocaleData current loadAll
```

- `fr` brings all its regions, such as `fr-CA`. `fr-CA` brings only itself and
  its parents.
- The baseline loads English.
- A message in a language of CLDR that is not loaded signals `MFMissingData`. It
  says what to load.
- A message in a language that CLDR does not have uses the root, which has no
  names of any language.

The text of the files stays compressed in the image. The library reads a section
when a message needs it, and `flush` forgets what it read.
[Benchmarks](benchmarks.md) says what this weighs.

## Load a calendar

The Gregorian calendar is always there. The names and patterns of [another
calendar](calendars.md) are read only when the program asks for them. They count for the
languages that are loaded, and for the ones that come later:

```smalltalk
MFLocaleData current loadCalendar: 'hebrew'.
MFLocaleData current loadCalendar: #( 'japanese' 'persian' ).
MFLocaleData current loadAllCalendars
```

## The parents of a language

A language falls back to its parent as CLDR says, not only by cutting its name:
`es-MX` has the parents `es-419` and `es`, `en-AU` has `en-001` and `en`, and
`zh-Hant` does not fall back to `zh`, which is written in another script. The
list of a locale starts with the locale itself:

```smalltalk
(MFLocale named: 'es-MX') parentNames asArray.
">>> #( 'es-MX' 'es-419' 'es' 'root' )"

(MFLocale named: 'zh-TW') dataName.
">>> 'zh-Hant'"
```

A name can have extensions: `nu` for the digits, `hc` for the hours,
[`ca`](calendars.md) for the calendar, and [`mu`, `ms` and `rg`](units.md#which-reader) for the units.

```smalltalk
(MessageFormat locale: 'ar-u-nu-arab' source: '{1234.5 :number}') format size.
">>> 9"

(MessageFormat locale: 'en-u-hc-h23' source: '{|2026-01-02T15:04:05| :time}') format.
">>> '15:04'"
```

## Where the files are

The library finds `data/` beside the source that it was loaded from. When the
files are somewhere else, or were copied into an application, say so:

```smalltalk
MFLocaleData defaultDirectory: '/path/to/data' asFileReference
```

## Make the data from another release

`MFDataBuilder` makes the files from
[cldr-json](https://github.com/unicode-org/cldr-json) and the Unicode character
database. cldr-json leaves out what a language has for digits that it does not
use, which patterns a calendar has itself, and the units. These come from the XML of
[CLDR](https://github.com/unicode-org/cldr) itself, and the scale of Beaufort from its
tools, at the same release.

One table is not in CLDR: the lengths of the months of the Umm al-Qura calendar. It comes
from the source of [ICU](https://github.com/unicode-org/icu), at a pinned version. Only the
builder reads it, and no part of ICU is needed to write a date.

Fetch all, at a version whose checksum the script knows:

```bash
scripts/fetch-cldr.sh /path/to/release 49.1.0
```

Then evaluate in an image that has the group `Tools`:

```smalltalk
MFDataBuilder new
	source: '/path/to/release/cldr' asFileReference;
	unicode: '/path/to/release/ucd' asFileReference;
	target: 'data' asFileReference;
	build
```

The builder removes the files of locales that the release does not have, and
keeps `LICENSE`. The tests of the conformance data then say what changed: see
[Conformance](conformance.md).

Each line of a file is one section in JSON, such as `numbers` or `dates`. A
section holds only what is different from the parent of the locale. The value
`null` says that the parent has something here, and this locale has not.
