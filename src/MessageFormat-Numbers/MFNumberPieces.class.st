"
I am a written number whose pieces are not yet put together: the digits, and what the pattern has before and after them, such as a sign and a currency. A range needs them apart, because it writes once what both numbers have.
"
Class {
	#name : 'MFNumberPieces',
	#superclass : 'Object',
	#instVars : [
		'prefix',
		'digits',
		'suffix',
		'number',
		'isNegative'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'instance creation' }
MFNumberPieces class >> prefix: somePrefixParts digits: someParts suffix: someSuffixParts [

	^ self new
		  setPrefix: somePrefixParts digits: someParts suffix: someSuffixParts;
		  yourself
]

{ #category : 'accessing' }
MFNumberPieces >> affixSize [
	"How many characters stand around the digits."

	^ prefix , suffix inject: 0 into: [ :size :each | size + each value size ]
]

{ #category : 'accessing' }
MFNumberPieces >> digits [

	^ digits
]

{ #category : 'testing' }
MFNumberPieces >> hasExponent [

	^ digits anySatisfy: [ :each | each key = #exponentSeparator ]
]

{ #category : 'comparing' }
MFNumberPieces >> hasSameAffixesAs: aNumberPieces [

	^ prefix = aNumberPieces prefix and: [ suffix = aNumberPieces suffix ]
]

{ #category : 'accessing' }
MFNumberPieces >> isNegative [
	"Whether the number is below zero, also when no sign says so."

	^ isNegative
]

{ #category : 'comparing' }
MFNumberPieces >> isWrittenAs: aNumberPieces [
	"Whether both numbers are the same after rounding. -3 and 3 are not, also when their signs are not written."

	^ digits = aNumberPieces digits and: [
		  (self hasSameAffixesAs: aNumberPieces) and: [ isNegative = aNumberPieces isNegative or: [ self isZero ] ] ]
]

{ #category : 'testing' }
MFNumberPieces >> isZero [

	^ number isNotNil and: [ number isZero ]
]

{ #category : 'accessing' }
MFNumberPieces >> number [
	"The digits that were kept, or nil for a number that has none, such as infinity."

	^ number
]

{ #category : 'initialization' }
MFNumberPieces >> number: aRoundedNumberOrNil isNegative: aBoolean [

	number := aRoundedNumberOrNil.
	isNegative := aBoolean
]

{ #category : 'accessing' }
MFNumberPieces >> prefix [

	^ prefix
]

{ #category : 'initialization' }
MFNumberPieces >> setPrefix: somePrefixParts digits: someParts suffix: someSuffixParts [

	prefix := somePrefixParts.
	digits := someParts.
	suffix := someSuffixParts
]

{ #category : 'accessing' }
MFNumberPieces >> suffix [

	^ suffix
]
