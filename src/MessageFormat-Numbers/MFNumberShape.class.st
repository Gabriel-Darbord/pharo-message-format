"
I am one way to put a number into a text: what stands before the digits, what stands after them, and what this says about the number. A shape for `(1.2K)` has a parenthesis before, the texts `K` and `)` after, is negative and has the exponent 3.

Each part is an association: #currency for the place of a currency, or the kind of a sign with the texts that it can have. A shape with a `value` has no digits, as `mille` in French.
"
Class {
	#name : 'MFNumberShape',
	#superclass : 'Object',
	#instVars : [
		'before',
		'after',
		'isNegative',
		'exponent',
		'value',
		'rank'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFNumberShape class >> before: someParts after: otherParts negative: aBoolean [

	^ self new
		  setBefore: someParts after: otherParts negative: aBoolean;
		  setExponent: 0 value: nil rank: 1;
		  yourself
]

{ #category : 'comparing' }
MFNumberShape >> = anObject [

	^ self species = anObject species and: [ self description = anObject description ]
]

{ #category : 'accessing' }
MFNumberShape >> after [

	^ after
]

{ #category : 'converting' }
MFNumberShape >> asNegative [

	^ self copy
		  beNegative;
		  yourself
]

{ #category : 'initialization' }
MFNumberShape >> beNegative [

	isNegative := true
]

{ #category : 'accessing' }
MFNumberShape >> before [

	^ before
]

{ #category : 'converting' }
MFNumberShape >> decimalFor: aNumber [

	^ MFDecimal negative: isNegative magnitude: aNumber * (10 raisedTo: exponent)
]

{ #category : 'comparing' }
MFNumberShape >> description [

	^ {
		  before.
		  after.
		  isNegative.
		  exponent.
		  value.
		  rank }
]

{ #category : 'testing' }
MFNumberShape >> hasSign [

	^ before , after anySatisfy: [ :each | #( #minusSign #plusSign ) includes: each key ]
]

{ #category : 'comparing' }
MFNumberShape >> hash [

	^ self description hash
]

{ #category : 'accessing' }
MFNumberShape >> rank [

	^ rank
]

{ #category : 'initialization' }
MFNumberShape >> setBefore: someParts after: otherParts negative: aBoolean [

	before := someParts asArray.
	after := otherParts asArray.
	isNegative := aBoolean
]

{ #category : 'initialization' }
MFNumberShape >> setExponent: anInteger value: aNumberOrNil rank: aRank [

	exponent := anInteger.
	value := aNumberOrNil.
	rank := aRank
]

{ #category : 'evaluating' }
MFNumberShape >> value [
	"The number that a word alone says, or nil when there are digits."

	^ value
]
