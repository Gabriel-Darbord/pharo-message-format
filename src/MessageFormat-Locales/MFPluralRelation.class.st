"
I am one comparison of a plural rule, such as `n % 100 = 3..10` or `v != 0`.
"
Class {
	#name : 'MFPluralRelation',
	#superclass : 'Object',
	#instVars : [
		'operand',
		'modulus',
		'isNegated',
		'ranges'
	],
	#category : 'MessageFormat-Locales-Plurals',
	#package : 'MessageFormat-Locales',
	#tag : 'Plurals'
}

{ #category : 'instance creation' }
MFPluralRelation class >> from: aString [
	"Read `n % 100 != 3..10,15`."

	| sides operand |
	sides := (aString copyReplaceAll: '!=' with: '=') splitOn: $=.
	operand := sides first substrings: ' %'.
	^ self new
		  setOperand: operand first asSymbol
		  modulus: (operand size > 1 ifTrue: [ operand second asInteger ])
		  isNegated: (aString includesSubstring: '!=')
		  ranges: ((sides second splitOn: $,) collect: [ :each | self rangeFrom: each trimBoth ]);
		  yourself
]

{ #category : 'instance creation' }
MFPluralRelation class >> rangeFrom: aString [

	| ends |
	ends := (aString copyReplaceAll: '..' with: '.') splitOn: $..
	^ ends first asInteger to: ends last asInteger
]

{ #category : 'testing' }
MFPluralRelation >> matches: someOperands [
	"A range holds whole numbers only: 1.5 is not in 1..2."

	| value isInRange |
	value := someOperands perform: operand.
	modulus ifNotNil: [ value := value \\ modulus ].
	isInRange := value isInteger and: [ ranges anySatisfy: [ :each | value between: each first and: each last ] ].
	^ isInRange ~= isNegated
]

{ #category : 'initialization' }
MFPluralRelation >> setOperand: aSymbol modulus: anInteger isNegated: aBoolean ranges: aCollection [

	operand := aSymbol.
	modulus := anInteger.
	isNegated := aBoolean.
	ranges := aCollection
]
