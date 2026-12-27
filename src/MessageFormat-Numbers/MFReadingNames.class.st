"
I find the currencies or the units that a text can stand for. One text can have several, such as `kr` for the crowns of four countries, and each has a rank: 1 when the format writes the text itself, 2 when the language knows it as another form.

- `texts` are names that stand before or after a number, by their first character.
- `wrappers` are names around a number: the text before it, then the text after it.
- `words` are names that say the number too, such as the Arabic word for two days.
"
Class {
	#name : 'MFReadingNames',
	#superclass : 'Object',
	#instVars : [
		'foldsCase',
		'texts',
		'wrappers',
		'words'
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
	"The forms are by plural category. A form without a place for the number says the number itself, when only one has this category: in Arabic the word for `two days` has no digit."

	aDictionary keysAndValuesDo: [ :category :text |
			(text includesSubstring: '{0}')
				ifTrue: [ category = 'per' ifFalse: [ self addWrapper: text name: aName rank: anInteger ] ]
				ifFalse: [
						(somePluralRules onlyIntegerIn: category) ifNotNil: [ :number |
								self
									addWord: text
									value: number
									name: aName
									rank: anInteger ] ] ]
]

{ #category : 'adding' }
MFReadingNames >> addUnitsIn: aSection display: aWidthOrNil of: aLocale [
	"The section has the units by width. The names of the given width have the first rank. Some units are the same under two names, such as `foodcalorie` and `kilocalorie`: both are read as the one that most languages have."

	| table |
	table := MFUnitTable on: aLocale data.
	aSection keysAndValuesDo: [ :width :units |
			units keysAndValuesDo: [ :name :forms |
					forms isDictionary ifTrue: [
							self
								addUnit: (table writtenNameFor: name)
								forms: forms
								rank: (width = aWidthOrNil
										 ifTrue: [ 1 ]
										 ifFalse: [ 2 ])
								rules: aLocale cardinalRules ] ] ]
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

	| index afters |
	index := aString findString: '{0}'.
	afters := wrappers at: (self fold: (aString first: index - 1)) ifAbsentPut: [ Dictionary new ].
	self
		putName: aNameOrNil
		rank: anInteger
		in: (afters at: (self fold: (aString allButFirst: index + 2)) ifAbsentPut: [ Dictionary new ])
]

{ #category : 'private' }
MFReadingNames >> fold: aString [

	^ MFFoldedText fold: aString foldsCase: foldsCase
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
	words := Dictionary new
]

{ #category : 'accessing' }
MFReadingNames >> meaningsOf: aString [
	"What a word alone says."

	^ words at: aString ifAbsent: [ #(  ) ]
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
MFReadingNames >> wrappers [

	^ wrappers
]
