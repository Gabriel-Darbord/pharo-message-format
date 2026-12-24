"
I write a time zone in a language: ""Central European Summer Time"", ""CET"", or, when CLDR has no name, the distance from UTC such as ""GMT+2"".
"
Class {
	#name : 'MFZoneNames',
	#superclass : 'Object',
	#instVars : [
		'zones',
		'groups',
		'offsetPattern',
		'hourPatterns',
		'data',
		'symbols'
	],
	#category : 'MessageFormat-Dates-Formats',
	#package : 'MessageFormat-Dates',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
MFZoneNames class >> for: aLocale [

	^ aLocale at: #zoneNames ifAbsentPut: [
			  self new
				  setLocale: aLocale;
				  yourself ]
]

{ #category : 'private' }
MFZoneNames >> groupOf: aZoneName at: utcSeconds [
	"Zones that share their names are a group in CLDR (a metazone). A zone can change its group."

	| periods |
	periods := (data supplementalAt: 'zoneGroups') at: aZoneName ifAbsent: [ ^ nil ].
	^ (periods
		   detect: [ :each |
		   (self is: utcSeconds after: each second) and: [ (self is: utcSeconds after: each third) not or: [ each third isNil ] ] ]
		   ifNone: [ ^ nil ]) first
]

{ #category : 'private' }
MFZoneNames >> is: utcSeconds after: aTextOrNil [
	"The text is a time in UTC such as `2010-04-04 09:00`, or nil for no limit. Few times have seconds: Monrovia changed its clocks at `1972-01-07 00:44:30`."

	| text |
	aTextOrNil ifNil: [ ^ true ].
	text := aTextOrNil copyReplaceAll: ' ' with: 'T'.
	text size = 16 ifTrue: [ text := text , ':00' ].
	^ utcSeconds >= (MFMoment readFrom: text , 'Z') utcSeconds
]

{ #category : 'accessing' }
MFZoneNames >> nameFor: aMoment isLong: aBoolean [
	"The name of the zone at that time: `Central European Summer Time` or `CEST`. Few languages have the short names. A zone without a name is written as its distance from UTC."

	| name path |
	name := aMoment zone name ifNil: [ ^ self offsetTextFor: aMoment offset isLong: aBoolean ].
	name := (data supplementalAt: 'zoneAliases') at: name ifAbsent: [ name ].
	path := {
		        (aBoolean
			         ifTrue: [ 'long' ]
			         ifFalse: [ 'short' ]).
		        (aMoment isDaylight
			         ifTrue: [ 'daylight' ]
			         ifFalse: [ 'standard' ]) }.
	^ (self textAt: name path: path in: zones) ifNil: [
			  (self textAt: (self groupOf: name at: aMoment utcSeconds) path: path in: groups) ifNil: [
				  self offsetTextFor: aMoment offset isLong: aBoolean ] ]
]

{ #category : 'accessing' }
MFZoneNames >> offsetTextFor: seconds isLong: aBoolean [
	"The distance from UTC: `GMT+05:30`, or in the short form `GMT+5:30` and `GMT+2`. A pattern can end with a mark of direction after the minutes; it goes away with them."

	| pattern distance |
	pattern := seconds < 0
		           ifTrue: [ hourPatterns second ]
		           ifFalse: [ hourPatterns first ].
	distance := seconds abs.
	^ offsetPattern copyReplaceAll: '{0}' with: (String streamContents: [ :stream |
				   stream
					   nextPutAll: (pattern copyUpTo: $H);
					   nextPutAll: (symbols digitsFor: distance // 3600 width: (aBoolean
									     ifTrue: [ 2 ]
									     ifFalse: [ 1 ])).
				   (aBoolean or: [ distance \\ 3600 ~= 0 ]) ifTrue: [
						   self writeMinutesOf: distance after: ((pattern copyAfterLast: $H) copyUpTo: $m) on: stream.
						   stream nextPutAll: (pattern copyAfterLast: $m) ] ])
]

{ #category : 'initialization' }
MFZoneNames >> setLocale: aLocale [

	| section |
	section := aLocale sectionAt: 'zones'.
	data := aLocale data.
	symbols := MFNumberSymbols locale: aLocale system: nil.
	zones := section at: 'zones' ifAbsent: [ Dictionary new ].
	groups := section at: 'groups' ifAbsent: [ Dictionary new ].
	offsetPattern := section at: 'gmt'.
	hourPatterns := (section at: 'hours') splitOn: $;
]

{ #category : 'private' }
MFZoneNames >> textAt: aName path: aPath in: aDictionary [

	^ aPath
		  inject: (aDictionary at: aName ifAbsent: [ nil ])
		  into: [ :names :key | names ifNotNil: [ names at: key ifAbsent: [ nil ] ] ]
]

{ #category : 'private' }
MFZoneNames >> writeMinutesOf: seconds after: aSeparator on: aStream [
	"Before there were time zones, a distance could have seconds."

	aStream
		nextPutAll: aSeparator;
		nextPutAll: (symbols digitsFor: seconds // 60 \\ 60 width: 2).
	seconds \\ 60 = 0 ifTrue: [ ^ self ].
	aStream
		nextPutAll: aSeparator;
		nextPutAll: (symbols digitsFor: seconds \\ 60 width: 2)
]
