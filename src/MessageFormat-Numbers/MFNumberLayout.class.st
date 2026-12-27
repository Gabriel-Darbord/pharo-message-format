"
I hold all that a reader looks for in a text: the shapes of the number, the names around it, and the signs between its digits. A number format fills me from the data of its language.

I add the shapes that people type and the language does not write: a sign directly before the digits or before everything, and a currency or percent sign on the other side.
"
Class {
	#name : 'MFNumberLayout',
	#superclass : 'Object',
	#instVars : [
		'format',
		'foldsCase',
		'shapes',
		'names',
		'currencyNames',
		'signs'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFNumberLayout class >> for: aNumberFormat foldsCase: aBoolean [

	| result |
	result := self new
		          setFormat: aNumberFormat foldsCase: aBoolean;
		          yourself.
	aNumberFormat fillLayout: result.
	^ result
]

{ #category : 'adding' }
MFNumberLayout >> addCurrencyNames: aReadingNames [
	"Names beside the digits."

	currencyNames add: aReadingNames
]

{ #category : 'adding' }
MFNumberLayout >> addNames: aReadingNames [
	"Names around the number."

	names add: aReadingNames
]

{ #category : 'adding' }
MFNumberLayout >> addPattern: aNumberPattern [

	self
		addPattern: aNumberPattern
		exponent: 0
		value: nil
		rank: 1
]

{ #category : 'adding' }
MFNumberLayout >> addPattern: aNumberPattern exponent: anInteger value: aNumberOrNil rank: aRank [

	| mark before after |
	mark := self markOf: aNumberPattern.
	#( 0 -1 1 ) do: [ :sign |
			before := self partsOf: (aNumberPattern prefixFor: sign).
			after := self partsOf: (aNumberPattern suffixFor: sign).
			(self
				 shapesBefore: before
				 after: after
				 mark: mark
				 negative: sign = -1) do: [ :each |
					each setExponent: anInteger value: aNumberOrNil rank: aRank.
					self addShape: each ] ].
	before := self partsOf: (aNumberPattern prefixFor: 0).
	after := self partsOf: (aNumberPattern suffixFor: 0).
	#( #minusSign #plusSign ) do: [ :kind |
			| sign |
			sign := self partsOf: { (kind -> '') }.
			{
				(sign , before).
				(before , sign) } do: [ :parts |
					(self
						 shapesBefore: parts
						 after: after
						 mark: mark
						 negative: kind = #minusSign) do: [ :each |
							each setExponent: anInteger value: aNumberOrNil rank: aRank.
							self addShape: each ] ] ]
]

{ #category : 'adding' }
MFNumberLayout >> addShape: aShape [

	| known |
	known := shapes at: aShape before ifAbsentPut: [ OrderedCollection new ].
	(known includes: aShape) ifFalse: [ known add: aShape ]
]

{ #category : 'accessing' }
MFNumberLayout >> currencyNames [

	^ currencyNames
]

{ #category : 'accessing' }
MFNumberLayout >> foldsCase [

	^ foldsCase
]

{ #category : 'accessing' }
MFNumberLayout >> format [

	^ format
]

{ #category : 'accessing' }
MFNumberLayout >> groupSizes [

	^ format readableGroupSizes
]

{ #category : 'testing' }
MFNumberLayout >> hasSpecialAt: anIndex in: aFoldedText [
	"Whether the text says infinity there, or that it is no number."

	^ #( #infinity #nan ) anySatisfy: [ :each |
			  | text |
			  text := MFFoldedText fold: (format symbols symbolAt: each) foldsCase: foldsCase.
			  text isNotEmpty and: [ aFoldedText has: text at: anIndex ] ]
]

{ #category : 'testing' }
MFNumberLayout >> isDigit: aCharacterOrNil [

	^ signs anySatisfy: [ :each | each isDigit: aCharacterOrNil ]
]

{ #category : 'private' }
MFNumberLayout >> makeSigns [
	"One for the digits of the format, one for the digits 0 to 9, and one for the digits that the language calls its own. The signs that go with the digits come first, then the ones of the format."

	| formats |
	formats := OrderedCollection new.
	{
		format symbols system.
		'latn'.
		'native' } do: [ :each |
			| other |
			other := format copy
				         numberingSystem: each;
				         yourself.
			(formats anySatisfy: [ :known | known symbols system = other symbols system ]) ifFalse: [ formats add: other ] ].
	^ formats collect: [ :each |
			  | result |
			  result := MFNumberSigns new.
			  result digits: each symbols digits.
			  each addSignsTo: result.
			  format addSignsTo: result.
			  #( 'E' 'e' ) do: [ :sign | result addExponent: sign ].
			  result ]
]

{ #category : 'private' }
MFNumberLayout >> markOf: aNumberPattern [
	"What can stand on either side of the number, or nil."

	currencyNames ifNotEmpty: [ ^ #currency ].
	^ #( #percentSign #perMilleSign )
		  detect: [ :kind | (aNumberPattern prefixFor: 0) , (aNumberPattern suffixFor: 0) anySatisfy: [ :each | each key = kind ] ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MFNumberLayout >> minimumIntegerDigits [

	^ format leastInteger
]

{ #category : 'accessing' }
MFNumberLayout >> names [

	^ names
]

{ #category : 'private' }
MFNumberLayout >> partsOf: patternParts [
	"Each part with the texts that it can have. A part without a text goes away."

	| result |
	result := OrderedCollection new.
	patternParts do: [ :each |
			(each key = #currency and: [ currencyNames isNotEmpty ])
				ifTrue: [ result add: #currency -> #(  ) ]
				ifFalse: [ (self textsFor: each) ifNotEmpty: [ :texts | result add: each key -> texts ] ] ].
	^ result asArray
]

{ #category : 'private' }
MFNumberLayout >> plainTextFor: aKind [

	^ aKind
		  caseOf: {
				  ([ #minusSign ] -> [ '-' ]).
				  ([ #plusSign ] -> [ '+' ]).
				  ([ #percentSign ] -> [ '%' ]).
				  ([ #perMilleSign ] -> [ (Character codePoint: 16r2030) asString ]) }
		  otherwise: [ '' ]
]

{ #category : 'initialization' }
MFNumberLayout >> setFormat: aNumberFormat foldsCase: aBoolean [

	format := aNumberFormat.
	foldsCase := aBoolean.
	shapes := Dictionary new.
	names := OrderedCollection new.
	currencyNames := OrderedCollection new.
	signs := self makeSigns
]

{ #category : 'accessing' }
MFNumberLayout >> shapes [
	"By what they have before the digits."

	^ shapes
]

{ #category : 'private' }
MFNumberLayout >> shapesBefore: before after: after mark: aKindOrNil negative: aBoolean [
	"The shape itself, and the ones with the currency or the percent sign at another place: beside the digits or at the ends."

	| mark others left right |
	aKindOrNil ifNil: [ ^ { (MFNumberShape before: before after: after negative: aBoolean) } ].
	mark := self partsOf: { (aKindOrNil -> '') }.
	others := [ :parts | parts reject: [ :each | each key = aKindOrNil ] ].
	left := others value: before.
	right := others value: after.
	^ (left size + right size = (before size + after size)
		   ifTrue: [ #(  ) ]
		   ifFalse: [ { (MFNumberShape before: before after: after negative: aBoolean) } ]) , {
		  (MFNumberShape before: mark , left after: right negative: aBoolean).
		  (MFNumberShape before: left , mark after: right negative: aBoolean).
		  (MFNumberShape before: left after: mark , right negative: aBoolean).
		  (MFNumberShape before: left after: right , mark negative: aBoolean) }
]

{ #category : 'accessing' }
MFNumberLayout >> signsAt: anIndex in: aFoldedText [
	"For the digit there, or the decimal sign with a digit after it. nil when no number starts there."

	| character |
	character := aFoldedText at: anIndex.
	^ signs
		  detect: [ :each |
		  (each isDigit: character) or: [ (each isDecimal: character) and: [ each isDigit: (aFoldedText at: anIndex + 1) ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'private' }
MFNumberLayout >> textsFor: aPart [

	| texts |
	texts := aPart key = #literal
		         ifTrue: [ { aPart value } ]
		         ifFalse: [
				         {
					         (self plainTextFor: aPart key).
					         (format symbols textFor: aPart key) } ].
	^ ((texts collect: [ :each | MFFoldedText fold: each foldsCase: foldsCase ]) reject: [ :each | each isEmpty ]) asSet asArray
]
