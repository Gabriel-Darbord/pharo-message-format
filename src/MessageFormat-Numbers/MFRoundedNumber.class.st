"
I am a number after the rounding, with exactly the digits to write: `coefficient` has all digits as an integer, and the last `scale` of them are the fraction. 1.50 has the coefficient 150 and the scale 2.

`exponent` is the power of ten that a compact or scientific form writes in another way: 1.5M has the exponent 6.
"
Class {
	#name : 'MFRoundedNumber',
	#superclass : 'Object',
	#instVars : [
		'coefficient',
		'scale',
		'exponent',
		'isNegative'
	],
	#category : 'MessageFormat-Numbers-Values',
	#package : 'MessageFormat-Numbers',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFRoundedNumber class >> coefficient: anInteger scale: aScale [

	^ self new
		  setCoefficient: anInteger scale: aScale;
		  yourself
]

{ #category : 'accessing' }
MFRoundedNumber >> coefficient [

	^ coefficient
]

{ #category : 'accessing' }
MFRoundedNumber >> exponent [

	^ exponent
]

{ #category : 'accessing' }
MFRoundedNumber >> exponent: anInteger [

	exponent := anInteger
]

{ #category : 'accessing' }
MFRoundedNumber >> fractionDigits [

	scale = 0 ifTrue: [ ^ '' ].
	^ coefficient \\ (10 raisedTo: scale) printPaddedWith: $0 to: scale
]

{ #category : 'initialization' }
MFRoundedNumber >> initialize [

	super initialize.
	isNegative := false
]

{ #category : 'accessing' }
MFRoundedNumber >> integerPart [

	^ scale = 0
		  ifTrue: [ coefficient ]
		  ifFalse: [ coefficient // (10 raisedTo: scale) ]
]

{ #category : 'testing' }
MFRoundedNumber >> isNegative [
	"Whether the digits stand for a number below zero. My values never have a sign."

	^ isNegative
]

{ #category : 'accessing' }
MFRoundedNumber >> isNegative: aBoolean [

	isNegative := aBoolean
]

{ #category : 'testing' }
MFRoundedNumber >> isZero [

	^ coefficient = 0
]

{ #category : 'accessing' }
MFRoundedNumber >> mantissa [
	"The same digits without the exponent."

	^ self class coefficient: coefficient scale: scale
]

{ #category : 'accessing' }
MFRoundedNumber >> order [
	"The power of ten of my first digit."

	^ coefficient = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ (coefficient numberOfDigitsInBase: 10) - 1 - scale ]
]

{ #category : 'converting' }
MFRoundedNumber >> pluralOperands [

	^ MFPluralOperands integer: self integerPart fraction: self fractionDigits exponent: exponent
]

{ #category : 'printing' }
MFRoundedNumber >> printOn: aStream [

	aStream print: self integerPart.
	scale > 0 ifTrue: [
			aStream
				nextPut: $.;
				nextPutAll: self fractionDigits ].
	exponent > 0 ifTrue: [
			aStream
				nextPut: $c;
				print: exponent ]
]

{ #category : 'initialization' }
MFRoundedNumber >> setCoefficient: anInteger scale: aScale [

	coefficient := anInteger.
	scale := aScale.
	exponent := 0
]

{ #category : 'accessing' }
MFRoundedNumber >> value [
	"The number that is written, without the exponent and the sign."

	^ coefficient / (10 raisedTo: scale)
]
