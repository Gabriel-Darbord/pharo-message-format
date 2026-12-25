"
I am a number with the function and the options that say how to write it. My plural category is the one of the digits that I write: `1` and `1.0` are not the same in English.

A key of a variant such as `1` or `0.5` is compared with the exact value, written in the shortest way. It is stronger than a key such as `one`.
"
Class {
	#name : 'MFNumberValue',
	#superclass : 'MFValue',
	#instVars : [
		'number',
		'settings',
		'function',
		'context',
		'formatted',
		'original'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFNumberValue class >> number: aDecimal [
	"A number that no function has seen yet."

	^ self new
		  setNumber: aDecimal;
		  yourself
]

{ #category : 'instance creation' }
MFNumberValue class >> number: aDecimal settings: aDictionary function: aFunction context: aContext [

	^ (self number: aDecimal)
		  setSettings: aDictionary function: aFunction context: aContext;
		  yourself
]

{ #category : 'converting' }
MFNumberValue >> asNumberValue [

	^ self
]

{ #category : 'converting' }
MFNumberValue >> asPart [

	^ self part: ((MFPart type: #number pieces: self formatted parts)
			   locale: context locale name;
			   yourself)
]

{ #category : 'selecting' }
MFNumberValue >> category [
	"The plural category of the digits that I write, or the ordinal one."

	| digits |
	digits := self formatted number ifNil: [ ^ 'other' ].
	^ self isOrdinal
		  ifTrue: [ self numberFormat ordinalCategoryOf: digits ]
		  ifFalse: [ self numberFormat categoryOf: digits ]
]

{ #category : 'accessing' }
MFNumberValue >> direction [
	"The digits stand as the language writes them."

	^ isIsolated
		  ifTrue: [ direction ]
		  ifFalse: [ direction ifNil: [ context localeDirection ] ]
]

{ #category : 'accessing' }
MFNumberValue >> end [
	"The last number when I am a range, as a MFNumberValue, or nil."

	^ nil
]

{ #category : 'selecting' }
MFNumberValue >> exactKey [
	"The key of a variant that fits only my value, such as `1` or `0.5`, or nil when the digits never end."

	^ (function comparableNumberFor: number) plainText
]

{ #category : 'accessing' }
MFNumberValue >> formatted [
	"The parts of my text, with the digits that were kept."

	^ formatted ifNil: [ formatted := self numberFormat formatDecimal: number ]
]

{ #category : 'selecting' }
MFNumberValue >> is: aKey betterThan: anotherKey [

	^ (self isNumberKey: aKey) and: [ (self isNumberKey: anotherKey) not ]
]

{ #category : 'private' }
MFNumberValue >> isNumberKey: aKey [

	^ (MFDecimal readFrom: aKey) isNotNil
]

{ #category : 'testing' }
MFNumberValue >> isOrdinal [
	"Whether I choose a variant by a place in an order, such as 1st."

	^ (settings at: 'select' ifAbsent: [ #plural ]) = #ordinal
]

{ #category : 'selecting' }
MFNumberValue >> matches: aKey [

	(self isNumberKey: aKey) ifTrue: [ ^ aKey = self exactKey ].
	(#( 'zero' 'one' 'two' 'few' 'many' 'other' ) includes: aKey) ifFalse: [
		MFBadVariantKey signal: ('`{1}` is neither a number nor a plural category' format: { aKey }) ].
	^ (settings at: 'select' ifAbsent: [ #plural ]) ~= #exact and: [ self category = aKey ]
]

{ #category : 'accessing' }
MFNumberValue >> number [
	"The exact value, a MFDecimal."

	^ number
]

{ #category : 'private' }
MFNumberValue >> numberFormat [

	^ function formatFor: settings in: context
]

{ #category : 'accessing' }
MFNumberValue >> optionText [

	^ number plainText
]

{ #category : 'accessing' }
MFNumberValue >> original: aNumber [
	"The object of the program that I was made from. A function of the program gets it back as it was."

	original := aNumber
]

{ #category : 'converting' }
MFNumberValue >> rangeTo: aValue [

	| last |
	last := aValue asNumberValue.
	#( 'currency' 'unit' ) do: [ :each |
			| own |
			own := last settings at: each ifAbsent: [ nil ].
			(own isNil or: [ own = (settings at: each ifAbsent: [ nil ]) ]) ifFalse: [
				^ MFBadOperand signal: ('Both ends of a range need the same {1}' format: { each }) ] ].
	^ (MFNumberRangeValue
		   number: number
		   settings: settings
		   function: function
		   context: context)
		  end: last;
		  yourself
]

{ #category : 'initialization' }
MFNumberValue >> setNumber: aDecimal [

	number := aDecimal.
	settings := Dictionary new
]

{ #category : 'initialization' }
MFNumberValue >> setSettings: aDictionary function: aFunction context: aContext [

	settings := aDictionary.
	function := aFunction.
	context := aContext
]

{ #category : 'accessing' }
MFNumberValue >> settings [

	^ settings
]

{ #category : 'accessing' }
MFNumberValue >> unwrap [

	^ original ifNil: [ number asNumber ]
]
