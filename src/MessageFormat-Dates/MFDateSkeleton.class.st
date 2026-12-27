"
I say which fields a date has and how long each one is, but neither their order nor the text between them: `yMMMd` is a year, a short name of a month, and a day. CLDR lists its patterns under skeletons, and I tell how far two of us are from each other.

```
(MFDateSkeleton from: 'dMMMy') text
"">>> 'yMMMd'""
```
"
Class {
	#name : 'MFDateSkeleton',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'text',
		'baseText'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFDateSkeleton class >> fields: aCollection [

	^ self new
		  setFields: aCollection;
		  yourself
]

{ #category : 'instance creation' }
MFDateSkeleton class >> from: aString [

	^ (MFDatePattern from: aString) skeleton
]

{ #category : 'initialization' }
MFDateSkeleton >> addDayPeriod [
	"Twelve hours need AM and PM, and 24 hours have no place for them. The skeletons of CLDR leave this out."

	self fieldAt: MFHourField rank ifPresent: [ :hour |
			hour isTwelveHours
				ifTrue: [ fields at: MFDayPeriodField rank ifAbsentPut: [ MFDateField symbol: $a length: 1 ] ]
				ifFalse: [ fields removeKey: MFDayPeriodField rank ifAbsent: [ ] ] ]
]

{ #category : 'accessing' }
MFDateSkeleton >> baseText [
	"My fields without the difference between, for example, one and two digits."

	^ baseText
]

{ #category : 'comparing' }
MFDateSkeleton >> distanceNumbers [

	^ fields collect: [ :each | each distanceNumber ]
]

{ #category : 'comparing' }
MFDateSkeleton >> distanceTo: aSkeleton among: ranks [
	"How well aSkeleton serves my fields with the given ranks. My other fields count as not asked for."

	| distance |
	distance := MFDateSkeletonDistance new.
	(ranks intersection: self ranks) do: [ :rank |
			aSkeleton
				fieldAt: rank
				ifPresent: [ :field | distance addDifference: (fields at: rank) distanceNumber - field distanceNumber ]
				ifAbsent: [ distance addMissing: rank ] ].
	aSkeleton ranks do: [ :rank | ((ranks includes: rank) and: [ fields includesKey: rank ]) ifFalse: [ distance addExtra ] ].
	^ distance
]

{ #category : 'accessing' }
MFDateSkeleton >> fieldAt: aRank [

	^ fields at: aRank
]

{ #category : 'accessing' }
MFDateSkeleton >> fieldAt: aRank ifAbsent: aBlock [

	^ fields at: aRank ifAbsent: aBlock
]

{ #category : 'accessing' }
MFDateSkeleton >> fieldAt: aRank ifPresent: aBlock [

	^ fields at: aRank ifPresent: aBlock
]

{ #category : 'accessing' }
MFDateSkeleton >> fieldAt: aRank ifPresent: aBlock ifAbsent: anotherBlock [

	^ fields at: aRank ifPresent: aBlock ifAbsent: anotherBlock
]

{ #category : 'comparing' }
MFDateSkeleton >> isSameAs: aSkeleton [
	"Whether nothing can tell us apart when a pattern is searched."

	^ baseText = aSkeleton baseText and: [ self distanceNumbers = aSkeleton distanceNumbers ]
]

{ #category : 'private' }
MFDateSkeleton >> join: aBlock [

	^ String streamContents: [ :stream | self ranks do: [ :rank | stream nextPutAll: (aBlock value: (fields at: rank)) ] ]
]

{ #category : 'ranges' }
MFDateSkeleton >> only: aBlock [
	"The part of me with the fields whose ranks are fine for aBlock."

	^ self class fields: (self ranks select: aBlock thenCollect: [ :rank | fields at: rank ])
]

{ #category : 'printing' }
MFDateSkeleton >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: text;
		nextPut: $)
]

{ #category : 'ranges' }
MFDateSkeleton >> rangeLengths [
	"The lengths of my fields by the letters that the patterns of ranges have."

	| result |
	result := Dictionary new.
	fields do: [ :each | each rangeSymbol ifNotNil: [ :symbol | result at: symbol put: each rangeLength ] ].
	^ result
]

{ #category : 'accessing' }
MFDateSkeleton >> ranks [
	"The places of my fields, from the era to the time zone."

	^ fields keys sorted
]

{ #category : 'initialization' }
MFDateSkeleton >> setFields: aCollection [

	fields := Dictionary new.
	aCollection do: [ :each | fields at: each rank put: each ].
	self addDayPeriod.
	text := self join: [ :field | field text ].
	baseText := self join: [ :field | field baseText ]
]

{ #category : 'accessing' }
MFDateSkeleton >> text [

	^ text
]
