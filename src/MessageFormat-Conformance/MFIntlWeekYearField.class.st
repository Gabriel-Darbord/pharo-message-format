"
I am the letter `Y` of a pattern as ICU reads it: the year of the week, counted with the years of the Gregorian calendar when the calendar has the same months. So 30 December 2024 is in 2025.

CLDR 48 has the letter by mistake in patterns without a week, and CLDR 49 has `y` there. The languages are Burmese and Telugu in the generic calendar, Gaelic, Sardinian and German of Switzerland in the Gregorian one, and Colognian in both.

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
	"The region says with which day a week starts. In the regions of the languages with this letter, a week from Sunday belongs to the year of its last day, and a week from Monday to the one of its fourth day."

	| date calendar place day year |
	date := aMoment calendarDate.
	calendar := (#( 'buddhist' 'japanese' 'roc' ) includes: date calendar name)
		            ifTrue: [ MFCalendar named: 'gregory' ]
		            ifFalse: [ date calendar ].
	place := aFormat numberOfWeekday: aMoment weekday.
	day := (aFormat numberOfWeekday: 1) = 1
		       ifTrue: [ 7 ]
		       ifFalse: [ 4 ].
	year := (calendar dateAtJulianDay: date julianDay + day - place) year.
	^ aFormat
		  digits: (length = 2
				   ifTrue: [ year \\ 100 ]
				   ifFalse: [ year ])
		  width: length
]
