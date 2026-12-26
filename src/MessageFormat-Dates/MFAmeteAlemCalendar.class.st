"
I am the calendar of Ethiopia with all years counted from the creation of the world: `ethioaa`, for *Amete Alem*.

```
((MFCalendar named: 'ethioaa') dateOf: (Date year: 2026 month: 9 day: 11)) yearOfEra
"">>> 7519""
```
"
Class {
	#name : 'MFAmeteAlemCalendar',
	#superclass : 'MFEthiopicCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFAmeteAlemCalendar class >> ownNames [

	^ #( 'ethioaa' )
]

{ #category : 'accessing' }
MFAmeteAlemCalendar >> eraOf: aCalendarDate [

	^ '0'
]

{ #category : 'computing' }
MFAmeteAlemCalendar >> firstDayOfYear: aYear [

	^ super firstDayOfYear: aYear - self yearShift
]

{ #category : 'computing' }
MFAmeteAlemCalendar >> yearNear: aNumber [

	^ (super yearNear: aNumber) + self yearShift
]

{ #category : 'accessing' }
MFAmeteAlemCalendar >> yearOfEraOf: aCalendarDate [

	^ aCalendarDate year
]

{ #category : 'accessing' }
MFAmeteAlemCalendar >> yearShift [
	"How many years this era is older than the other one of Ethiopia. The leap years stay the same, because 5500 is a multiple of 4."

	^ 5500
]
