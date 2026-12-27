"
I am the traditional calendar of China. A month starts on the day of the new moon. The winter solstice is always in the month 11. When there are 13 new moons between two solstices, one month is a leap month: the first one in which the sun enters no new sign.

I compute the sun and the moon as ICU does, see MFAstronomer, for the time zone of China.

```
((MFCalendar named: 'chinese') dateOf: (Date year: 2025 month: 7 day: 25)) printString
"">>> 'a MFCalendarDate(chinese 2025-M06L-01)'""
```

The years have no era. A year has a name in a cycle of 60, see MFCalendarDate>>yearOfCycle, and my `year` is the Gregorian one in which it starts.
"
Class {
	#name : 'MFChineseCalendar',
	#superclass : 'MFCalendar',
	#instVars : [
		'astronomer',
		'monthsOfWinters'
	],
	#category : 'MessageFormat-Dates-Calendars',
	#package : 'MessageFormat-Dates',
	#tag : 'Calendars'
}

{ #category : 'accessing' }
MFChineseCalendar class >> ownNames [

	^ #( 'chinese' )
]

{ #category : 'private' }
MFChineseCalendar >> dayOf: aTime [
	"The Julian day number at this time, in the time zone of the calendar."

	^ (aTime + (self offsetAt: aTime)) floor // 86400000 + 2440588
]

{ #category : 'accessing' }
MFChineseCalendar >> eraOf: aCalendarDate [

	^ nil
]

{ #category : 'computing' }
MFChineseCalendar >> firstDayOfYear: aYear [

	^ ((self monthsOfWinter: aYear) detect: [ :each | each code = 'M01' ]) firstDay
]

{ #category : 'private' }
MFChineseCalendar >> hasNoMajorTerm: aMonth [
	"Whether the sun is in the same sign, a twelfth of its way, when the month starts and when the next one starts."

	^ (self signOn: aMonth firstDay) = (self signOn: aMonth lastDay + 1)
]

{ #category : 'initialization' }
MFChineseCalendar >> initialize [

	super initialize.
	astronomer := MFAstronomer new.
	monthsOfWinters := LRUCache new.
	monthsOfWinters
		maximumWeight: 512;
		beThreadSafe
]

{ #category : 'private' }
MFChineseCalendar >> monthFrom: aDayNumber [

	^ MFCalendarMonth number: nil firstDay: aDayNumber length: (self newMoonAfter: aDayNumber + 25) - aDayNumber
]

{ #category : 'private' }
MFChineseCalendar >> monthsAfterWinter: aYear [
	"The 12 or 13 months after the one with the winter solstice of the year before. The last one has the solstice of aYear. The first month without a sign of its own is the leap month, when there are 13."

	| months last isLeapSought number |
	last := self newMoonBefore: (self solsticeOf: aYear) + 1.
	months := OrderedCollection with: (self monthFrom: (self newMoonAfter: (self solsticeOf: aYear - 1) + 1)).
	[ months last firstDay < last ] whileTrue: [ months add: (self monthFrom: months last lastDay + 1) ].
	isLeapSought := months size = 13.
	number := 11.
	months do: [ :each |
			| isLeap |
			isLeap := isLeapSought and: [ self hasNoMajorTerm: each ].
			isLeap
				ifTrue: [ isLeapSought := false ]
				ifFalse: [ number := number \\ 12 + 1 ].
			each
				number: number;
				code: (MFCalendarMonth codeFor: number isLeap: isLeap) ].
	^ months
]

{ #category : 'private' }
MFChineseCalendar >> monthsOfWinter: aYear [

	^ monthsOfWinters at: aYear ifAbsentPut: [ self monthsAfterWinter: aYear ]
]

{ #category : 'computing' }
MFChineseCalendar >> monthsOfYear: aYear [
	"The months after one winter from the month 1 on, and the ones of the next winter before the next month 1."

	| isFirst winter next |
	isFirst := [ :month | month code = 'M01' ].
	winter := self monthsOfWinter: aYear.
	next := self monthsOfWinter: aYear + 1.
	^ (winter allButFirst: (winter findFirst: isFirst) - 1) , (next first: (next findFirst: isFirst) - 1)
]

{ #category : 'private' }
MFChineseCalendar >> newMoonAfter: aDayNumber [
	"The day of the first new moon after the start of the day."

	^ self dayOf: (astronomer newMoonAfter: (self timeOf: aDayNumber))
]

{ #category : 'private' }
MFChineseCalendar >> newMoonBefore: aDayNumber [

	^ self dayOf: (astronomer newMoonBefore: (self timeOf: aDayNumber))
]

{ #category : 'private' }
MFChineseCalendar >> offsetAt: aTime [
	"The milliseconds that the clocks are before UTC: 8 hours."

	^ 28800000
]

{ #category : 'private' }
MFChineseCalendar >> signOn: aDayNumber [
	"The number of the sign in which the sun stands when the day starts."

	^ (6 * (astronomer sunLongitudeAt: (self timeOf: aDayNumber)) / Float pi) truncated
]

{ #category : 'private' }
MFChineseCalendar >> solsticeOf: aYear [
	"The day of the winter solstice. It is searched from the first of December."

	^ self dayOf: (astronomer winterSolsticeAfter: (self timeOf: (Date year: aYear month: 12 day: 1) julianDayNumber))
]

{ #category : 'private' }
MFChineseCalendar >> timeOf: aDayNumber [
	"The start of the day."

	| time |
	time := aDayNumber - 2440588 * 86400000.
	^ time - (self offsetAt: time)
]

{ #category : 'computing' }
MFChineseCalendar >> yearNear: aNumber [

	^ (Date julianDayNumber: aNumber) year
]

{ #category : 'accessing' }
MFChineseCalendar >> yearOfEraOf: aCalendarDate [
	"I have no era. The letter `y` in a pattern of CLDR is the place of the year in the cycle."

	^ aCalendarDate yearOfCycle
]
