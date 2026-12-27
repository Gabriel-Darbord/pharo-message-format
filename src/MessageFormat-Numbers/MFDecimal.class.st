"
I am the exact value of a number to write: a sign and a magnitude, which is an integer or a fraction. The sign is apart, because -0 has one too. A float stands for the shortest decimal number that Pharo prints for it, so 0.1 is one tenth.

```
(MFDecimal from: 0.1) magnitude
"""">>> (1/10)""""

(MFDecimal readFrom: '-1.50e3') magnitude
"""">>> 1500""""
```
"
Class {
	#name : 'MFDecimal',
	#superclass : 'Object',
	#instVars : [
		'negative',
		'magnitude',
		'special'
	],
	#category : 'MessageFormat-Numbers-Values',
	#package : 'MessageFormat-Numbers',
	#tag : 'Values'
}

{ #category : 'private' }
MFDecimal class >> digitsFrom: aStream [

	^ String streamContents: [ :digits |
		  [ aStream atEnd not and: [ aStream peek between: $0 and: $9 ] ] whileTrue: [ digits nextPut: aStream next ] ]
]

{ #category : 'private' }
MFDecimal class >> exponentFrom: aStream [

	| isNegative digits exponent |
	isNegative := aStream peekFor: $-.
	isNegative ifFalse: [ aStream peekFor: $+ ].
	digits := self digitsFrom: aStream.
	digits ifEmpty: [ ^ nil ].
	exponent := Integer readFrom: digits.
	exponent > self maximumExponent ifTrue: [ ^ nil ].
	^ isNegative
		  ifTrue: [ exponent negated ]
		  ifFalse: [ exponent ]
]

{ #category : 'instance creation' }
MFDecimal class >> from: aNumber [
	"Any real number: an integer, a fraction, a scaled decimal or a float."

	aNumber isFloat ifTrue: [ ^ self fromFloat: aNumber ].
	^ self negative: aNumber negative magnitude: aNumber asFraction abs
]

{ #category : 'private' }
MFDecimal class >> fromFloat: aFloat [

	aFloat isNaN ifTrue: [ ^ self negative: false special: #nan ].
	aFloat isInfinite ifTrue: [ ^ self negative: aFloat negative special: #infinity ].
	^ self negative: aFloat sign < 0 | (aFloat = 0.0 and: [ aFloat signBit = 1 ]) magnitude: aFloat abs asMinimalDecimalFraction
]

{ #category : 'accessing' }
MFDecimal class >> maximumExponent [
	"A text can ask for 1e999999999, and writing all its digits would stop the program. No float goes further than 308."

	^ 1000
]

{ #category : 'private' }
MFDecimal class >> negative: aBoolean magnitude: aNumber [

	^ self new setNegative: aBoolean magnitude: aNumber special: nil
]

{ #category : 'private' }
MFDecimal class >> negative: aBoolean special: aSymbol [

	^ self new setNegative: aBoolean magnitude: 0 special: aSymbol
]

{ #category : 'instance creation' }
MFDecimal class >> readFrom: aString [
	"Read a number literal of the standard, as JSON writes numbers. Answer nil for all other text, and for an exponent beyond my limit."

	| stream isNegative digits fraction exponent |
	stream := aString readStream.
	isNegative := stream peekFor: $-.
	digits := self digitsFrom: stream.
	(digits isEmpty or: [ digits size > 1 and: [ digits first = $0 ] ]) ifTrue: [ ^ nil ].
	fraction := ''.
	(stream peekFor: $.) ifTrue: [
			fraction := self digitsFrom: stream.
			fraction ifEmpty: [ ^ nil ] ].
	exponent := 0.
	(stream atEnd not and: [ 'eE' includes: stream peek ]) ifTrue: [
			stream next.
			exponent := (self exponentFrom: stream) ifNil: [ ^ nil ] ].
	stream atEnd ifFalse: [ ^ nil ].
	^ self negative: isNegative magnitude: (Integer readFrom: digits , fraction) * (10 raisedTo: exponent - fraction size)
]

{ #category : 'arithmetic' }
MFDecimal >> * aNumber [
	"Only a positive number, such as the 100 of a percentage."

	^ self class new setNegative: negative magnitude: magnitude * aNumber special: special
]

{ #category : 'comparing' }
MFDecimal >> = anObject [

	^ self species = anObject species and: [
		  negative = anObject isNegative and: [ magnitude = anObject magnitude and: [ special = anObject special ] ] ]
]

{ #category : 'converting' }
MFDecimal >> asIntegerDecimal [
	"Without the fraction digits."

	^ self class new setNegative: negative magnitude: magnitude truncated special: special
]

{ #category : 'converting' }
MFDecimal >> asNumber [
	"The integer or fraction that I stand for, or a float when there is none."

	special = #nan ifTrue: [ ^ Float nan ].
	special = #infinity ifTrue: [
			^ negative
				  ifTrue: [ Float infinity negated ]
				  ifFalse: [ Float infinity ] ].
	^ negative
		  ifTrue: [ magnitude negated ]
		  ifFalse: [ magnitude ]
]

{ #category : 'comparing' }
MFDecimal >> hasSameSignAs: aDecimal [
	"-0 and 0 are the same number, so they have the same sign. -0 and 0.4 do not."

	^ negative = aDecimal isNegative or: [ self isZero and: [ aDecimal isZero ] ]
]

{ #category : 'comparing' }
MFDecimal >> hash [

	^ (negative hash bitXor: magnitude hash) bitXor: special hash
]

{ #category : 'testing' }
MFDecimal >> isFinite [

	^ special isNil
]

{ #category : 'testing' }
MFDecimal >> isInteger [

	^ special isNil and: [ magnitude isInteger ]
]

{ #category : 'testing' }
MFDecimal >> isNegative [
	"Also true for -0."

	^ negative
]

{ #category : 'testing' }
MFDecimal >> isZero [
	"Also true for -0."

	^ special isNil and: [ magnitude isZero ]
]

{ #category : 'accessing' }
MFDecimal >> magnitude [

	^ magnitude
]

{ #category : 'accessing' }
MFDecimal >> order [
	"The power of ten of my first digit: 2 for 123, and -1 for 0.5. Zero has 0."

	| guess |
	magnitude isZero ifTrue: [ ^ 0 ].
	magnitude isInteger ifTrue: [ ^ (magnitude numberOfDigitsInBase: 10) - 1 ].
	guess := (magnitude numerator numberOfDigitsInBase: 10) - (magnitude denominator numberOfDigitsInBase: 10).
	^ magnitude < (10 raisedTo: guess)
		  ifTrue: [ guess - 1 ]
		  ifFalse: [ guess ]
]

{ #category : 'converting' }
MFDecimal >> plainText [
	"All my digits in the shortest way, such as `-1.5`: this is how a message writes the key of a variant. nil when the digits never end, as for a third, and when I am no number."

	| scaled count digits |
	special ifNotNil: [ ^ nil ].
	scaled := magnitude.
	count := 0.
	[ scaled isInteger ] whileFalse: [
			(scaled denominator \\ 2 = 0 or: [ scaled denominator \\ 5 = 0 ]) ifFalse: [ ^ nil ].
			scaled := scaled * 10.
			count := count + 1 ].
	digits := scaled printString.
	count > 0 ifTrue: [
			digits := digits padLeftTo: count + 1 with: $0.
			digits := '{1}.{2}' format: {
					          (digits allButLast: count).
					          (digits last: count) } ].
	^ (negative and: [ scaled > 0 ])
		  ifTrue: [ '-' , digits ]
		  ifFalse: [ digits ]
]

{ #category : 'printing' }
MFDecimal >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self asNumber;
		nextPut: $)
]

{ #category : 'initialization' }
MFDecimal >> setNegative: aBoolean magnitude: aNumber special: aSymbol [

	negative := aBoolean.
	magnitude := aNumber.
	special := aSymbol
]

{ #category : 'accessing' }
MFDecimal >> special [
	"#nan, #infinity or nil."

	^ special
]
