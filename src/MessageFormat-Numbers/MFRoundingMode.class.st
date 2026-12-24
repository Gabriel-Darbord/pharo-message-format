"
I say when a quotient that is not exact goes up. My names are the ones of ECMAScript: `halfExpand` is the rounding of school, `halfEven` the one of banks, `trunc` cuts the digits off. `halfOdd` and `unnecessary`, which refuses to round, are of ICU.

```
((MFRoundingMode named: #halfEven) divide: 5 by: 2 negative: false)
"""">>> 2""""
```
"
Class {
	#name : 'MFRoundingMode',
	#superclass : 'Object',
	#instVars : [
		'name',
		'rule'
	],
	#classInstVars : [
		'all'
	],
	#category : 'MessageFormat-Numbers-Values',
	#package : 'MessageFormat-Numbers',
	#tag : 'Values'
}

{ #category : 'private' }
MFRoundingMode class >> all [
	"A rule gets the quotient without its fraction, where the fraction stands beside one half (-1, 0 or 1), and whether the number is negative."

	^ all ifNil: [
			  all := Dictionary new.
			  {
				  (#trunc -> [ :quotient :half :negative | false ]).
				  (#expand -> [ :quotient :half :negative | true ]).
				  (#floor -> [ :quotient :half :negative | negative ]).
				  (#ceil -> [ :quotient :half :negative | negative not ]).
				  (#halfTrunc -> [ :quotient :half :negative | half > 0 ]).
				  (#halfExpand -> [ :quotient :half :negative | half >= 0 ]).
				  (#halfFloor -> [ :quotient :half :negative | half > 0 or: [ half = 0 and: [ negative ] ] ]).
				  (#halfCeil -> [ :quotient :half :negative | half > 0 or: [ half = 0 and: [ negative not ] ] ]).
				  (#halfEven -> [ :quotient :half :negative | half > 0 or: [ half = 0 and: [ quotient odd ] ] ]).
				  (#halfOdd -> [ :quotient :half :negative | half > 0 or: [ half = 0 and: [ quotient even ] ] ]).
				  (#unnecessary
				   -> [ :quotient :half :negative | MFError signal: 'The number needs a rounding, and the rounding mode allows none' ]) } do: [
				  :each | all at: each key put: (self new setName: each key rule: each value) ].
			  all ]
]

{ #category : 'instance creation' }
MFRoundingMode class >> named: aSymbol [

	^ self all at: aSymbol
]

{ #category : 'accessing' }
MFRoundingMode class >> names [

	^ self all keys
]

{ #category : 'arithmetic' }
MFRoundingMode >> divide: aNumerator by: aDenominator negative: aBoolean [
	"The quotient of two positive integers as an integer. The flag is the sign of the number that they come from."

	| quotient rest |
	quotient := aNumerator // aDenominator.
	rest := aNumerator - (quotient * aDenominator).
	rest = 0 ifTrue: [ ^ quotient ].
	^ (rule value: quotient value: (rest * 2 - aDenominator) sign value: aBoolean)
		  ifTrue: [ quotient + 1 ]
		  ifFalse: [ quotient ]
]

{ #category : 'accessing' }
MFRoundingMode >> name [

	^ name
]

{ #category : 'printing' }
MFRoundingMode >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'initialization' }
MFRoundingMode >> setName: aSymbol rule: aBlock [

	name := aSymbol.
	rule := aBlock
]
