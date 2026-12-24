"
I write a number with a power of ten: `1.234E3`. With the interval 3 the exponent is a multiple of three, as engineers write.

`integerDigits` can fix how many digits stand before the decimal sign; without it there are one to `interval`.
"
Class {
	#name : 'MFScientificNotation',
	#superclass : 'MFNotation',
	#instVars : [
		'interval',
		'integerDigits',
		'minimumExponentDigits',
		'exponentSign'
	],
	#category : 'MessageFormat-Numbers-Notations',
	#package : 'MessageFormat-Numbers',
	#tag : 'Notations'
}

{ #category : 'private' }
MFScientificNotation >> exponentFor: anOrder [

	^ integerDigits ifNil: [ anOrder - (anOrder \\ interval) ] ifNotNil: [ anOrder - integerDigits + 1 ]
]

{ #category : 'accessing' }
MFScientificNotation >> exponentSign: aSymbol [
	"#always writes 1E+3; the other names are the ones of MFNumberFormat>>signDisplay:."

	exponentSign := aSymbol
]

{ #category : 'initialization' }
MFScientificNotation >> initialize [

	super initialize.
	interval := 1.
	minimumExponentDigits := 1.
	exponentSign := #auto
]

{ #category : 'accessing' }
MFScientificNotation >> integerDigits: anIntegerOrNil [

	integerDigits := anIntegerOrNil
]

{ #category : 'accessing' }
MFScientificNotation >> interval: anInteger [

	interval := anInteger
]

{ #category : 'accessing' }
MFScientificNotation >> minimumExponentDigits: anInteger [

	minimumExponentDigits := anInteger
]

{ #category : 'accessing' }
MFScientificNotation >> pluralOperandsOf: aRoundedNumber [
	"The digits before the exponent decide, as in ICU."

	^ aRoundedNumber mantissa pluralOperands
]

{ #category : 'rounding' }
MFScientificNotation >> round: aDecimal for: aFormat [
	"Rounding can make the number longer: 9.99E2 with two digits is 1.0E3."

	| order exponent rounded next |
	aDecimal magnitude isZero ifTrue: [ ^ super round: aDecimal for: aFormat ].
	order := aDecimal order.
	exponent := self exponentFor: order.
	rounded := self round: aDecimal without: exponent for: aFormat.
	(rounded isZero or: [ rounded order + exponent = order ]) ifTrue: [ ^ rounded ].
	next := self exponentFor: order + 1.
	^ next = exponent
		  ifTrue: [ rounded ]
		  ifFalse: [ self round: aDecimal without: next for: aFormat ]
]

{ #category : 'private' }
MFScientificNotation >> round: aDecimal without: anExponent for: aFormat [

	^ (aFormat precision roundDecimal: aDecimal * (10 raisedTo: anExponent negated))
		  exponent: anExponent;
		  yourself
]

{ #category : 'writing' }
MFScientificNotation >> writeExponentOf: aRoundedNumber on: parts in: aFormat [

	| exponent symbols |
	exponent := aRoundedNumber exponent.
	symbols := aFormat symbols.
	parts add: #exponentSeparator -> (symbols symbolAt: 'exponential').
	exponent < 0 & (exponentSign ~= #never) ifTrue: [ parts add: #exponentMinusSign -> (symbols symbolAt: 'minusSign') ].
	(exponentSign = #always and: [ exponent >= 0 ]) ifTrue: [ parts add: #exponentPlusSign -> (symbols symbolAt: 'plusSign') ].
	(exponentSign = #exceptZero and: [ exponent > 0 ]) ifTrue: [ parts add: #exponentPlusSign -> (symbols symbolAt: 'plusSign') ].
	parts add: #exponentInteger -> (symbols digitsFor: (exponent abs printPaddedWith: $0 to: minimumExponentDigits))
]
