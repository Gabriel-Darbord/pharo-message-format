"
I am the traditional calendar of Korea. I follow the rules of the Chinese one, with the time of Korea. So a new moon near midnight can start a month on another day.

```
((MFCalendar named: 'dangi') dateOf: (Date year: 2025 month: 7 day: 25)) printString
"">>> 'a MFCalendarDate(dangi 2025-M06L-01)'""
```
"
Class {
	#name : 'MFDangiCalendar',
	#superclass : 'MFChineseCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFDangiCalendar class >> ownNames [

	^ #( 'dangi' )
]

{ #category : 'private' }
MFDangiCalendar >> offsetAt: aTime [
	"The clocks of Korea were 8 hours before UTC, 7 in 1897, and 9 since 1912. ICU takes the start of these years without leap days, and I do the same."

	| year |
	year := aTime // (365 * 86400000) + 1970.
	year < 1912 ifTrue: [
			^ year = 1897
				  ifTrue: [ 25200000 ]
				  ifFalse: [ 28800000 ] ].
	^ 32400000
]
