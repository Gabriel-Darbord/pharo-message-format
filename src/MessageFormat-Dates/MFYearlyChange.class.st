"
I am the day and the time at which the clocks change every year. My text has one of the three forms of POSIX: `M10.5.0` is the last Sunday of October, `J60` is day 60 without counting February 29, and `59` is the day after 59 others.

```
((MFYearlyChange from: 'M3.5.0/1') secondsIn: 2026) - (DateAndTime year: 2026 month: 3 day: 29 hour: 1 minute: 0 second: 0 offset: Duration zero) asUnixTime
"""""">>> 0""""""
```
"
Class {
	#name : 'MFYearlyChange',
	#superclass : 'Object',
	#instVars : [
		'text',
		'seconds'
	],
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'instance creation' }
MFYearlyChange class >> from: aString [

	^ self new
		  readFrom: aString;
		  yourself
]

{ #category : 'private' }
MFYearlyChange >> day: aDay month: aMonth year: aYear [

	^ (DateAndTime
		   year: aYear
		   month: aMonth
		   day: aDay
		   hour: 0
		   minute: 0
		   second: 0
		   offset: Duration zero) asUnixTime // 86400
]

{ #category : 'private' }
MFYearlyChange >> dayIn: aYear [
	"The day as a count from 1970-01-01."

	text first = $M ifTrue: [ ^ self dayOfMonthRuleIn: aYear ].
	text first = $J ifTrue: [ ^ self dayWithoutLeapDayIn: aYear ].
	^ (self day: 1 month: 1 year: aYear) + text asInteger
]

{ #category : 'private' }
MFYearlyChange >> dayOfMonthRuleIn: aYear [
	"Month, week and weekday. The week 5 is the last one of the month, and the weekday 0 is Sunday. The day 0 of the count was a Thursday."

	| numbers first day last |
	numbers := (text allButFirst substrings: '.') collect: [ :each | each asInteger ].
	first := self day: 1 month: numbers first year: aYear.
	day := first + (numbers third - (first + 4) \\ 7) + (7 * (numbers second - 1)).
	last := first + (Month daysInMonth: numbers first forYear: aYear) - 1.
	^ day > last
		  ifTrue: [ day - 7 ]
		  ifFalse: [ day ]
]

{ #category : 'private' }
MFYearlyChange >> dayWithoutLeapDayIn: aYear [

	| number |
	number := text allButFirst asInteger.
	(number > 59 and: [ Year isLeapYear: aYear ]) ifTrue: [ number := number + 1 ].
	^ (self day: 1 month: 1 year: aYear) + number - 1
]

{ #category : 'initialization' }
MFYearlyChange >> readFrom: aString [
	"The time after the slash is 02:00 when there is none. It can be negative or above 24 hours."

	| index |
	index := aString indexOf: $/ ifAbsent: [ aString size + 1 ].
	text := aString first: index - 1.
	seconds := index > aString size
		           ifTrue: [ 7200 ]
		           ifFalse: [ MFTimeZoneRule secondsFrom: (aString allButFirst: index) ]
]

{ #category : 'accessing' }
MFYearlyChange >> secondsIn: aYear [
	"The seconds since 1970 at which the clocks show the time of the change."

	^ (self dayIn: aYear) * 86400 + seconds
]
