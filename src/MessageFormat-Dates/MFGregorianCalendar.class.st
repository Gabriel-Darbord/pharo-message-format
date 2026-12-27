"
I am the calendar of most countries. I also serve the calendars that have its months and days, and count only the years from another start, see my subclasses.

I use the rules of today for all years, also for the ones before 1582.
"
Class {
	#name : 'MFGregorianCalendar',
	#superclass : 'MFCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFGregorianCalendar class >> ownNames [

	^ #( 'gregory' )
]

{ #category : 'converting' }
MFGregorianCalendar >> dateAtJulianDay: aNumber [
	"Pharo knows the date, so only one month is made and not a whole year."

	| date month |
	date := Date julianDayNumber: aNumber.
	month := MFCalendarMonth number: date monthIndex firstDay: aNumber - date dayOfMonth + 1 length: date daysInMonth.
	^ MFCalendarDate
		  calendar: self
		  year: date year + self yearShift
		  month: month
		  day: date dayOfMonth
]

{ #category : 'accessing' }
MFGregorianCalendar >> eraOf: aCalendarDate [
	"1 is after Christ and 0 before."

	^ aCalendarDate year > 0
		  ifTrue: [ '1' ]
		  ifFalse: [ '0' ]
]

{ #category : 'computing' }
MFGregorianCalendar >> firstDayOfYear: aYear [

	^ (Date year: aYear - self yearShift month: 1 day: 1) julianDayNumber
]

{ #category : 'computing' }
MFGregorianCalendar >> lengthsOfYear: aYear [

	^ (1 to: 12) collect: [ :month | Month daysInMonth: month forYear: aYear - self yearShift ]
]

{ #category : 'computing' }
MFGregorianCalendar >> yearNear: aNumber [

	^ (Date julianDayNumber: aNumber) year + self yearShift
]

{ #category : 'accessing' }
MFGregorianCalendar >> yearOfEraOf: aCalendarDate [
	"The year before 1 is 1 before Christ."

	| year |
	year := aCalendarDate year.
	^ year > 0
		  ifTrue: [ year ]
		  ifFalse: [ 1 - year ]
]

{ #category : 'accessing' }
MFGregorianCalendar >> yearShift [
	"How many years my count is ahead of the Gregorian one."

	^ 0
]
