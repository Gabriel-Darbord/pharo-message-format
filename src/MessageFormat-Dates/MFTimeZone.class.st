"
I am a time zone: I know how far a clock there is from UTC at a given moment. `named:` reads the time zone files of the operating system. A fixed distance from UTC needs no files.

```
(MFTimeZone named: '+05:30') offsetAt: 0
"">>> 19800""
```

I count time in seconds since 1970, in UTC.
"
Class {
	#name : 'MFTimeZone',
	#superclass : 'Object',
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'instance creation' }
MFTimeZone class >> maximumOffset [
	"The seconds of 14 hours. This is the limit of the standard for the values of dates, and no place on Earth is further from UTC today."

	^ 50400
]

{ #category : 'instance creation' }
MFTimeZone class >> named: aString [
	"A name of the time zone database such as `Europe/Paris`, or a distance such as `+05:30`. Signal MFMissingData when there is no such zone."

	(#( 'UTC' 'Etc/UTC' ) includes: aString) ifTrue: [ ^ self utc ].
	(self offsetFrom: aString) ifNotNil: [ :offset | ^ self offset: offset ].
	^ MFTimeZoneFiles default zoneNamed: aString
]

{ #category : 'instance creation' }
MFTimeZone class >> offset: seconds [

	^ MFFixedTimeZone new
		  offset: seconds;
		  yourself
]

{ #category : 'instance creation' }
MFTimeZone class >> offsetFrom: aString [
	"The seconds of a text such as `+05:30` or `-14:00`, or nil when it has another form or no clock can have this distance."

	| minutes seconds |
	(aString size = 6 and: [ (aString at: 4) = $: and: [ '+-' includes: aString first ] ]) ifFalse: [ ^ nil ].
	#( 2 3 5 6 ) do: [ :each | ((aString at: each) between: $0 and: $9) ifFalse: [ ^ nil ] ].
	minutes := (aString copyFrom: 5 to: 6) asInteger.
	seconds := (aString copyFrom: 2 to: 3) asInteger * 60 + minutes * 60.
	(minutes < 60 and: [ seconds <= self maximumOffset ]) ifFalse: [ ^ nil ].
	^ aString first = $-
		  ifTrue: [ seconds negated ]
		  ifFalse: [ seconds ]
]

{ #category : 'instance creation' }
MFTimeZone class >> utc [

	^ self offset: 0
]

{ #category : 'converting' }
MFTimeZone >> asMessageTimeZone [

	^ self
]

{ #category : 'accessing' }
MFTimeZone >> identifier [
	"The text that `MFTimeZone named:` reads."

	^ self name
]

{ #category : 'testing' }
MFTimeZone >> isDaylightAt: utcSeconds [
	"Whether it is daylight saving time."

	^ false
]

{ #category : 'accessing' }
MFTimeZone >> name [
	"The name in the time zone database, or nil when I am only a distance from UTC."

	^ nil
]

{ #category : 'accessing' }
MFTimeZone >> offsetAt: utcSeconds [
	"How many seconds the clocks are before the ones of UTC. East of Greenwich it is positive."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFTimeZone >> offsetAtLocal: localSeconds [
	"The same for a time that the clocks of the zone show. When they show it twice, the first one counts, and a time that they skip counts from before the change. This is what Java and JavaScript do."

	| before after |
	before := self offsetAt: localSeconds - (self offsetAt: localSeconds - 86400) - 86400.
	(self offsetAt: localSeconds - before) = before ifTrue: [ ^ before ].
	after := self offsetAt: localSeconds - before + 86400.
	^ (self offsetAt: localSeconds - after) = after
		  ifTrue: [ after ]
		  ifFalse: [ before ]
]

{ #category : 'printing' }
MFTimeZone >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self name;
		nextPut: $)
]
