"
I am the calendar of the Coptic church: twelve months with 30 days, and a thirteenth one with the five or six days that are left. Every fourth year is a leap year.

```
((MFCalendar named: 'coptic') dateOf: (Date year: 2026 month: 9 day: 11)) printString
"">>> 'a MFCalendarDate(coptic 1743-M01-01)'""
```
"
Class {
	#name : 'MFCopticCalendar',
	#superclass : 'MFCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFCopticCalendar class >> ownNames [

	^ #( 'coptic' )
]

{ #category : 'accessing' }
MFCopticCalendar >> eraOf: aCalendarDate [

	^ '1'
]

{ #category : 'computing' }
MFCopticCalendar >> firstDay [
	"The Julian day number of the first day of the year 1: 29 August 284 of the Julian calendar."

	^ 1825030
]

{ #category : 'computing' }
MFCopticCalendar >> firstDayOfYear: aYear [

	^ self firstDay + (365 * (aYear - 1)) + (aYear // 4)
]

{ #category : 'computing' }
MFCopticCalendar >> lengthsOfYear: aYear [

	| last |
	last := aYear \\ 4 = 3
		        ifTrue: [ 6 ]
		        ifFalse: [ 5 ].
	^ (Array new: 12 withAll: 30) , { last }
]

{ #category : 'computing' }
MFCopticCalendar >> yearNear: aNumber [

	^ aNumber - self firstDay * 4 // 1461 + 1
]
