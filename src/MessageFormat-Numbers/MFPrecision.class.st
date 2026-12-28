"
I say how many digits a number keeps. The limits are for fraction digits, for significant digits or for both. With both, `priority` chooses the one that keeps more digits (#morePrecision) or fewer (#lessPrecision).

`increment` rounds to a multiple: with two fraction digits and the increment 5, the results are 0.05, 0.10 and so on.

```
((MFPrecision fraction: 0 to: 2) round: 2/3 negative: false) printString
"""">>> '0.67'""""
```
"
Class {
	#name : 'MFPrecision',
	#superclass : 'Object',
	#instVars : [
		'minimumFraction',
		'maximumFraction',
		'minimumSignificant',
		'maximumSignificant',
		'increment',
		'priority',
		'stripsZeros',
		'mode'
	],
	#category : 'MessageFormat-Numbers-Values',
	#package : 'MessageFormat-Numbers',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFPrecision class >> compact [
	"What ICU and ECMAScript do for compact numbers: 1.2M and 12M, but 123M. Two digits, and never less than the whole integer."

	^ self new
		  setFraction: 0 to: 0;
		  setSignificant: 1 to: 2;
		  priority: #morePrecision;
		  yourself
]

{ #category : 'instance creation' }
MFPrecision class >> fraction: aMinimum to: aMaximum [

	^ self new
		  setFraction: aMinimum to: aMaximum;
		  yourself
]

{ #category : 'instance creation' }
MFPrecision class >> significant: aMinimum to: aMaximum [

	^ self new
		  setSignificant: aMinimum to: aMaximum;
		  yourself
]

{ #category : 'private' }
MFPrecision >> coefficientOf: aDecimal places: places [
	"The number as an integer that counts units of the last place. There can be fewer than no places: 1234 with two digits has the place of the hundreds."

	| magnitude numerator denominator |
	magnitude := aDecimal magnitude.
	(places >= 0 and: [ increment = 1 and: [ magnitude isInteger ] ]) ifTrue: [ ^ magnitude * (10 raisedTo: places) ].
	numerator := magnitude numerator.
	denominator := magnitude denominator * increment.
	places >= 0
		ifTrue: [ numerator := numerator * (10 raisedTo: places) ]
		ifFalse: [ denominator := denominator * (10 raisedTo: places negated) ].
	^ (mode divide: numerator by: denominator negative: aDecimal isNegative) * increment
]

{ #category : 'converting' }
MFPrecision >> exactFor: aMagnitude [
	"A copy that writes all digits of a number, and that still adds the zeros for my least numbers of digits. A number that never ends, such as a third, stops after 100 digits."

	| places |
	places := (0 to: 100) detect: [ :each | (aMagnitude * (10 raisedTo: each)) isInteger ] ifNone: [ 100 ].
	^ self copy
		  increment: 1;
		  widenTo: places order: (MFDecimal from: aMagnitude) order;
		  yourself
]

{ #category : 'accessing' }
MFPrecision >> increment: anInteger [

	increment := anInteger
]

{ #category : 'initialization' }
MFPrecision >> initialize [

	super initialize.
	increment := 1.
	priority := #auto.
	stripsZeros := false.
	mode := MFRoundingMode named: #halfExpand
]

{ #category : 'accessing' }
MFPrecision >> mode: aSymbol [

	mode := MFRoundingMode named: aSymbol
]

{ #category : 'private' }
MFPrecision >> prefersFractionTo: places [
	"Whether the limits for the fraction decide, and not the ones for significant digits, which would keep so many places."

	priority = #morePrecision ifTrue: [ ^ maximumFraction > places ].
	priority = #lessPrecision ifTrue: [ ^ maximumFraction <= places ].
	^ false
]

{ #category : 'accessing' }
MFPrecision >> priority: aSymbol [

	priority := aSymbol
]

{ #category : 'rounding' }
MFPrecision >> round: aMagnitude negative: aBoolean [

	^ self roundDecimal: (MFDecimal negative: aBoolean magnitude: aMagnitude)
]

{ #category : 'rounding' }
MFPrecision >> roundDecimal: aDecimal [
	"The rounding can add a digit: 0.9998 with three digits is 1.00. The limits for the fraction are compared with the places that are left then."

	| order places coefficient |
	maximumSignificant ifNil: [ ^ self roundFractionOf: aDecimal ].
	order := aDecimal order.
	places := maximumSignificant - 1 - order.
	coefficient := self coefficientOf: aDecimal places: places.
	(coefficient numberOfDigitsInBase: 10) > maximumSignificant ifTrue: [ order := order + 1 ].
	(self prefersFractionTo: maximumSignificant - 1 - order) ifTrue: [ ^ self roundFractionOf: aDecimal ].
	^ self shorten: coefficient places: places to: minimumSignificant - 1 - order
]

{ #category : 'private' }
MFPrecision >> roundFractionOf: aDecimal [

	^ self shorten: (self coefficientOf: aDecimal places: maximumFraction) places: maximumFraction to: minimumFraction
]

{ #category : 'initialization' }
MFPrecision >> setFraction: aMinimum to: aMaximum [

	minimumFraction := aMinimum.
	maximumFraction := aMaximum
]

{ #category : 'initialization' }
MFPrecision >> setSignificant: aMinimum to: aMaximum [

	minimumSignificant := aMinimum.
	maximumSignificant := aMaximum
]

{ #category : 'private' }
MFPrecision >> shorten: aCoefficient places: places to: aMinimum [
	"Remove the zeros at the end of the fraction, and keep the places that are asked for."

	| coefficient scale minimum |
	coefficient := aCoefficient.
	scale := places.
	minimum := aMinimum max: 0.
	scale < minimum ifTrue: [
			coefficient := coefficient * (10 raisedTo: minimum - scale).
			scale := minimum ].
	[ scale > minimum and: [ coefficient \\ 10 = 0 ] ] whileTrue: [
			coefficient := coefficient // 10.
			scale := scale - 1 ].
	(stripsZeros and: [ scale > 0 and: [ coefficient \\ (10 raisedTo: scale) = 0 ] ]) ifTrue: [
			coefficient := coefficient // (10 raisedTo: scale).
			scale := 0 ].
	^ MFRoundedNumber coefficient: coefficient scale: scale
]

{ #category : 'accessing' }
MFPrecision >> stripsZeros: aBoolean [
	"Whether 1.00 is written as 1."

	stripsZeros := aBoolean
]

{ #category : 'private' }
MFPrecision >> widenTo: places order: anInteger [

	maximumFraction ifNotNil: [ :limit | maximumFraction := limit max: places ].
	maximumSignificant ifNotNil: [ :limit | maximumSignificant := limit max: places + anInteger + 1 ]
]
