"
I hold the patterns that a language has for the ranges of one skeleton, such as `yMMMd`. There is one for each greatest difference: the letter `d` for two dates of the same month, `M` for two dates of the same year.

My lengths say how often each letter stands in the skeleton. Letters that mean the same are counted as one: `L` as `M`, and `z` as `v`.
"
Class {
	#name : 'MFDateRangeEntry',
	#superclass : 'Object',
	#instVars : [
		'lengths',
		'patterns'
	],
	#category : 'MessageFormat-Dates-Ranges',
	#package : 'MessageFormat-Dates',
	#tag : 'Ranges'
}

{ #category : 'instance creation' }
MFDateRangeEntry class >> skeleton: aString patterns: aDictionary [

	^ self new
		  setLengths: (MFDateSkeleton from: aString) rangeLengths patterns: aDictionary;
		  yourself
]

{ #category : 'accessing' }
MFDateRangeEntry >> distanceTo: someLengths [
	"How far my lengths are from someLengths, for the same fields. A name in the place of a number is far away."

	^ lengths keys sumNumbers: [ :letter |
			  | mine other |
			  mine := lengths at: letter.
			  other := someLengths at: letter.
			  (letter = $M and: [ mine < 3 ~= (other < 3) ])
				  ifTrue: [ 256 ]
				  ifFalse: [ (mine - other) abs ] ]
]

{ #category : 'testing' }
MFDateRangeEntry >> hasFieldsOf: someLengths [

	^ lengths size = someLengths size and: [ lengths keys allSatisfy: [ :each | someLengths includesKey: each ] ]
]

{ #category : 'accessing' }
MFDateRangeEntry >> lengths [

	^ lengths
]

{ #category : 'private' }
MFDateRangeEntry >> lettersInPlaceOf: aLetter [

	aLetter = $B ifTrue: [ ^ 'BahH' ].
	aLetter = $a ifTrue: [ ^ 'ahH' ].
	^ aLetter = $h
		  ifTrue: [ 'hH' ]
		  ifFalse: [ aLetter asString ]
]

{ #category : 'accessing' }
MFDateRangeEntry >> patternAt: aLetter for: aSkeleton [
	"The pattern for a greatest difference, with the lengths that aSkeleton asks for, or nil. When a language has no pattern of its own for the parts of the day, the one for the hour serves: with 24 hours there is no other."

	^ (self lettersInPlaceOf: aLetter)
		  detect: [ :each | patterns includesKey: each asString ]
		  ifFound: [ :each | (MFDatePattern from: (patterns at: each asString)) stretchedFrom: lengths to: aSkeleton ]
		  ifNone: [ nil ]
]

{ #category : 'initialization' }
MFDateRangeEntry >> setLengths: aDictionary patterns: anotherDictionary [

	lengths := aDictionary.
	patterns := anotherDictionary
]
