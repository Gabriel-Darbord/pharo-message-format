# Relative times

A relative time says how far away a date is: "3 days ago", "in 2 hours",
"yesterday".

```smalltalk
#( 'en' 'fr' 'ja' ) collect: [ :each |
	(MFRelativeTimeFormat locale: each) format: -3 unit: 'day' ].
">>> #( '3 days ago' 'il y a 3 jours' '3 日前' )"
```

A number below zero is in the past, and so is -0. The units are `year`,
`quarter`, `month`, `week`, `day`, `hour`, `minute` and `second`.

| Setting | Values | Without it |
| --- | --- | --- |
| `numeric:` | `#always` writes a number, `#auto` a word where the language has one | `#always` |
| `width:` | `'long'`, `'short'`, `'narrow'` | `'long'` |

```smalltalk
#( 'en' 'fr' 'ar' ) collect: [ :each |
	(MFRelativeTimeFormat locale: each) numeric: #auto; format: -1 unit: 'day' ].
">>> #( 'yesterday' 'hier' 'أمس' )"

#( 'en' 'fr' 'pl' ) collect: [ :each |
	(MFRelativeTimeFormat locale: each) width: 'narrow'; format: 3 unit: 'hour' ].
">>> #( 'in 3h' '+3 h' 'za 3 g.' )"
```

The words of a language are for whole numbers near zero. Which ones there are
depends on the language: German has "vorgestern" for -2 days, and English has no
word for it.

## The unit from two dates

`MFRelativeTime from:to:` chooses the unit. The first date is mostly now.

```smalltalk
MFRelativeTime from: (Date year: 2026 month: 12 day: 25) to: (Date year: 2026 month: 12 day: 11).
">>> MFRelativeTime number: -2 unit: 'week'"
```

It takes the largest unit that is there at least once, and cuts the rest:

| Distance | Unit |
| --- | --- |
| Less than a minute | `second` |
| Less than an hour | `minute` |
| Less than 24 hours | `hour` |
| Less than 7 days of the calendar | `day` |
| Less than a whole month | `week` |
| Less than 12 months | `month` |
| More | `year` |

- From 24 hours on, the days of the calendar count. Monday at 23:00 and
  Wednesday at 01:00 are 2 days apart.
- A month is whole when the day of the month is reached. From 31 January to
  28 February there are 4 weeks.
- Quarters are never chosen.
- The days are the ones in the time zone of the first date. When only one of the
  two dates has a time zone, the clock of the other one is read in that zone.
- When one of the two dates has no time, only the days count.

CLDR and `Intl` have no rule for this, so the rule is our own. A program with
another rule gives the number and the unit itself.

## In a message

The standard has no function for relative times. `:pharo:relativeTime` is our
own, so its name has a namespace. Its value is a number with the option `unit`, a
`MFRelativeTime`, or a date.

| Option | Values | Without it |
| --- | --- | --- |
| `unit` | One of the units above, for a number | An error `bad-operand` |
| `from` | For a date: the moment from which it is counted | Now |
| `numeric` | `always`, `auto` | `always` |
| `style` | `long`, `short`, `narrow` | `long` |
| `pharo:numberingSystem` | A name of CLDR, such as `arab` | The digits of the language |

```smalltalk
(MessageFormat locale: 'en' source: 'Changed {$days :pharo:relativeTime unit=day numeric=auto}.')
	format: { 'days' -> -1 }.
">>> 'Changed yesterday.'"

(MessageFormat locale: 'fr' source: '{$day :pharo:relativeTime from=$today}') format: {
		('day' -> (Date year: 2026 month: 12 day: 11)).
		('today' -> (Date year: 2026 month: 12 day: 25)) }.
">>> 'il y a 2 semaines'"

(MessageFormat locale: 'pl' source: '{$weeks :pharo:relativeTime unit=week}') format: { 'weeks' -> -2 }.
">>> '2 tygodnie temu'"
```
