"
I am a day as a calendar names it: a year, a MFCalendarMonth and the day of the month.

```
((MFCalendar named: 'hebrew') dateOf: (Date year: 2024 month: 4 day: 23)) printString
"">>> 'a MFCalendarDate(hebrew 5784-M07-15)'""
```

`asDate` goes back to the date of Pharo.

`year` counts the years of the calendar without a gap, and can be 0 or less. `yearOfEra` is the number that people write, together with the `era`.
"
Class {
	#name : 'MFCalendarDate',
	#superclass : 'Object',
	#instVars : [
		'calendar',
		'year',
		'month',
		'day'
	],
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'instance creation' }
MFCalendarDate class >> calendar: aCalendar year: aYear month: aMonth day: aDay [

	^ self new
		  setCalendar: aCalendar
		  year: aYear
		  month: aMonth
		  day: aDay;
		  yourself
]

{ #category : 'comparing' }
MFCalendarDate >> = anObject [

	^ self class = anObject class and: [ calendar name = anObject calendar name and: [ self julianDay = anObject julianDay ] ]
]

{ #category : 'converting' }
MFCalendarDate >> asDate [
	"The date of Pharo, in the Gregorian calendar. As all dates that a program makes with `Date year:month:day:`, it is in the time zone of the image."

	| date |
	date := Date julianDayNumber: self julianDay.
	^ Date year: date year month: date monthIndex day: date dayOfMonth
]

{ #category : 'accessing' }
MFCalendarDate >> calendar [

	^ calendar
]

{ #category : 'accessing' }
MFCalendarDate >> day [
	"The day of the month."

	^ day
]

{ #category : 'accessing' }
MFCalendarDate >> era [
	"The key of my era in the data of CLDR, a number as a String. nil for a calendar without eras."

	^ calendar eraOf: self
]

{ #category : 'comparing' }
MFCalendarDate >> hash [

	^ self julianDay hash
]

{ #category : 'accessing' }
MFCalendarDate >> julianDay [

	^ month firstDay + day - 1
]

{ #category : 'accessing' }
MFCalendarDate >> month [
	"A MFCalendarMonth."

	^ month
]

{ #category : 'printing' }
MFCalendarDate >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: calendar name;
		space;
		print: year;
		nextPut: $-;
		nextPutAll: month code;
		nextPut: $-;
		nextPutAll: (day printPaddedWith: $0 to: 2);
		nextPut: $)
]

{ #category : 'initialization' }
MFCalendarDate >> setCalendar: aCalendar year: aYear month: aMonth day: aDay [

	calendar := aCalendar.
	year := aYear.
	month := aMonth.
	day := aDay
]

{ #category : 'accessing' }
MFCalendarDate >> year [
	"The year, counted without a gap. In a calendar without a count of years it is the one of the Gregorian calendar in which my year starts."

	^ year
]

{ #category : 'accessing' }
MFCalendarDate >> yearOfCycle [
	"The place of my year in the cycle of 60 years of the Chinese calendar."

	^ year - 4 \\ 60 + 1
]

{ #category : 'accessing' }
MFCalendarDate >> yearOfEra [
	"The year that people write."

	^ calendar yearOfEraOf: self
]
