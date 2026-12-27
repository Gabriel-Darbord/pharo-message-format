"
I write two numbers as a range, each of them as my number format does it. MFNumberFormat has messages that use me:

```smalltalk
(MFNumberFormat locale: 'en') formatFrom: 3 to: 5
"">>> '3–5'""
```

```smalltalk
(MFUnitFormat locale: 'sl')
	unit: 'meter';
	display: 'long';
	formatFrom: 1 to: 2
"">>> '1–2 metra'""
```

What both numbers have is written once. The rules are the ones of LDML and ICU:
- The name of a unit or of a currency is always shared. The language says which plural form a range takes.
- A sign, a currency symbol and a percent sign are shared together when they have more than one character: `USD 3.00–5.00`, but `$3.00 – $5.00`.
- Two numbers that look the same are written as one that is not exact: `~3`.
"
Class {
	#name : 'MFNumberRangeFormat',
	#superclass : 'Object',
	#instVars : [
		'format'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'instance creation' }
MFNumberRangeFormat class >> on: aNumberFormat [

	^ self new
		  format: aNumberFormat;
		  yourself
]

{ #category : 'private' }
MFNumberRangeFormat >> categoryFor: someNumberPieces to: otherNumberPieces [

	^ format locale
		  rangeCategoryFrom: (format categoryOrOtherOf: someNumberPieces number)
		  to: (format categoryOrOtherOf: otherNumberPieces number)
]

{ #category : 'formatting' }
MFNumberRangeFormat >> categoryFrom: aDecimal to: anotherDecimal [

	| start end |
	start := format piecesFor: aDecimal.
	end := format piecesFor: anotherDecimal.
	^ (start isWrittenAs: end)
		  ifTrue: [ format categoryOrOtherOf: start number ]
		  ifFalse: [ self categoryFor: start to: end ]
]

{ #category : 'accessing' }
MFNumberRangeFormat >> format: aNumberFormat [

	format := aNumberFormat
]

{ #category : 'private' }
MFNumberRangeFormat >> join: someParts with: otherParts isSpaced: aBoolean [
	"With more than digits before the sign of the range, a space on both sides makes it easier to read."

	| sign |
	sign := (MFTemplate from: format symbols rangePattern) pieces second.
	aBoolean ifTrue: [ sign := self spaced: sign ].
	^ (OrderedCollection withAll: someParts)
		  add: #literal -> sign;
		  addAll: otherParts;
		  yourself
]

{ #category : 'formatting' }
MFNumberRangeFormat >> partsFrom: aDecimal to: anotherDecimal [

	| start end numbers |
	start := format piecesFor: aDecimal.
	end := format piecesFor: anotherDecimal.
	(start isWrittenAs: end) ifTrue: [ ^ format wrap: (format joinPieces: (format approximatePiecesFor: aDecimal)) for: start number ].
	numbers := ((start hasSameAffixesAs: end) and: [ start affixSize > 1 ])
		           ifTrue: [
				           | digits |
				           digits := self join: start digits with: end digits isSpaced: start hasExponent.
				           format join: start prefix with: digits with: start suffix ]
		           ifFalse: [
		           self
			           join: (format joinPieces: start)
			           with: (format joinPieces: end)
			           isSpaced: (start hasExponent or: [ start affixSize > 0 ]) ].
	^ format wrap: numbers category: (self writtenCategoryFor: start to: end)
]

{ #category : 'private' }
MFNumberRangeFormat >> spaced: aString [

	^ String streamContents: [ :stream |
			  aString first = Character space ifFalse: [ stream space ].
			  stream nextPutAll: aString.
			  aString last = Character space ifFalse: [ stream space ] ]
]

{ #category : 'private' }
MFNumberRangeFormat >> writtenCategoryFor: someNumberPieces to: otherNumberPieces [
	"The category whose text stands around the range. In Arabic and Hebrew the word for one day or two days says the number too, so both ends would be lost. The form for all other numbers has a place for them."

	| category |
	category := self categoryFor: someNumberPieces to: otherNumberPieces.
	^ (format wrapperHidesNumber: category)
		  ifTrue: [ 'other' ]
		  ifFalse: [ category ]
]
