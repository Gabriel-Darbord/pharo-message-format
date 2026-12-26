"
I am one field of a date pattern, such as `MMM` in `d MMM y`: a letter and how often it stands there. A program can also ask for me in a skeleton, such as `yMMMd`. Each of my subclasses is one kind of field, and knows its letters, its text for a moment, and how far two fields of the kind are from each other.

`distanceNumber` is the number with which ICU compares fields. Two numeric fields are near to each other, two fields with names too, and a numeric one is far from one with names. Numeric fields have a number above zero.
"
Class {
	#name : 'MFDateField',
	#superclass : 'MFDatePatternItem',
	#instVars : [
		'symbol',
		'length'
	],
	#classInstVars : [
		'classes'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFDateField class >> appendName [
	"The name under which CLDR says how to add me to a pattern that lacks me."

	^ self subclassResponsibility
]

{ #category : 'private' }
MFDateField class >> classFor: aCharacter [
	"Signal an error for the fields that no message can ask for, such as weeks and quarters."

	^ self classes
		  at: aCharacter
		  ifAbsent: [ MFError signal: ('The letter {1} of a date pattern is not supported' format: { aCharacter }) ]
]

{ #category : 'accessing' }
MFDateField class >> classes [
	"The classes of the fields by their letters."

	^ classes ifNil: [
			  classes := Dictionary new.
			  self allSubclassesDo: [ :each | each symbols do: [ :symbol | classes at: symbol put: each ] ].
			  classes ]
]

{ #category : 'testing' }
MFDateField class >> includesSymbol: aCharacter [

	^ self classes includesKey: aCharacter
]

{ #category : 'accessing' }
MFDateField class >> kind [
	"The type of the part that I write. The names are the ones of JavaScript."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFDateField class >> rank [
	"My place in a skeleton, as CLDR orders the fields. The numbers that are left out belong to weeks, quarters and fractions of a second."

	^ self subclassResponsibility
]

{ #category : 'class initialization' }
MFDateField class >> reset [

	classes := nil
]

{ #category : 'instance creation' }
MFDateField class >> symbol: aCharacter length: anInteger [

	^ (MFDateField classFor: aCharacter) new
		  setSymbol: aCharacter length: anInteger;
		  yourself
]

{ #category : 'accessing' }
MFDateField class >> symbols [
	"My letters in a pattern."

	^ self subclassResponsibility
]

{ #category : 'adapting' }
MFDateField >> adaptedTo: aSkeleton specified: aSkeletonOrNil hourSymbol: aCharacter [
	"I stand in the pattern that fits best. aSkeleton is what was asked for, aSkeletonOrNil the one under which the language has the pattern. The language may have chosen another length on purpose: then mine stays."

	| requested |
	requested := aSkeleton fieldAt: self rank ifAbsent: [ ^ self ].
	^ self class
		  symbol: (self symbolFor: requested hourSymbol: aCharacter)
		  length: ((self keepsLengthFor: requested in: aSkeletonOrNil)
				   ifTrue: [ length ]
				   ifFalse: [ requested requestedLength ])
]

{ #category : 'accessing' }
MFDateField >> appendName [

	^ self class appendName
]

{ #category : 'comparing' }
MFDateField >> baseLength [

	self isNumeric ifTrue: [ ^ 1 ].
	^ length > 3
		  ifTrue: [ length ]
		  ifFalse: [ self shortNameLength ]
]

{ #category : 'comparing' }
MFDateField >> baseText [
	"My letter in the shortest form of the same meaning: `MMM` for `MMM`, but `E` for `EEE`."

	^ String new: self baseLength withAll: symbol
]

{ #category : 'comparing' }
MFDateField >> distanceNumber [

	^ self isNumeric
		  ifTrue: [ 256 + (self symbolDistance * 16) + length ]
		  ifFalse: [ self nameNumber - (self symbolDistance * 16) ]
]

{ #category : 'testing' }
MFDateField >> isField [

	^ true
]

{ #category : 'testing' }
MFDateField >> isNumeric [

	^ true
]

{ #category : 'adapting' }
MFDateField >> keepsLengthFor: aField in: aSkeletonOrNil [
	"A number does not become a name, and a name no number, when the language has the pattern under a skeleton."

	(aSkeletonOrNil isNil or: [ aField symbol = $c ]) ifTrue: [ ^ false ].
	self isNumeric = aField isNumeric ifFalse: [ ^ true ].
	^ (aSkeletonOrNil fieldAt: self rank ifPresent: [ :each | each length ] ifAbsent: [ 0 ]) = aField requestedLength
]

{ #category : 'accessing' }
MFDateField >> kind [

	^ self class kind
]

{ #category : 'accessing' }
MFDateField >> length [

	^ length
]

{ #category : 'comparing' }
MFDateField >> nameNumber [

	^ #( -259 -259 -259 -260 -257 -258 ) at: (length min: 6)
]

{ #category : 'accessing' }
MFDateField >> patternText [

	^ self text
]

{ #category : 'printing' }
MFDateField >> printOn: aStream [

	aStream nextPutAll: self text
]

{ #category : 'ranges' }
MFDateField >> rangeLength [
	"How often my letter stands in the skeleton of a range. Two digits are not told apart from one."

	^ 1
]

{ #category : 'ranges' }
MFDateField >> rangeSymbol [
	"My letter in the skeleton of a range, or nil when such skeletons leave me out."

	^ symbol
]

{ #category : 'ranges' }
MFDateField >> rangeSymbolFor: aField [
	"The letter to write for the field that was asked for."

	^ symbol
]

{ #category : 'accessing' }
MFDateField >> rank [

	^ self class rank
]

{ #category : 'adapting' }
MFDateField >> requestedLength [
	"The length that a pattern takes from me when I am asked for."

	^ length
]

{ #category : 'initialization' }
MFDateField >> setSymbol: aCharacter length: anInteger [

	symbol := aCharacter.
	length := anInteger
]

{ #category : 'comparing' }
MFDateField >> shortNameLength [
	"The shortest length that asks for a short name."

	^ 1
]

{ #category : 'ranges' }
MFDateField >> stretchedFrom: someLengths to: aSkeleton [
	"A name that is longer in the pattern than in its skeleton has this length on purpose, and keeps it."

	| requested isLonger |
	requested := aSkeleton fieldAt: self rank ifAbsent: [ ^ self ].
	isLonger := (someLengths at: self rangeSymbol ifAbsent: [ 0 ]) = self rangeLength and: [
		            requested rangeLength > self rangeLength ].
	^ self class symbol: (self rangeSymbolFor: requested) length: (isLonger
			   ifTrue: [ requested rangeLength ]
			   ifFalse: [ length ])
]

{ #category : 'accessing' }
MFDateField >> symbol [

	^ symbol
]

{ #category : 'comparing' }
MFDateField >> symbolDistance [
	"How far my letter is from the first one of my kind."

	^ 0
]

{ #category : 'adapting' }
MFDateField >> symbolFor: aField hourSymbol: aCharacter [

	^ aField symbol
]

{ #category : 'accessing' }
MFDateField >> text [

	^ String new: length withAll: symbol
]

{ #category : 'writing' }
MFDateField >> textFor: aMoment in: aFormat [
	"What I write."

	^ self subclassResponsibility
]

{ #category : 'writing' }
MFDateField >> widthName [
	"The name that CLDR has for the length of a name."

	length = 4 ifTrue: [ ^ 'wide' ].
	length = 5 ifTrue: [ ^ 'narrow' ].
	^ length = 6
		  ifTrue: [ 'short' ]
		  ifFalse: [ 'abbreviated' ]
]
