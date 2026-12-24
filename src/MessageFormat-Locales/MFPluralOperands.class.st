"
I am a number as a plural rule sees it: the digits that are written count, not only the value. `1` and `1.0` are not the same.

The rules name my parts with letters: `n` the value, `i` its integer digits, `v` the number of fraction digits, `f` the fraction digits, `w` and `t` the same without zeros at the end, and `c` or `e` the exponent of a compact form such as 1M.
"
Class {
	#name : 'MFPluralOperands',
	#superclass : 'Object',
	#instVars : [
		'integer',
		'fraction',
		'fractionSize',
		'exponent'
	],
	#category : 'MessageFormat-Locales-Plurals',
	#package : 'MessageFormat-Locales',
	#tag : 'Plurals'
}

{ #category : 'instance creation' }
MFPluralOperands class >> from: aString [
	"Read a decimal number, with an exponent when it has a `c` or an `e`: `1.20`, `1c6`."

	| parts mantissa |
	parts := (aString copyReplaceAll: 'c' with: 'e') splitOn: $e.
	mantissa := (parts first copyWithoutAll: '-+') splitOn: $..
	^ self
		  integer: (Integer readFrom: mantissa first)
		  fraction: (mantissa at: 2 ifAbsent: [ '' ])
		  exponent: (Integer readFrom: (parts at: 2 ifAbsent: [ '0' ]))
]

{ #category : 'instance creation' }
MFPluralOperands class >> integer: anInteger fraction: aString exponent: anExponent [
	"aString has the fraction digits that are written, zeros at the end included."

	^ self new
		  setInteger: anInteger fraction: aString exponent: anExponent;
		  yourself
]

{ #category : 'operands' }
MFPluralOperands >> c [

	^ exponent
]

{ #category : 'operands' }
MFPluralOperands >> e [

	^ exponent
]

{ #category : 'operands' }
MFPluralOperands >> f [

	^ self numberFrom: fraction
]

{ #category : 'operands' }
MFPluralOperands >> i [

	^ integer
]

{ #category : 'operands' }
MFPluralOperands >> n [
	"The value, without a sign."

	^ integer + (self t / (10 raisedTo: self w))
]

{ #category : 'private' }
MFPluralOperands >> numberFrom: digits [

	^ digits isEmpty
		  ifTrue: [ 0 ]
		  ifFalse: [ Integer readFrom: digits ]
]

{ #category : 'initialization' }
MFPluralOperands >> setInteger: anInteger fraction: aString exponent: anExponent [
	"With an exponent the value is the whole number: 1.2c6 is 1200000, and 1.2e-3 is 0.0012."

	| digits size |
	exponent := anExponent.
	digits := anInteger * (10 raisedTo: aString size) + (self numberFrom: aString).
	size := aString size - exponent.
	size < 0 ifTrue: [
			digits := digits * (10 raisedTo: size negated).
			size := 0 ].
	integer := digits // (10 raisedTo: size).
	fractionSize := size.
	fraction := size = 0
		            ifTrue: [ '' ]
		            ifFalse: [ digits \\ (10 raisedTo: size) printPaddedWith: $0 to: size ]
]

{ #category : 'private' }
MFPluralOperands >> shortFraction [

	^ fraction trimRight: [ :each | each = $0 ]
]

{ #category : 'operands' }
MFPluralOperands >> t [

	^ self numberFrom: self shortFraction
]

{ #category : 'operands' }
MFPluralOperands >> v [

	^ fractionSize
]

{ #category : 'operands' }
MFPluralOperands >> w [

	^ self shortFraction size
]
