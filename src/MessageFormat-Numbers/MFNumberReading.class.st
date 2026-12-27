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
MFNumberReading >> currenciesAt: anInteger [

	| steps |
	steps := OrderedCollection new.
	layout currencyNames do: [ :names |
			names
				textsAt: anInteger
				in: text
				do: [ :found :ranks | steps add: (MFReadingStep at: anInteger + found size names: ranks place: anInteger) ] ].
	steps ifEmpty: [ self note: #name at: anInteger ].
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

	(layout signsAt: anInteger in: text) ifNotNil: [ :signs | ^ (MFNumberScanner for: self signs: signs at: anInteger) numbers ].
	self
		note: ((layout hasSpecialAt: anInteger in: text)
				 ifTrue: [ #special ]
				 ifFalse: [ #number ])
		at: anInteger.
	^ #(  )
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
	aPart key = #currency ifTrue: [ ^ self currenciesAt: position ].
	aPart value do: [ :each | (text has: each at: position) ifTrue: [ ^ { (aStep movedTo: position + each size) } ] ].
	self noteMissing: aPart key at: position.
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
	"A space with a digit after it is itself the mistake."

	| position |
	position := text skipSpacesFrom: anInteger.
	(layout isDigit: (text at: position)) ifTrue: [ position := anInteger ].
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

{ #category : 'reading' }
MFNumberReading >> readShape: aShape from: aStep upTo: afters [

	| places |
	places := aShape value
		          ifNil: [ self numbersAt: (text skipSpacesFrom: aStep position) ]
		          ifNotNil: [ :value | { (aStep position -> value) } ].
	places do: [ :each |
			(self match: aShape after from: (aStep movedTo: each key)) do: [ :last |
					afters
						at: (text restFrom: last position)
						ifPresent: [ :ranks |
								self
									addMeaningsOf: (aShape decimalFor: each value)
									shape: aShape
									step: last
									ranks: ranks ]
						ifAbsent: [ self noteRestAt: last position ] ] ]
]

{ #category : 'reading' }
MFNumberReading >> readShapesFrom: anInteger upTo: afters [
	"Read a number that starts there. The dictionary has what can stand after it."

	layout shapes keysAndValuesDo: [ :before :shapes |
			(self match: before from: (MFReadingStep at: anInteger)) do: [ :step |
				shapes do: [ :shape | self readShape: shape from: step upTo: afters ] ] ]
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

	| start whole |
	start := text skipSpacesFrom: 1.
	start > text size ifTrue: [ ^ self note: #empty at: start ].
	self note: #sign at: start.
	whole := text restFrom: 1.
	layout names do: [ :names |
			meanings addAll: (names meaningsOf: whole).
			names wrappers keysAndValuesDo: [ :before :afters |
				(text has: before at: start) ifTrue: [ self readShapesFrom: start + before size upTo: afters ] ] ]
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
