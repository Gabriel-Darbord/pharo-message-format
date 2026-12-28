"
I find the currencies or the units that a text can stand for. One text can have several, such as `kr` for the crowns of four countries, and each has a rank: 1 when the format writes the text itself, 2 when the language knows it as another form.

- `texts` are names that stand before or after a number, by their first character.
- `wrappers` are names around a number: the text before it, then the text after it.
- `words` are names that say the number too, such as the Arabic word for two days.
- `pairs` finds the units that are put together from two of my names.

"
Class {
	#name : 'MFReadingNames',
	#superclass : 'Object',
	#instVars : [
		'foldsCase',
		'texts',
		'wrappers',
		'words',
		'table',
		'pairs',
		'longest'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFReadingNames class >> currenciesOf: aLocale display: aSymbol foldsCase: aBoolean [
	"The codes of all currencies, and the names and symbols that the language and its parents know. English writes `$`, and people also know the `US$` of the root. The locale keeps them, because they are many."

	^ aLocale
		  at: {
				  #currencyNames.
				  (aSymbol = #narrowSymbol).
				  aBoolean }
		  ifAbsentPut: [
				  | names |
				  names := self foldsCase: aBoolean.
				  (aLocale data supplementalAt: 'currencyCodes') do: [ :code | names addText: code name: code rank: 1 ].
				  (aLocale sectionAt: 'currencies') keysAndValuesDo: [ :code :data |
						  names
							  addCurrency: code data: data display: aSymbol;
							  addCurrency: code data: data joinedWith: (self wordsBeforeCurrenciesOf: aLocale) ].
				  aLocale parentNames allButFirst do: [ :parent |
						  ((aLocale data recordNamed: parent) sectionAt: 'currencies') keysAndValuesDo: [ :code :data |
							  names addOtherTextsOf: code data: data ] ].
				  names ]
]

{ #category : 'instance creation' }
MFReadingNames class >> foldsCase: aBoolean [

	^ self new
		  foldsCase: aBoolean;
		  yourself
]

{ #category : 'instance creation' }
MFReadingNames class >> none [
	"For a number with nothing around it."

	^ self new
		  addWrapper: '{0}' name: nil rank: 1;
		  yourself
]

{ #category : 'instance creation' }
MFReadingNames class >> unitsOf: aLocale display: aWidth foldsCase: aBoolean [
	"All units with a name in the language, in each width, and the names of its parents: people write `km` in every language. The locale keeps them, because they are many."

	^ aLocale
		  at: {
				  #unitNames.
				  aWidth.
				  aBoolean }
		  ifAbsentPut: [
				  | names |
				  names := self foldsCase: aBoolean.
				  names addUnitsIn: (aLocale sectionAt: 'units') display: aWidth of: aLocale.
				  aLocale parentNames allButFirst do: [ :parent |
					  names addUnitsIn: ((aLocale data recordNamed: parent) sectionAt: 'units') display: nil of: aLocale ].
				  names ]
]

{ #category : 'private' }
MFReadingNames class >> wordsBeforeCurrenciesOf: aLocale [
	"What some languages write between a number and the name of a currency, such as the `de` of Romanian: `20 de euro`."

	| forms |
	forms := (MFNumberSymbols locale: aLocale system: nil) at: #( 'currency' 'names' ) ifAbsent: [ ^ #(  ) ].
	^ (forms values asSet collect: [ :each |
			   ((each copyReplaceAll: '{0}' with: '') copyReplaceAll: '{1}' with: '') trimBoth: [ :character |
				   character isSeparator or: [ character = Character nbsp ] ] ]) reject: [ :each | each isEmpty ]
]

{ #category : 'adding' }
MFReadingNames >> addCurrency: aCode data: aDictionary display: aSymbol [
	"A name has one meaning in the language. A symbol has the first rank when the format writes it."

	self
		textsIn: aDictionary
		do: [ :key :text | self addText: text name: aCode rank: (self rankOf: key in: aDictionary display: aSymbol) ]
]

{ #category : 'adding' }
MFReadingNames >> addCurrency: aCode data: aDictionary joinedWith: someWords [
	"The names with a word before them. A symbol has none."

	someWords do: [ :word |
			self textsIn: aDictionary do: [ :key :text |
					(#( 'symbol' 'narrow' ) includes: key) ifFalse: [
							self
								addText: (' ' join: {
											 word.
											 text })
								name: aCode
								rank: 1 ] ] ]
]

{ #category : 'adding' }
MFReadingNames >> addOtherTextsOf: aCode data: aDictionary [
	"The ones of a parent of the language."

	self textsIn: aDictionary do: [ :key :text | self addText: text name: aCode rank: 2 ]
]

{ #category : 'adding' }
MFReadingNames >> addText: aString name: aName rank: anInteger [

	| text |
	text := self fold: aString.
	text ifEmpty: [ ^ self ].
	self
		putName: aName
		rank: anInteger
		in: ((texts at: text first ifAbsentPut: [ Dictionary new ]) at: text ifAbsentPut: [ Dictionary new ])
]

{ #category : 'adding' }
MFReadingNames >> addUnit: aName forms: aDictionary rank: anInteger rules: somePluralRules [
	"The forms are by plural category. A form without a place for the number says the number itself: in Arabic the word for `two days` has no digit. When several numbers have the category, the word has several meanings."

	aDictionary keysAndValuesDo: [ :category :text |
			category = 'per' ifFalse: [
					(text includesSubstring: '{0}')
						ifTrue: [ self addWrapper: text name: aName rank: anInteger ]
						ifFalse: [
								(somePluralRules numbersIn: category) do: [ :number |
										self
											addWord: text
											value: number
											name: aName
											rank: anInteger ] ] ] ]
]

{ #category : 'adding' }
MFReadingNames >> addUnits: aDictionary rank: anInteger rules: somePluralRules [

	| pattern |
	pattern := aDictionary at: 'per' ifAbsent: [ nil ].
	aDictionary keysAndValuesDo: [ :name :forms |
			forms isDictionary ifTrue: [
					self
						addUnit: (self writtenNameFor: name)
						forms: forms
						rank: anInteger
						rules: somePluralRules.
					pairs
						addUnit: name
						forms: forms
						pattern: pattern
						rank: anInteger ] ]
]

{ #category : 'adding' }
MFReadingNames >> addUnitsIn: aSection display: aWidthOrNil of: aLocale [
	"The section has the units by width. A unit without a name in one width is written with the next wider one. The names of the given width have the first rank. Some units are the same under two names, such as `foodcalorie` and `kilocalorie`: both are read as the one that most languages have."

	| units |
	table := MFUnitTable on: aLocale data.
	units := Dictionary new.
	#( 'long' 'short' 'narrow' ) do: [ :width |
			aSection at: width ifPresent: [ :own | units addAll: own ].
			self
				addUnits: units
				rank: (width = aWidthOrNil
						 ifTrue: [ 1 ]
						 ifFalse: [ 2 ])
				rules: aLocale cardinalRules ]
]

{ #category : 'adding' }
MFReadingNames >> addWord: aString value: aNumber name: aName rank: anInteger [

	(words at: (self fold: aString) ifAbsentPut: [ OrderedCollection new ]) add: (MFNumberMeaning
			 decimal: (MFDecimal from: aNumber)
			 name: aName
			 rank: anInteger
			 place: 1)
]

{ #category : 'adding' }
MFReadingNames >> addWrapper: aString name: aNameOrNil rank: anInteger [
	"The text has {0} in the place of the number."

	| index |
	index := aString findString: '{0}'.
	self
		putName: aNameOrNil
		rank: anInteger
		in: (self ranksBetween: (self fold: (aString first: index - 1)) and: (self fold: (aString allButFirst: index + 2)) in: wrappers)
]

{ #category : 'private' }
MFReadingNames >> fold: aString [

	| text |
	text := MFFoldedText fold: aString foldsCase: foldsCase.
	longest := longest max: text size.
	^ text
]

{ #category : 'private' }
MFReadingNames >> foldEnd: aString [
	"The text after the first unit of a pair, with the space at its start: `kilometers per hour` has one there, and `km/h` has none."

	| text |
	text := (MFFoldedText from: aString foldsCase: foldsCase) characters trimRight.
	longest := longest max: text size.
	^ text
]

{ #category : 'initialization' }
MFReadingNames >> foldsCase: aBoolean [

	foldsCase := aBoolean
]

{ #category : 'initialization' }
MFReadingNames >> initialize [

	super initialize.
	foldsCase := false.
	texts := Dictionary new.
	wrappers := Dictionary new.
	words := Dictionary new.
	longest := 0.
	pairs := MFUnitPairNames of: self
]

{ #category : 'accessing' }
MFReadingNames >> longest [
	"The size of my longest text."

	^ longest
]

{ #category : 'accessing' }
MFReadingNames >> meaningsOf: aString [
	"What a word alone says."

	^ words at: aString ifAbsent: [ #(  ) ]
]

{ #category : 'accessing' }
MFReadingNames >> pairs [

	^ pairs
]

{ #category : 'private' }
MFReadingNames >> putName: aName rank: anInteger in: aDictionary [

	aDictionary at: aName put: ((aDictionary at: aName ifAbsent: [ anInteger ]) min: anInteger)
]

{ #category : 'private' }
MFReadingNames >> rankOf: aKey in: aDictionary display: aSymbol [

	aKey = 'narrow' ifTrue: [
			^ aSymbol = #narrowSymbol
				  ifTrue: [ 1 ]
				  ifFalse: [ 2 ] ].
	aKey = 'symbol' ifTrue: [
			^ (aSymbol = #narrowSymbol and: [ aDictionary includesKey: 'narrow' ])
				  ifTrue: [ 2 ]
				  ifFalse: [ 1 ] ].
	^ 1
]

{ #category : 'private' }
MFReadingNames >> ranksBetween: before and: after in: aDictionary [
	"The names of the two folded texts around a number, with their ranks."

	^ (aDictionary at: before ifAbsentPut: [ Dictionary new ]) at: after ifAbsentPut: [ Dictionary new ]
]

{ #category : 'accessing' }
MFReadingNames >> startsAt: anIndex in: aFoldedText do: aBlock [
	"Evaluate the block for each text before the number that stands there. It gets the place after this text, and a block that answers the names, with their ranks, for a text after the number."

	self
		wrappersAt: anIndex
		in: aFoldedText
		do: [ :position :afters | aBlock value: position value: [ :after | afters at: after ifAbsent: [ Dictionary new ] ] ]
]

{ #category : 'accessing' }
MFReadingNames >> textsAfterNumbers [

	^ ((wrappers values flatCollect: [ :afters | afters keys ]) , pairs textsAfterNumbers) asSet
]

{ #category : 'accessing' }
MFReadingNames >> textsAt: anIndex in: aFoldedText do: aBlock [
	"Evaluate the block with each name of a currency that stands there, and the ranks of its currencies."

	(texts at: (aFoldedText at: anIndex) ifAbsent: [ ^ self ]) keysAndValuesDo: [ :text :ranks |
		(aFoldedText has: text at: anIndex) ifTrue: [ aBlock value: text value: ranks ] ]
]

{ #category : 'private' }
MFReadingNames >> textsIn: aDictionary do: aBlock [
	"The other entries of a currency say how to write its amounts."

	aDictionary keysAndValuesDo: [ :key :text |
		(#( 'pattern' 'decimal' 'group' ) includes: key) ifFalse: [ aBlock value: key value: text ] ]
]

{ #category : 'accessing' }
MFReadingNames >> words [

	^ words
]

{ #category : 'private' }
MFReadingNames >> wrappersAt: anIndex in: aFoldedText do: aBlock [

	wrappers keysAndValuesDo: [ :before :afters |
		(aFoldedText has: before at: anIndex) ifTrue: [ aBlock value: anIndex + before size value: afters ] ]
]

{ #category : 'accessing' }
MFReadingNames >> writtenNameFor: aName [

	^ table writtenNameFor: aName
]
