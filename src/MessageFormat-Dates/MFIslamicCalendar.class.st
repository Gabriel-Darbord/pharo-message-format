"
I am the Islamic calendar as a table: months with 30 and 29 days in turn, and one more day at the end of 11 years in 30. My years have 354 or 355 days, so they move through the seasons.

`islamic-civil` counts from Friday 16 July 622, and `islamic-tbla` from the day before it.

```
((MFCalendar named: 'islamic-civil') dateOf: (Date year: 2026 month: 1 day: 2)) printString
"">>> 'a MFCalendarDate(islamic-civil 1447-M07-13)'""
```

The months of a country can start one or two days earlier or later. MFUmmAlQuraCalendar is the one of Saudi Arabia.
"
Class {
	#name : 'MFIslamicCalendar',
	#superclass : 'MFCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFIslamicCalendar class >> ownNames [

	^ #( 'islamic-civil' 'islamic-tbla' )
]

{ #category : 'accessing' }
MFIslamicCalendar >> eraOf: aCalendarDate [
	"0 is after the Hijra and 1 before."

	^ aCalendarDate year > 0
		  ifTrue: [ '0' ]
		  ifFalse: [ '1' ]
]

{ #category : 'computing' }
MFIslamicCalendar >> firstDay [

	^ name = 'islamic-tbla'
		  ifTrue: [ 1948439 ]
		  ifFalse: [ 1948440 ]
]

{ #category : 'computing' }
MFIslamicCalendar >> firstDayOfYear: aYear [

	^ self firstDay + (354 * (aYear - 1)) + (11 * aYear + 3 // 30)
]

{ #category : 'computing' }
MFIslamicCalendar >> lengthsOfYear: aYear [

	| last |
	last := 11 * aYear + 14 \\ 30 < 11
		        ifTrue: [ 30 ]
		        ifFalse: [ 29 ].
	^ #( 30 29 30 29 30 29 30 29 30 29 30 ) , { last }
]

{ #category : 'computing' }
MFIslamicCalendar >> yearNear: aNumber [

	^ aNumber - self firstDay * 30 // 10631 + 1
]

{ #category : 'accessing' }
MFIslamicCalendar >> yearOfEraOf: aCalendarDate [

	| year |
	year := aCalendarDate year.
	^ year > 0
		  ifTrue: [ year ]
		  ifFalse: [ 1 - year ]
]
