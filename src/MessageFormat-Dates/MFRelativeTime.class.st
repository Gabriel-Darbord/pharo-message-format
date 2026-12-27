"
I am the distance from now to another time: a number and a unit, such as -3 days. A number below zero is in the past.

`from:to:` chooses the unit for two dates. Its comment has the rule.

```
MFRelativeTime
	from: (DateAndTime fromString: '2026-12-25T09:00:00Z')
	to: (DateAndTime fromString: '2026-12-25T12:30:00Z')
"">>> MFRelativeTime number: 3 unit: 'hour'""
```
"
Class {
	#name : 'MFRelativeTime',
	#superclass : 'Object',
	#instVars : [
		'number',
		'unit'
	],
	#category : 'MessageFormat-Dates-RelativeTimes',
	#package : 'MessageFormat-Dates',
	#tag : 'RelativeTimes'
}

{ #category : 'private' }
MFRelativeTime class >> daysFrom: start to: end [

	| days months |
	days := end julianDay - start julianDay.
	days abs < 7 ifTrue: [ ^ self number: days unit: 'day' ].
	months := self monthsFrom: start to: end.
	months = 0 ifTrue: [ ^ self number: (days quo: 7) unit: 'week' ].
	^ months abs < 12
		  ifTrue: [ self number: months unit: 'month' ]
		  ifFalse: [ self number: (months quo: 12) unit: 'year' ]
]

{ #category : 'instance creation' }
MFRelativeTime class >> from: aDate to: anotherDate [
	"How far the second date is from the first one, which is mostly now. Both are a Date, a DateAndTime or a MFMoment.

	I take the largest unit that is there at least once, and cut the rest:
	- less than a minute in seconds, less than an hour in minutes, less than 24 hours in hours;
	- then the days of the calendar, so that Monday at 23:00 and Wednesday at 01:00 are 2 days apart;
	- from 7 days in weeks, from one whole month in months, from 12 months in years.
	A month is whole when the day of the month is reached: from 31 January to 28 February there are 4 weeks. Quarters are never chosen.
	The days are the ones in the time zone of the first date. When only one of the two has a time zone, the clock of the other one is read in that zone. When one of the two has no time, only the days count."

	| start end |
	start := aDate asMessageMoment.
	end := anotherDate asMessageMoment.
	start := self zoned: start as: end.
	start isFloating ifFalse: [ end := end inZone: start zone ].
	^ (self timeFrom: start to: end) ifNil: [ self daysFrom: start to: end ]
]

{ #category : 'private' }
MFRelativeTime class >> monthsFrom: start to: end [
	"Only the whole ones."

	| months |
	months := end year - start year * 12 + end month - start month.
	(months > 0 and: [ end day < start day ]) ifTrue: [ ^ months - 1 ].
	(months < 0 and: [ end day > start day ]) ifTrue: [ ^ months + 1 ].
	^ months
]

{ #category : 'instance creation' }
MFRelativeTime class >> number: aNumber unit: aString [

	^ self new
		  setNumber: aNumber unit: aString;
		  yourself
]

{ #category : 'private' }
MFRelativeTime class >> timeFrom: start to: end [
	"In hours or less, or nil when the days count. A day in autumn can have 25 hours."

	| seconds |
	(start hasTime and: [ end hasTime ]) ifFalse: [ ^ nil ].
	seconds := end utcSeconds - start utcSeconds.
	seconds abs < 60 ifTrue: [ ^ self number: seconds unit: 'second' ].
	seconds abs < 3600 ifTrue: [ ^ self number: (seconds quo: 60) unit: 'minute' ].
	(seconds abs < 86400 or: [ start julianDay = end julianDay ]) ifTrue: [ ^ self number: (seconds quo: 3600) unit: 'hour' ].
	^ nil
]

{ #category : 'private' }
MFRelativeTime class >> zoned: aMoment as: anotherMoment [
	"A moment without a zone, in the zone of the other one. Its clock stays."

	^ (aMoment isFloating and: [ anotherMoment isFloating not ])
		  ifTrue: [ aMoment inZone: anotherMoment zone ]
		  ifFalse: [ aMoment ]
]

{ #category : 'comparing' }
MFRelativeTime >> = anObject [

	^ self species = anObject species and: [ number = anObject number and: [ unit = anObject unit ] ]
]

{ #category : 'comparing' }
MFRelativeTime >> hash [

	^ number hash bitXor: unit hash
]

{ #category : 'accessing' }
MFRelativeTime >> number [

	^ number
]

{ #category : 'printing' }
MFRelativeTime >> printOn: aStream [

	aStream
		print: number;
		space;
		nextPutAll: unit
]

{ #category : 'initialization' }
MFRelativeTime >> setNumber: aNumber unit: aString [

	number := aNumber.
	unit := aString
]

{ #category : 'accessing' }
MFRelativeTime >> unit [

	^ unit
]
