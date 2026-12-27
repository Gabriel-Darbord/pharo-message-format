"
I compare my calendars with the ones of `Intl`, day by day. The program `checks/calendar-days.mjs` writes the file that I read, with one month on each line; `docs/conformance.md` says how to run both.

For each day I convert the Gregorian date to the calendar, compare the era, the year, the month and the day, and convert the result back. The days that differ are in `differences`.

Node writes the eras with their short English names, so I need the data of English with its calendars. The Chinese and the Dangi calendar have no eras.

```
| comparison |
comparison := MFCalendarComparison new
	data: MFAllLanguages current data;
	yourself.
comparison compareLine: '{""calendar"":""hebrew"",""start"":""2024-02-10"",""era"":""AM"",""year"":""5784"",""number"":""6"",""day"":1,""days"":30}'.
comparison counts size
"">>> 30""
```
"
Class {
	#name : 'MFCalendarComparison',
	#superclass : 'Object',
	#instVars : [
		'calendars',
		'counts',
		'differences',
		'locale',
		'eras'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFCalendarComparison >> calendarNamed: aString [

	^ calendars at: aString ifAbsentPut: [ MFCalendar named: aString ]
]

{ #category : 'comparing' }
MFCalendarComparison >> compareDay: aJulianDay to: aMonth day: aDay [

	| calendar date back |
	calendar := self calendarNamed: (aMonth at: 'calendar').
	counts add: calendar name.
	date := calendar dateAtJulianDay: aJulianDay.
	back := calendar year: date year monthCode: date month code day: date day.
	(back julianDay = aJulianDay and: [
			 (self fieldsOf: date) = {
				 (aMonth at: 'era' ifAbsent: [ nil ]).
				 (aMonth at: 'year').
				 (aMonth at: 'number').
				 aDay } ]) ifFalse: [
			differences add: {
					calendar name.
					date asDate.
					date.
					aMonth } ]
]

{ #category : 'comparing' }
MFCalendarComparison >> compareFile: aFileReference [

	aFileReference readStreamDo: [ :stream | [ stream atEnd ] whileFalse: [ self compareLine: stream nextLine ] ]
]

{ #category : 'comparing' }
MFCalendarComparison >> compareLine: aString [
	"One month, or a part of it when the file starts or an era ends inside it."

	| month start |
	month := STONJSON fromString: aString.
	start := (self dateFrom: (month at: 'start')) julianDayNumber.
	0 to: (month at: 'days') - 1 do: [ :offset | self compareDay: start + offset to: month day: (month at: 'day') + offset ]
]

{ #category : 'accessing' }
MFCalendarComparison >> counts [
	"How many days I compared, by calendar."

	^ counts
]

{ #category : 'accessing' }
MFCalendarComparison >> data: aLocaleData [
	"The names of the eras come from there."

	locale := aLocaleData localeNamed: 'en'
]

{ #category : 'private' }
MFCalendarComparison >> dateFrom: aString [

	^ Date readFrom: aString pattern: 'yyyy-mm-dd'
]

{ #category : 'accessing' }
MFCalendarComparison >> differences [
	"For each wrong day an Array with the calendar, the Gregorian date, my date and what Intl says."

	^ differences
]

{ #category : 'private' }
MFCalendarComparison >> eraOf: aCalendarDate [
	"The short English name, or nil in a calendar without eras."

	^ aCalendarDate era ifNotNil: [ :key | (self erasOf: aCalendarDate calendar) at: key ]
]

{ #category : 'private' }
MFCalendarComparison >> erasOf: aCalendar [

	^ eras at: aCalendar name ifAbsentPut: [ ((aCalendar sectionAt: 'dates' in: locale) at: 'eras') at: 'abbreviated' ]
]

{ #category : 'comparing' }
MFCalendarComparison >> fieldsOf: aCalendarDate [
	"The era, the year, the month and the day as `Intl` writes them in English. In the Chinese and the Dangi calendar it has the related Gregorian year, and `bis` for a leap month. The Hebrew leap month has a number of its own."

	| month isChinese |
	month := aCalendarDate month.
	isChinese := #( 'chinese' 'dangi' ) includes: aCalendarDate calendar name.
	^ {
		  (self eraOf: aCalendarDate).
		  (isChinese
			   ifTrue: [ aCalendarDate year ]
			   ifFalse: [ aCalendarDate yearOfEra ]) asString.
		  (isChinese & month isLeap
			   ifTrue: [ month number asString , 'bis' ]
			   ifFalse: [ month number asString ]).
		  aCalendarDate day }
]

{ #category : 'initialization' }
MFCalendarComparison >> initialize [

	super initialize.
	calendars := Dictionary new.
	eras := Dictionary new.
	counts := Bag new.
	differences := OrderedCollection new
]
