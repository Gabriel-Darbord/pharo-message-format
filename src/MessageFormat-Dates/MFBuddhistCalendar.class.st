"
I am the calendar of Thailand: the Gregorian one with the years counted from 543 before Christ.

```
((MFCalendar named: 'buddhist') dateOf: (Date year: 2026 month: 1 day: 2)) year
"">>> 2569""
```
"
Class {
	#name : 'MFBuddhistCalendar',
	#superclass : 'MFGregorianCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFBuddhistCalendar class >> ownNames [

	^ #( 'buddhist' )
]

{ #category : 'accessing' }
MFBuddhistCalendar >> eraOf: aCalendarDate [

	^ '0'
]

{ #category : 'accessing' }
MFBuddhistCalendar >> yearOfEraOf: aCalendarDate [

	^ aCalendarDate year
]

{ #category : 'accessing' }
MFBuddhistCalendar >> yearShift [

	^ 543
]
