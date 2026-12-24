"
I say how far a pattern is from what was asked for: which fields are missing in it, which ones it has too much, and how different the lengths are. A field too much is worse than a missing one, because a missing field can be added.
"
Class {
	#name : 'MFDateSkeletonDistance',
	#superclass : 'Object',
	#instVars : [
		'distance',
		'missing',
		'extra',
		'entry'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'adding' }
MFDateSkeletonDistance >> addDifference: anInteger [

	distance := distance + anInteger abs
]

{ #category : 'adding' }
MFDateSkeletonDistance >> addExtra [

	extra := extra + 1.
	distance := distance + 16r10000
]

{ #category : 'adding' }
MFDateSkeletonDistance >> addMissing: aRank [

	missing := missing copyWith: aRank.
	distance := distance + 16r1000
]

{ #category : 'accessing' }
MFDateSkeletonDistance >> distance [

	^ distance
]

{ #category : 'accessing' }
MFDateSkeletonDistance >> entry [
	"The MFDatePatternEntry that was measured."

	^ entry
]

{ #category : 'accessing' }
MFDateSkeletonDistance >> entry: aPatternEntry [

	entry := aPatternEntry
]

{ #category : 'testing' }
MFDateSkeletonDistance >> hasAllFields [
	"Whether the pattern has the fields that were asked for, and no other."

	^ missing isEmpty and: [ extra = 0 ]
]

{ #category : 'initialization' }
MFDateSkeletonDistance >> initialize [

	super initialize.
	distance := 0.
	missing := #(  ).
	extra := 0
]

{ #category : 'comparing' }
MFDateSkeletonDistance >> isBetterThan: aDistance [
	"When two patterns are equally far, ICU takes the one that lacks the smaller parts of a date."

	distance = aDistance distance ifFalse: [ ^ distance < aDistance distance ].
	^ self missingWeight > aDistance missingWeight
]

{ #category : 'testing' }
MFDateSkeletonDistance >> isExact [

	^ distance = 0
]

{ #category : 'accessing' }
MFDateSkeletonDistance >> missing [
	"The ranks of the fields that the pattern does not have."

	^ missing
]

{ #category : 'comparing' }
MFDateSkeletonDistance >> missingWeight [

	^ missing sumNumbers: [ :rank | 1 bitShift: rank ]
]
