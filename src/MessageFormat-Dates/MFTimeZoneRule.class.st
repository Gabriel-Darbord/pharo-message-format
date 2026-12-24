"
I say how the clocks of a region change every year from now on. I read the last line of a time zone file, which has the form of the variable TZ of POSIX. `start` and `end` are MFYearlyChange, or nil when the clocks never change.

```
| rule |
rule := MFTimeZoneRule from: 'CET-1CEST,M3.5.0,M10.5.0/3'.
(rule offsetAt: (DateAndTime year: 2050 month: 7 day: 1) asUnixTime) / 3600
"""""">>> 2""""""
```
"
Class {
	#name : 'MFTimeZoneRule',
	#superclass : 'Object',
	#instVars : [
		'standardOffset',
		'daylightOffset',
		'start',
		'end'
	],
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'instance creation' }
MFTimeZoneRule class >> from: aString [

	^ self new
		  readFrom: aString;
		  yourself
]

{ #category : 'converting' }
MFTimeZoneRule class >> secondsFrom: aString [
	"The seconds of a time such as `3`, `-2` or `12:30:15`."

	| isNegative seconds |
	isNegative := aString beginsWith: '-'.
	seconds := (aString copyWithoutAll: '+-') , ':0:0'.
	seconds := ((seconds substrings: ':') first: 3) inject: 0 into: [ :sum :each | sum * 60 + each asInteger ].
	^ isNegative
		  ifTrue: [ seconds negated ]
		  ifFalse: [ seconds ]
]

{ #category : 'testing' }
MFTimeZoneRule >> isDaylightAt: utcSeconds [
	"The longer distance from UTC is daylight saving time, whatever the names say."

	^ start isNotNil and: [ (self offsetAt: utcSeconds) > (standardOffset min: daylightOffset) ]
]

{ #category : 'private' }
MFTimeZoneRule >> isSecondOffsetAt: utcSeconds [
	"South of the equator the change back comes first in the year."

	| year from to |
	year := (DateAndTime fromUnixTime: utcSeconds + standardOffset) asUTC year.
	from := (start secondsIn: year) - standardOffset.
	to := (end secondsIn: year) - daylightOffset.
	^ from < to
		  ifTrue: [ utcSeconds >= from and: [ utcSeconds < to ] ]
		  ifFalse: [ utcSeconds >= from or: [ utcSeconds < to ] ]
]

{ #category : 'private' }
MFTimeZoneRule >> numberOn: aStream [

	^ String streamContents: [ :stream |
		  [ aStream atEnd or: [ aStream peek isLetter or: [ aStream peek = $< ] ] ] whileFalse: [ stream nextPut: aStream next ] ]
]

{ #category : 'accessing' }
MFTimeZoneRule >> offsetAt: utcSeconds [

	^ (start isNotNil and: [ self isSecondOffsetAt: utcSeconds ])
		  ifTrue: [ daylightOffset ]
		  ifFalse: [ standardOffset ]
]

{ #category : 'initialization' }
MFTimeZoneRule >> readFrom: aString [
	"The form is `CET-1CEST,M3.5.0,M10.5.0/3`. Distances are positive in the west here."

	| parts stream |
	parts := aString splitOn: ','.
	stream := parts first readStream.
	self skipNameOn: stream.
	standardOffset := (self class secondsFrom: (self numberOn: stream)) negated.
	stream atEnd ifTrue: [ ^ self ].
	self skipNameOn: stream.
	daylightOffset := stream atEnd
		                  ifTrue: [ standardOffset + 3600 ]
		                  ifFalse: [ (self class secondsFrom: (self numberOn: stream)) negated ].
	start := MFYearlyChange from: parts second.
	end := MFYearlyChange from: parts third
]

{ #category : 'private' }
MFTimeZoneRule >> skipNameOn: aStream [
	"Letters, or anything between angle brackets."

	aStream peek = $< ifTrue: [
			aStream upTo: $>.
			^ self ].
	[ aStream atEnd or: [ aStream peek isLetter not ] ] whileFalse: [ aStream next ]
]
