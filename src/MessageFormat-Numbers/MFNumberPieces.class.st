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
		'decimal'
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
MFNumberPieces >> decimal [
	"The number before the rounding."

	^ decimal
]

{ #category : 'initialization' }
MFNumberPieces >> decimal: aDecimal roundedTo: aRoundedNumberOrNil [

	decimal := aDecimal.
	number := aRoundedNumberOrNil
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

{ #category : 'comparing' }
MFNumberPieces >> isWrittenAs: aNumberPieces [
	"Whether both numbers are the same after rounding. -3 and 3 are not, and neither are -0.4 and 0.4, also when their signs are not written."

	^ digits = aNumberPieces digits and: [
		  (self hasSameAffixesAs: aNumberPieces) and: [ decimal hasSameSignAs: aNumberPieces decimal ] ]
]

{ #category : 'accessing' }
MFNumberPieces >> number [
	"The digits that were kept, or nil for a number that has none, such as infinity."

	^ number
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
