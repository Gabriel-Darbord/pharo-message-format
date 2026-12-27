"
I am the Hebrew calendar. A year has 12 months, or 13 in 7 of 19 years. The leap month is Adar I, `M05L`, and Adar is then called Adar II. A year starts near a new moon, on a day that the rules of the calendar allow.

```
((MFCalendar named: 'hebrew') dateOf: (Date year: 2024 month: 2 day: 23)) printString
"">>> 'a MFCalendarDate(hebrew 5784-M05L-14)'""
```
"
Class {
	#name : 'MFHebrewCalendar',
	#superclass : 'MFCalendar',
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFHebrewCalendar class >> ownNames [

	^ #( 'hebrew' )
]

{ #category : 'private' }
MFHebrewCalendar >> daysBeforeYear: aYear [
	"The days from the start of the calendar to the new moon that starts the year, moved by a day so that the feasts do not fall on a wrong weekday. A day has 25920 parts here, and a month 29 days and 13753 parts."

	| months day |
	months := 235 * aYear - 234 // 19.
	day := months * 29 + (12084 + (13753 * months) // 25920).
	^ 3 * (day + 1) \\ 7 < 3
		  ifTrue: [ day + 1 ]
		  ifFalse: [ day ]
]

{ #category : 'computing' }
MFHebrewCalendar >> firstDayOfYear: aYear [
	"The first year starts on 7 October 3761 before Christ, of the Julian calendar."

	^ 347998 + (self daysBeforeYear: aYear) + (self shiftOfYear: aYear)
]

{ #category : 'testing' }
MFHebrewCalendar >> isLeapYear: aYear [

	^ 7 * aYear + 1 \\ 19 < 7
]

{ #category : 'computing' }
MFHebrewCalendar >> lengthsOfYear: aYear [
	"The second and the third month make a year a day longer or shorter."

	| days |
	days := (self firstDayOfYear: aYear + 1) - (self firstDayOfYear: aYear) \\ 10.
	^ {
		  30.
		  (days = 5
			   ifTrue: [ 30 ]
			   ifFalse: [ 29 ]).
		  (days = 3
			   ifTrue: [ 29 ]
			   ifFalse: [ 30 ]).
		  29.
		  30 } , ((self isLeapYear: aYear)
		   ifTrue: [ #( 30 ) ]
		   ifFalse: [ #(  ) ]) , #( 29 30 29 30 29 30 29 )
]

{ #category : 'computing' }
MFHebrewCalendar >> monthsOfYear: aYear [
	"CLDR lists the names of 13 months, Adar I at 6 and Adar at 7, and then Adar II."

	| isLeap |
	isLeap := self isLeapYear: aYear.
	^ (super monthsOfYear: aYear)
		  from: 6 to: (isLeap
				   ifTrue: [ 13 ]
				   ifFalse: [ 12 ])
		  do: [ :each | self nameMonth: each isInLeapYear: isLeap ];
		  yourself
]

{ #category : 'private' }
MFHebrewCalendar >> nameMonth: aMonth isInLeapYear: aBoolean [

	| number |
	number := aMonth number.
	aBoolean ifFalse: [ ^ aMonth nameIndex: number + 1 ].
	aMonth code: (MFCalendarMonth codeFor: number - 1 isLeap: number = 6).
	number = 7 ifTrue: [ aMonth nameIndex: 14 ]
]

{ #category : 'private' }
MFHebrewCalendar >> shiftOfYear: aYear [
	"No year has 356 or 382 days."

	| start |
	start := self daysBeforeYear: aYear.
	(self daysBeforeYear: aYear + 1) - start = 356 ifTrue: [ ^ 2 ].
	^ start - (self daysBeforeYear: aYear - 1) = 382
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'computing' }
MFHebrewCalendar >> yearNear: aNumber [
	"19 years have 235 months."

	^ aNumber - 347998 * (19 * 25920) // (235 * (29 * 25920 + 13753)) + 1
]
