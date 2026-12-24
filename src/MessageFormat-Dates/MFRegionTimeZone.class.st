"
I am the time zone of a region, with all changes of its clocks. My `times` say when the clocks changed. My `types` are one more: the MFClockType before the first change, and the one after each change. After the last change a MFTimeZoneRule can go on.

Daylight saving time is what the longer distance from UTC means. The time zone files say it the other way round for Dublin and Morocco, where the law calls the time of the summer the normal one, and CLDR has the names in the first way.
"
Class {
	#name : 'MFRegionTimeZone',
	#superclass : 'MFTimeZone',
	#instVars : [
		'name',
		'times',
		'types',
		'rule'
	],
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'instance creation' }
MFRegionTimeZone class >> name: aString times: aCollection types: anotherCollection rule: aTimeZoneRuleOrNil [

	^ self new
		  setName: aString
		  times: aCollection
		  types: anotherCollection
		  rule: aTimeZoneRuleOrNil;
		  yourself
]

{ #category : 'private' }
MFRegionTimeZone >> indexAt: utcSeconds [
	"The place of the setting that is valid at that time."

	| low high middle |
	low := 1.
	high := times size.
	[ low <= high ] whileTrue: [
			middle := low + high // 2.
			(times at: middle) <= utcSeconds
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle - 1 ] ].
	^ low
]

{ #category : 'testing' }
MFRegionTimeZone >> isDaylightAt: utcSeconds [

	| index |
	index := self indexAt: utcSeconds.
	(self isRuledAt: index) ifTrue: [ ^ rule isDaylightAt: utcSeconds ].
	^ (types at: index) isDaylightNextTo:
		  ((types copyFrom: (index - 1 max: 1) to: (index + 1 min: types size)) copyWithout: (types at: index))
]

{ #category : 'private' }
MFRegionTimeZone >> isRuledAt: anIndex [
	"Whether the last change of the file is over."

	^ rule isNotNil and: [ anIndex = types size ]
]

{ #category : 'accessing' }
MFRegionTimeZone >> name [

	^ name
]

{ #category : 'accessing' }
MFRegionTimeZone >> offsetAt: utcSeconds [

	| index |
	index := self indexAt: utcSeconds.
	^ (self isRuledAt: index)
		  ifTrue: [ rule offsetAt: utcSeconds ]
		  ifFalse: [ (types at: index) offset ]
]

{ #category : 'initialization' }
MFRegionTimeZone >> setName: aString times: aCollection types: anotherCollection rule: aTimeZoneRuleOrNil [

	name := aString.
	times := aCollection.
	types := anotherCollection.
	rule := aTimeZoneRuleOrNil
]
