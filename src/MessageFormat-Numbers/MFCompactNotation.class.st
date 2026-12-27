"
I write a big number with a word or a letter: `1.2 million` with the width `long`, `1.2M` with `short`. The language says at which powers of ten there is such a word, and the word can depend on the plural category.
"
Class {
	#name : 'MFCompactNotation',
	#superclass : 'MFNotation',
	#instVars : [
		'width'
	],
	#category : 'MessageFormat-Numbers-Notations',
	#package : 'MessageFormat-Numbers',
	#tag : 'Notations'
}

{ #category : 'reading' }
MFCompactNotation >> addPatternsOf: aFormat to: aLayout [
	"A number without a word counts too. The words of the other width have the second rank."

	| own |
	super addPatternsOf: aFormat to: aLayout.
	own := aFormat compactPatterns.
	own ifNotNil: [ own addTo: aLayout rank: 1 ].
	#( 'short' 'long' ) do: [ :each |
			(aFormat symbols compactPatternsAt: { each }) ifNotNil: [ :patterns |
				patterns == own ifFalse: [ patterns addTo: aLayout rank: 2 ] ] ]
]

{ #category : 'accessing' }
MFCompactNotation >> defaultGrouping [
	"As ICU and ECMAScript: 1234T, and 12,345T."

	^ #min2
]

{ #category : 'initialization' }
MFCompactNotation >> initialize [

	super initialize.
	width := 'short'
]

{ #category : 'testing' }
MFCompactNotation >> isCompact [

	^ true
]

{ #category : 'accessing' }
MFCompactNotation >> patternFor: aRoundedNumber in: aFormat [
	"The digits before the word choose its form: 1 million, 2 millions. For the words around the number, such as a currency, the whole number decides."

	| patterns category |
	patterns := aFormat compactPatterns ifNil: [ ^ aFormat pattern ].
	category := aFormat locale cardinalRules categoryOf: aRoundedNumber mantissa pluralOperands.
	^ (patterns patternFor: aRoundedNumber category: category) ifNil: [ aFormat pattern ]
]

{ #category : 'rounding' }
MFCompactNotation >> round: aDecimal for: aFormat [
	"Rounding can make the number longer: 999,999 is 1M, not 1000K."

	| patterns order exponent rounded next |
	patterns := aFormat compactPatterns ifNil: [ ^ super round: aDecimal for: aFormat ].
	order := aDecimal order.
	exponent := patterns exponentFor: order.
	rounded := self round: aDecimal without: exponent for: aFormat.
	(rounded isZero or: [ rounded order + exponent = order ]) ifTrue: [ ^ rounded ].
	next := patterns exponentFor: order + 1.
	^ next = exponent
		  ifTrue: [ rounded ]
		  ifFalse: [ self round: aDecimal without: next for: aFormat ]
]

{ #category : 'private' }
MFCompactNotation >> round: aDecimal without: anExponent for: aFormat [

	| scaled |
	scaled := anExponent = 0
		          ifTrue: [ aDecimal ]
		          ifFalse: [ aDecimal * (1 / (10 raisedTo: anExponent)) ].
	^ (aFormat precision roundDecimal: scaled)
		  exponent: anExponent;
		  yourself
]

{ #category : 'accessing' }
MFCompactNotation >> width [

	^ width
]

{ #category : 'accessing' }
MFCompactNotation >> width: aString [

	width := aString
]
