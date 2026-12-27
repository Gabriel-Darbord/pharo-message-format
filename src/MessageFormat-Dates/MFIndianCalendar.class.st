"
I am the national calendar of India. My years count from the Saka era, 78 years after the ones of the Gregorian calendar, and start on 22 March, or on 21 March in a leap year.

```
((MFCalendar named: 'indian') dateOf: (Date year: 2026 month: 3 day: 22)) printString
"">>> 'a MFCalendarDate(indian 1948-M01-01)'""
```
"
Class {
	#name : 'MFIndianCalendar',
	#superclass : 'MFCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFIndianCalendar class >> ownNames [

	^ #( 'indian' )
]

{ #category : 'computing' }
MFIndianCalendar >> firstDayOfYear: aYear [

	| gregorianYear |
	gregorianYear := aYear + 78.
	^ (Date year: gregorianYear month: 3 day: ((Year isLeapYear: gregorianYear)
			    ifTrue: [ 21 ]
			    ifFalse: [ 22 ])) julianDayNumber
]

{ #category : 'computing' }
MFIndianCalendar >> lengthsOfYear: aYear [

	| first |
	first := (Year isLeapYear: aYear + 78)
		         ifTrue: [ 31 ]
		         ifFalse: [ 30 ].
	^ { first } , #( 31 31 31 31 31 30 30 30 30 30 30 )
]

{ #category : 'computing' }
MFIndianCalendar >> yearNear: aNumber [

	^ (Date julianDayNumber: aNumber) year - 78
]
