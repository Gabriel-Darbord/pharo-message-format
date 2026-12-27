# Ranges

A range has two ends. What both ends share is written once, and the name of a unit
has the form that the language wants for a range.

The texts have the spaces of CLDR. Some of them are thin (U+2009) or do not break
(U+00A0 and U+202F).

## Numbers, currencies and units

```smalltalk
#( 'en' 'es' 'ja' ) collect: [ :each | (MFNumberFormat locale: each) formatFrom: 3 to: 5 ].
">>> #( '3–5' '3-5' '3～5' )"

#( 'en' 'fr' 'pl' ) collect: [ :each |
	(MFUnitFormat locale: each) unit: 'meter'; display: 'long'; formatFrom: 1 to: 2 ].
">>> #( '1–2 meters' '1–2 mètres' '1–2 metry' )"

#( 'en' 'fr' 'de' ) collect: [ :each |
	(MFCurrencyFormat locale: each) currency: 'EUR'; formatFrom: 3 to: 5 ].
">>> #( '€3.00 – €5.00' '3,00–5,00 €' '3,00–5,00 €' )"
```

Two numbers that look the same after the rounding are written as one number that is
not exact: `~3`.

## Dates and times

The language has a pattern for the greatest field that is different: the year, the
month, the day or the hour. [Skeletons](https://www.unicode.org/reports/tr35/tr35-dates.html#availableFormats_appendItems)
such as `yMMMMd` name the fields to show.

```smalltalk
#( 'en' 'fr' 'de' ) collect: [ :each |
	(MFDateRangeFormat locale: (MFLocale named: each) skeleton: 'yMMMMd')
		textFrom: (MFMoment readFrom: '2026-01-10')
		to: (MFMoment readFrom: '2026-01-12') ].
">>> #( 'January 10 – 12, 2026' '10–12 janvier 2026' '10.–12. Januar 2026' )"
```

Two dates that look the same are written once.

## In a message

A program gives a `MFRange`. The functions for numbers, currencies, units, dates and
times take it:

```smalltalk
#( 'en' 'fr' 'ja' ) collect: [ :each |
	(MessageFormat locale: each source: '{$stay :date length=long}') format: {
			'stay' -> (MFRange from: (Date year: 2026 month: 1 day: 10) to: (Date year: 2026 month: 1 day: 12)) } ].
">>> #( 'January 10 – 12, 2026' '10–12 janvier 2026' '2026/01/10～2026/01/12' )"
```

A message can make a range from two variables, with the option `pharo:to`. The
standard has no ranges, so this option has a namespace:

```smalltalk
(MessageFormat locale: 'en' source: '{$low :currency currency=EUR pharo:to=$high}')
	format: { ('low' -> 3). ('high' -> 5) }.
">>> '€3.00 – €5.00'"
```

A range chooses its variant with the plural form of a range. In Slovenian 1–101
has the form `few`, although 101 alone has `one`:

```smalltalk
(MessageFormat locale: 'sl' source: '.input {$days :number}
.match $days
one {{{$days} dan}}
two {{{$days} dneva}}
few {{{$days} dnevi}}
*   {{{$days} dni}}') format: { 'days' -> (MFRange from: 1 to: 101) }.
">>> '1–101 dnevi'"
```

An `exact` key such as `1` is never chosen for a range.
