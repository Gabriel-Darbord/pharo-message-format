"
I read one text. I follow all shapes of the layout from the left to the right and collect every meaning that reaches the end of the text. Meanwhile I note the furthest place where a shape did not fit: when there is no meaning, this is the place of the error.
"
Class {
	#name : 'MFNumberReading',
	#superclass : 'Object',
	#instVars : [
		'text',
		'layout',
		'meanings',
		'numbers',
		'failurePlace',
		'failureKind'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFNumberReading class >> read: aString with: aNumberLayout [

	^ self new
		  setText: aString layout: aNumberLayout;
		  run;
		  yourself
]

{ #category : 'private' }
MFNumberReading >> addMeaningsOf: aDecimal shape: aShape step: aStep ranks: ranks [
	"The name comes from the currency in the shape, or from the text around it."

	(aStep names ifNil: [ ranks ]) keysAndValuesDo: [ :name :rank |
			meanings add: (MFNumberMeaning
					 decimal: aDecimal
					 name: name
					 rank: (rank max: aShape rank)
					 place: (aStep names ifNil: [ self placeAround: aStep position ] ifNotNil: [ aStep place ])) ]
]

{ #category : 'private' }
MFNumberReading >> addNamed: someMeanings [
	"The meanings so far are the units that two names make. A unit with a name wins over them only when the format would write them in another way: `5 m/s` in the short form of English are no minutes per second. In Arabic hour and siemens have the same short name, so the text for kilometers per hour is also the one for kilometers per siemens, and has two meanings. The name can come from another width than the text for two units: `5 km/t` are kilometers per hour in the narrow form of Danish, and kilometers per tonne in the short one. This makes two meanings too. The same amount under another name is no second meaning."

	| same others |
	same := meanings select: [ :each | someMeanings anySatisfy: [ :named | self is: each sameAs: named ] ].
	others := meanings reject: [ :each | same includes: each ].
	same ifNotEmpty: [
			| best |
			best := (someMeanings , same collect: [ :each | each rank ]) min.
			others := others select: [ :each | each rank <= best ] thenCollect: [ :each | each withRank: best ] ].
	meanings := someMeanings , (same select: [ :each | someMeanings includes: each ]) , others
]

{ #category : 'private' }
MFNumberReading >> currenciesFrom: anInteger [

	| steps position |
	steps := OrderedCollection new.
	position := text skipSpacesFrom: anInteger.
	layout currencyNames do: [ :names |
			names
				textsAt: position
				in: text
				do: [ :found :ranks | steps add: (MFReadingStep at: position + found size names: ranks place: position) ] ].
	steps ifEmpty: [ self note: #name at: (self placeOfMistakeFrom: anInteger) ].
	^ steps
]

{ #category : 'errors' }
MFNumberReading >> error [

	^ self errorAt: failurePlace kind: failureKind reason: self reason
]

{ #category : 'errors' }
MFNumberReading >> errorAt: anInteger kind: aSymbol reason: aString [

	^ MFReadError
		  source: text source
		  start: (text sourcePositionAt: anInteger)
		  kind: aSymbol
		  reason: aString
]

{ #category : 'private' }
MFNumberReading >> findNumbersAt: anInteger [
	"A text after the number can start with a digit. So the number can also end before each place where such a text stands, near enough to the end of the text."

	| signs result |
	signs := (layout signsAt: anInteger in: text) ifNil: [
			         self
				         note: ((layout hasSpecialAt: anInteger in: text)
						          ifTrue: [ #special ]
						          ifFalse: [ #number ])
				         at: anInteger.
			         ^ #(  ) ].
	result := OrderedCollection withAll: (self scan: text at: anInteger signs: signs).
	layout digitTexts ifEmpty: [ ^ result ].
	(anInteger + 1 max: (text placeBefore: layout longestEnd)) to: text size do: [ :place |
			(layout digitTexts anySatisfy: [ :each | text has: each at: place ]) ifTrue: [
				result addAll: (self scan: (text upTo: place - 1) at: anInteger signs: signs) ] ].
	^ result
]

{ #category : 'private' }
MFNumberReading >> is: aMeaning sameAs: anotherMeaning [
	"Whether both say the same amount, also when the unit has two names."

	^ aMeaning = anotherMeaning or: [
		  aMeaning decimal = anotherMeaning decimal and: [ layout format isUnit: aMeaning name equalTo: anotherMeaning name ] ]
]

{ #category : 'accessing' }
MFNumberReading >> layout [

	^ layout
]

{ #category : 'private' }
MFNumberReading >> match: parts from: aStep [
	"All steps that these parts can lead to."

	^ parts inject: { aStep } into: [ :steps :part | steps flatCollect: [ :each | self matchPart: part from: each ] ]
]

{ #category : 'private' }
MFNumberReading >> matchPart: aPart from: aStep [

	| position |
	position := text skipSpacesFrom: aStep position.
	aPart key = #currency ifTrue: [ ^ self currenciesFrom: aStep position ].
	aPart value do: [ :each | (text has: each at: position) ifTrue: [ ^ { (aStep movedTo: position + each size) } ] ].
	self noteMissing: aPart key at: (self placeOfMistakeFrom: aStep position).
	^ #(  )
]

{ #category : 'accessing' }
MFNumberReading >> meanings [

	^ meanings
]

{ #category : 'errors' }
MFNumberReading >> note: aKind at: anInteger [
	"Keep the furthest place, and the reason that says most about it."

	| order |
	order := #( #sign #unexpected #number #name #digits #special #exponent #group ).
	(anInteger > failurePlace or: [ anInteger = failurePlace and: [ (order indexOf: aKind) > (order indexOf: failureKind) ] ])
		ifTrue: [
				failurePlace := anInteger.
				failureKind := aKind ]
]

{ #category : 'errors' }
MFNumberReading >> noteMissing: aKind at: anInteger [
	"The user knows whether the number has a sign, so before the digits only a percent sign is missing. Another text is missing when nothing stands in its place."

	(#( #percentSign #perMilleSign ) includes: aKind) ifTrue: [ ^ self note: #sign at: anInteger ].
	(#( #minusSign #plusSign ) includes: aKind) ifFalse: [ ^ self noteRestAt: anInteger ].
	numbers ifNotEmpty: [ self note: #sign at: anInteger ]
]

{ #category : 'errors' }
MFNumberReading >> noteRestAt: anInteger [

	| position |
	position := self placeOfMistakeFrom: anInteger.
	self
		note: (layout format readsNames
				 ifTrue: [ #name ]
				 ifFalse: [
						 position > text size
							 ifTrue: [ #sign ]
							 ifFalse: [ #unexpected ] ])
		at: position
]

{ #category : 'private' }
MFNumberReading >> numbersAt: anInteger [

	^ numbers at: anInteger ifAbsentPut: [ self findNumbersAt: anInteger ]
]

{ #category : 'private' }
MFNumberReading >> placeAround: anInteger [
	"Where the text around a number that ends there begins: after it, or when nothing follows, before it."

	| position |
	position := text skipSpacesFrom: anInteger.
	^ position > text size
		  ifTrue: [ text skipSpacesFrom: 1 ]
		  ifFalse: [ position ]
]

{ #category : 'errors' }
MFNumberReading >> placeOfMistakeFrom: anInteger [
	"The next character, but a space with a digit after it is itself the mistake."

	| position |
	position := text skipSpacesFrom: anInteger.
	^ (layout isDigit: (text at: position))
		  ifTrue: [ anInteger ]
		  ifFalse: [ position ]
]

{ #category : 'reading' }
MFNumberReading >> readAfterSignAt: anInteger with: names [
	"A sign before a word that says the number, or before the name of a unit that stands before the number. When nothing stands between the sign and the digits, the shapes have the sign themselves."

	layout shapesAfterSigns keysAndValuesDo: [ :kind :shapes |
			(layout textsOfSign: kind) do: [ :sign |
					(text has: sign at: anInteger) ifTrue: [
							| start |
							start := text skipSpacesFrom: anInteger + sign size.
							meanings addAll:
								((names meaningsOf: (text restFrom: start)) collect: [ :each | each negative: kind = #minusSign place: start ]).
							names
								startsAt: start
								in: text
								do: [ :position :ranksOf | position > start ifTrue: [ self readShapes: shapes from: position upTo: ranksOf ] ] ] ] ]
]

{ #category : 'reading' }
MFNumberReading >> readAt: anInteger with: names [

	meanings addAll: (names meaningsOf: (text restFrom: 1)).
	names startsAt: anInteger in: text do: [ :position :ranksOf | self readShapes: layout shapes from: position upTo: ranksOf ].
	self readAfterSignAt: anInteger with: names
]

{ #category : 'reading' }
MFNumberReading >> readShape: aShape from: aStep upTo: aBlock [

	| places |
	places := aShape value
		          ifNil: [ self numbersAt: (text skipSpacesFrom: aStep position) ]
		          ifNotNil: [ :value | { (aStep position -> value) } ].
	places do: [ :each |
			(self match: aShape after from: (aStep movedTo: each key)) do: [ :last |
					| ranks |
					ranks := aBlock value: (text restFrom: last position).
					ranks ifEmpty: [ self noteRestAt: last position ] ifNotEmpty: [
							self
								addMeaningsOf: (aShape decimalFor: each value)
								shape: aShape
								step: last
								ranks: ranks ] ] ]
]

{ #category : 'reading' }
MFNumberReading >> readShapes: aDictionary from: anInteger upTo: aBlock [
	"Read a number that starts there. The block answers the ranks of the names for what stands after it."

	aDictionary keysAndValuesDo: [ :before :shapes |
			(self match: before from: (MFReadingStep at: anInteger)) do: [ :step |
				shapes do: [ :shape | self readShape: shape from: step upTo: aBlock ] ] ]
]

{ #category : 'errors' }
MFNumberReading >> reason [

	| rest |
	rest := failurePlace > text size
		        ifTrue: [ 'the text ends' ]
		        ifFalse: [ '"{1}" stands' format: { (text sourceCharacterAt: failurePlace) asString } ].
	^ failureKind
		  caseOf: {
				  ([ #empty ] -> [ 'the text is empty' ]).
				  ([ #sign ] -> [ rest , ' where the number still needs a sign' ]).
				  ([ #number ] -> [ rest , ' where a number must start' ]).
				  ([ #name ] -> [ rest , (' where a known {1} must be' format: { layout format nameKind }) ]).
				  ([ #digits ] -> [ 'the digits come from two numbering systems' ]).
				  ([ #special ] -> [ 'this is no exact number' ]).
				  ([ #exponent ] -> [ 'the exponent is greater than {1}' format: { MFDecimal maximumExponent } ]).
				  ([ #group ] -> [ rest , ' where no group of digits ends' ]) }
		  otherwise: [ rest , ' after the end of the number' ]
]

{ #category : 'reading' }
MFNumberReading >> run [

	| start named |
	start := text skipSpacesFrom: 1.
	start > text size ifTrue: [ ^ self note: #empty at: start ].
	self note: #sign at: start.
	layout names do: [ :names | self readAt: start with: names ].
	named := meanings.
	meanings := OrderedCollection new.
	layout names do: [ :names | self readAt: start with: names pairs ].
	named ifNotEmpty: [ self addNamed: named ]
]

{ #category : 'private' }
MFNumberReading >> scan: aFoldedText at: anInteger signs: someSigns [

	^ (MFNumberScanner
		   for: self
		   signs: someSigns
		   in: aFoldedText
		   at: anInteger) numbers
]

{ #category : 'initialization' }
MFNumberReading >> setText: aString layout: aNumberLayout [

	text := MFFoldedText from: aString foldsCase: aNumberLayout foldsCase.
	layout := aNumberLayout.
	meanings := OrderedCollection new.
	numbers := Dictionary new.
	failurePlace := 0
]

{ #category : 'accessing' }
MFNumberReading >> text [

	^ text
]
