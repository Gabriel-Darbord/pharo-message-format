"
I am the letter `Y` of a pattern as ICU reads it: the year of the week, counted with the years of the Gregorian calendar when the calendar has the same months. CLDR 48 has the letter by mistake in a pattern of the generic calendar in Burmese, `GGGGG dd/MM/Y`, and CLDR 49 has `y` there.

I am used for the habit `weekYears` of MFIntlDateRangeFormat.

```smalltalk
year := MFIntlWeekYearField new setSymbol: $Y length: 1; yourself.
format := MFDateFormat
	locale: (MFLocale named: 'en')
	pattern: (MFDatePattern items: { year })
	calendar: (MFCalendar named: 'gregory').
format textFor: ((MFMoment readFrom: '2025-12-31T12:00:00Z') inZone: (MFTimeZone named: 'UTC'))
"">>> '2026'""
```
"
Class {
	#name : 'MFIntlWeekYearField',
	#superclass : 'MFYearField',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIntlWeekYearField class >> symbols [
	"None, so that a pattern that is read never gets me."

	^ ''
]

{ #category : 'writing' }
MFIntlWeekYearField >> textFor: aMoment in: aFormat [
	"In Myanmar a week starts on Sunday, and belongs to the year of its Saturday. The Julian day 5 was a Saturday."

	| date calendar saturday year |
	date := aMoment calendarDate.
	calendar := (#( 'buddhist' 'japanese' 'roc' ) includes: date calendar name)
		            ifTrue: [ MFCalendar named: 'gregory' ]
		            ifFalse: [ date calendar ].
	saturday := date julianDay + (5 - date julianDay \\ 7).
	year := (calendar dateAtJulianDay: saturday) year.
	^ aFormat
		  digits: (length = 2
				   ifTrue: [ year \\ 100 ]
				   ifFalse: [ year ])
		  width: length
]
