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
		'signs',
		'shapesAfterSigns',
		'digitTexts',
		'longestEnd'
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

	| mark written plain |
	mark := self markOf: aNumberPattern.
	written := #( 0 -1 1 ) collect: [ :sign |
			           self
				           shapesBefore: (self partsOf: (aNumberPattern prefixFor: sign))
				           after: (self partsOf: (aNumberPattern suffixFor: sign))
				           mark: mark
				           negative: sign = -1 ].
	plain := written first reject: [ :each | each hasSign ].
	written , { (self shapesWithFreeSign: plain) } do: [ :each |
			each do: [ :shape |
					shape setExponent: anInteger value: aNumberOrNil rank: aRank.
					self addShape: shape to: shapes ] ].
	plain do: [ :each |
			self addShape: each to: (shapesAfterSigns at: #plusSign).
			self addShape: each asNegative to: (shapesAfterSigns at: #minusSign) ]
]

{ #category : 'adding' }
MFNumberLayout >> addShape: aShape to: aDictionary [

	| known |
	known := aDictionary at: aShape before ifAbsentPut: [ OrderedCollection new ].
	(known includes: aShape) ifFalse: [ known add: aShape ]
]

{ #category : 'accessing' }
MFNumberLayout >> currencyNames [

	^ currencyNames
]

{ #category : 'accessing' }
MFNumberLayout >> digitTexts [
	"What can stand directly after a number and starts with a digit itself, such as the `0` that Traditional Chinese writes after the number of decades."

	^ digitTexts ifNil: [ digitTexts := self findDigitTexts ]
]

{ #category : 'private' }
MFNumberLayout >> findDigitTexts [

	| texts |
	texts := Set new.
	shapes do: [ :some | some do: [ :shape | shape after do: [ :part | texts addAll: part value ] ] ].
	names do: [ :each | texts addAll: each textsAfterNumbers ].
	^ texts select: [ :each | each isNotEmpty and: [ self isDigit: each first ] ]
]

{ #category : 'private' }
MFNumberLayout >> findLongestEnd [
	"A unit can have two names after the number."

	| result |
	result := 0.
	shapes do: [ :some | some do: [ :shape | result := result max: (shape after sumNumbers: [ :part | self longestTextOf: part ]) ] ].
	^ result + (2 * (self longestIn: names))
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

{ #category : 'accessing' }
MFNumberLayout >> longestEnd [
	"How many characters can stand after a number at most, without the spaces."

	^ longestEnd ifNil: [ longestEnd := self findLongestEnd ]
]

{ #category : 'private' }
MFNumberLayout >> longestIn: someReadingNames [

	^ someReadingNames inject: 0 into: [ :size :each | size max: each longest ]
]

{ #category : 'private' }
MFNumberLayout >> longestTextOf: aPart [

	aPart key = #currency ifTrue: [ ^ self longestIn: currencyNames ].
	^ aPart value inject: 0 into: [ :size :each | size max: each size ]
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
			  {
				  (each symbols symbolAt: 'exponential').
				  'E'.
				  'e' } do: [ :sign | result addExponent: sign ].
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
	shapesAfterSigns := Dictionary new.
	#( #minusSign #plusSign ) do: [ :each | shapesAfterSigns at: each put: Dictionary new ].
	names := OrderedCollection new.
	currencyNames := OrderedCollection new.
	signs := self makeSigns
]

{ #category : 'accessing' }
MFNumberLayout >> shapes [
	"By what they have before the digits."

	^ shapes
]

{ #category : 'accessing' }
MFNumberLayout >> shapesAfterSigns [
	"The shapes that follow a sign and the name of a unit, as in the Turkish `-%40`: by the kind of the sign, and then as shapes."

	^ shapesAfterSigns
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

{ #category : 'private' }
MFNumberLayout >> shapesWithFreeSign: someShapes [
	"The same shapes with a sign before everything, and with a sign directly before the digits. A shape that has a sign of its own gets no second one."

	^ #( #minusSign #plusSign ) flatCollect: [ :kind |
			  | sign |
			  sign := self partsOf: { (kind -> '') }.
			  someShapes flatCollect: [ :each |
					  {
						  (sign , each before).
						  (each before , sign) } collect: [ :before | MFNumberShape before: before after: each after negative: kind = #minusSign ] ] ]
]

{ #category : 'accessing' }
MFNumberLayout >> signsAt: anIndex in: aFoldedText [
	"For the digit there, or the decimal sign with a digit after it. nil when no number starts there."

	| character |
	character := aFoldedText at: anIndex.
	^ signs
		  detect: [ :each |
				  (each isDigit: character) or: [
					  (each isDecimal: (each signAt: anIndex in: aFoldedText)) and: [ each isDigit: (aFoldedText at: anIndex + 1) ] ] ]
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

{ #category : 'accessing' }
MFNumberLayout >> textsOfSign: aKind [

	^ self textsFor: aKind -> ''
]
