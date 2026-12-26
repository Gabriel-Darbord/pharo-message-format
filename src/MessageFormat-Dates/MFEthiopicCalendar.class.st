"
I am the calendar of Ethiopia. My months are as long as the Coptic ones, and my years count from the Incarnation: `ethiopic`. The years before it count from the creation of the world, 5500 years earlier.

```
((MFCalendar named: 'ethiopic') dateOf: (Date year: 2026 month: 9 day: 11)) yearOfEra
"">>> 2019""
```
"
Class {
	#name : 'MFEthiopicCalendar',
	#superclass : 'MFCopticCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFEthiopicCalendar class >> ownNames [

	^ #( 'ethiopic' )
]

{ #category : 'accessing' }
MFEthiopicCalendar >> eraOf: aCalendarDate [

	^ aCalendarDate year > 0
		  ifTrue: [ '1' ]
		  ifFalse: [ '0' ]
]

{ #category : 'computing' }
MFEthiopicCalendar >> firstDay [
	"29 August 8 of the Julian calendar."

	^ 1724221
]

{ #category : 'accessing' }
MFEthiopicCalendar >> yearOfEraOf: aCalendarDate [

	| year |
	year := aCalendarDate year.
	^ year > 0
		  ifTrue: [ year ]
		  ifFalse: [ year + 5500 ]
]
