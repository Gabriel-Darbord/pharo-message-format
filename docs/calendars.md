# Calendars

A date is written in the Gregorian calendar, unless the message or the name of the
language asks for another one. This is also so for the languages of countries that
use another calendar each day, such as Thailand and Iran.

## Load the names

The names and patterns of the other calendars are not in the image at first. Load
the ones that the program needs. They count for all languages that are in the image,
and for the ones that come later:

```smalltalk
MFLocaleData current loadCalendar: 'japanese'.
MFLocaleData current loadCalendar: #( 'hebrew' 'persian' )
```

A date in a calendar that is not loaded is an error `unsupported-operation`. Its text
says what to load, and the date is written in the Gregorian calendar.

## Write a date

The option `calendar` is the one of the standard:

```smalltalk
#( 'en' 'fr' 'he' ) collect: [ :each |
	(MessageFormat locale: each source: '{|2026-07-01| :date calendar=hebrew length=long}')
		isolatesDirections: false;
		format ].
">>> #( '16 Tamuz 5786' '16 tamouz 5786 A. M.' '16 בתמוז 5786' )"

#( 'en' 'ja' 'de' ) collect: [ :each |
	(MessageFormat locale: each source: '{|2026-07-01| :date calendar=japanese length=long}') format ].
">>> #( 'July 1, 8 Reiwa' '令和8年7月1日' '1. Juli 8 Reiwa' )"
```

The name of a language can have the calendar too, with the extension `ca`. Then all
dates of the message are in it:

```smalltalk
#( 'th-u-ca-buddhist' 'fa-u-ca-persian' 'en-u-ca-islamic-umalqura' ) collect: [ :each |
	(MessageFormat locale: each source: '{|2026-07-01| :date length=long}')
		isolatesDirections: false;
		format ].
">>> #( '1 กรกฎาคม 2569' '۱۰ تیر ۱۴۰۵' 'Muharram 16, 1448 AH' )"
```

[Ranges](ranges.md) of dates work in all calendars.

## Convert a date

This needs no names, and works for all calendars without loading:

```smalltalk
((MFCalendar named: 'hebrew') dateOf: (Date year: 2024 month: 4 day: 23)) printString.
">>> 'a MFCalendarDate(hebrew 5784-M07-15)'"

((MFCalendar named: 'persian') year: 1405 month: 1 day: 1) asDate = (Date year: 2026 month: 3 day: 21).
">>> true"
```

Some calendars have leap months. The code of a month says which one is meant:
`M05L` is the leap month after the fifth one.

```smalltalk
((MFCalendar named: 'hebrew') year: 5784 monthCode: 'M05L' day: 14) asDate = (Date year: 2024 month: 2 day: 23).
">>> true"
```

## The calendars

| Name | Calendar | How it is computed |
| --- | --- | --- |
| `gregory` | Gregorian, for all years | A rule |
| `buddhist` | Thai solar calendar | The Gregorian one with other years |
| `japanese` | Japanese, with the eras from Meiji on, and the Gregorian ones before | The Gregorian one with the eras of CLDR |
| `roc` | Minguo, of Taiwan | The Gregorian one with other years |
| `persian` | Persian | A cycle of 33 years, which is right until 2123 |
| `indian` | Indian national calendar | A rule |
| `coptic`, `ethiopic`, `ethioaa` | Coptic, Ethiopian, and Ethiopian with the years of Amete Alem | A rule |
| `hebrew` | Hebrew | A rule |
| `islamic-civil`, `islamic-tbla` | Islamic, by a table of 30 years, from a Friday or a Thursday | A rule |
| `islamic-umalqura` | Islamic, of Saudi Arabia | A table for the years 1300 to 1600 (1882 to 2174), and `islamic-civil` outside them |
| `chinese`, `dangi` | Chinese and Korean lunar calendars | The positions of the sun and the moon |

The Chinese and Korean calendars follow the computation of ICU. Far from today they can
be different from what a country decides or has used.

These are refused, with an error that says so:

- `islamic` and `islamic-rgsa`: a month starts when people see the moon, and no rule
  can say when. Choose one of the three Islamic calendars above.
- `iso8601`, and any other name. `MFCalendar names` lists the ones that work.
