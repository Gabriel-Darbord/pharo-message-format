"
I compare each catalog with the one of the source language, and find what a translator forgot or changed: see MFCatalogProblem. I need the data of the languages for their plurals.

```
| translations |
translations := MFTranslations sourceLanguage: 'en'.
translations
	language: 'en' messages: { 'hello' -> 'Hello {$name}!' } asDictionary;
	language: 'en-GB' messages: { 'hello' -> 'Hello {$nam}!' } asDictionary.
(translations check collect: [ :each | each kind ]) asArray
"">>> #(#'unknown-variable' #'missing-variable')""
```
"
Class {
	#name : 'MFCatalogCheck',
	#superclass : 'Object',
	#instVars : [
		'translations',
		'problems',
		'catalog',
		'locale',
		'sourceMessages'
	],
	#category : 'MessageFormat-Catalogs-Checking',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
MFCatalogCheck class >> on: aTranslations [

	^ self new
		  translations: aTranslations;
		  yourself
]

{ #category : 'reporting' }
MFCatalogCheck >> add: aKind at: aKey description: aString [

	problems add: (self problem: aKind at: aKey description: aString)
]

{ #category : 'checking' }
MFCatalogCheck >> checkCatalog: aCatalog [

	catalog := aCatalog.
	locale := MFLocale named: aCatalog language.
	(aCatalog keys asSet
		 addAll: sourceMessages keys;
		 yourself) sorted do: [ :key |
			(aCatalog sourceAt: key ifAbsent: [ nil ])
				ifNil: [ self checkMissing: key ]
				ifNotNil: [ :text | (self read: text at: key) ifNotNil: [ :message | self checkMessage: message at: key ] ] ]
]

{ #category : 'checking' }
MFCatalogCheck >> checkFunctionsOf: aMessage at: aKey [

	aMessage functionNames
		reject: [ :each | translations functions includes: each ]
		thenDo: [ :each | self add: #'unknown-function' at: aKey description: ('The program has no function :{1}' format: { each }) ]
]

{ #category : 'checking' }
MFCatalogCheck >> checkMessage: aMessage at: aKey [

	self
		checkFunctionsOf: aMessage at: aKey;
		checkPluralsOf: aMessage at: aKey.
	(sourceMessages includesKey: aKey) ifFalse: [
		^ self add: #'extra-message' at: aKey description: 'The source language does not have this message' ].
	(sourceMessages at: aKey) ifNotNil: [ :source |
		self
			reportUnknown: 'variable' names: (aMessage externalVariables copyWithoutAll: source externalVariables) at: aKey;
			reportMissing: 'variable' names: (source externalVariables copyWithoutAll: aMessage externalVariables) at: aKey;
			reportUnknown: 'markup' names: (aMessage markupNames copyWithoutAll: source markupNames) at: aKey;
			reportMissing: 'markup' names: (source markupNames copyWithoutAll: aMessage markupNames) at: aKey ]
]

{ #category : 'checking' }
MFCatalogCheck >> checkMissing: aKey [
	"The catalog of a region, such as `fr-CA`, may have only what it says in another way than `fr`."

	(translations catalogsOf: locale) do: [ :each | (each sourceAt: aKey ifAbsent: [ nil ]) ifNotNil: [ ^ self ] ].
	self add: #'missing-message' at: aKey description: 'The message is not translated'
]

{ #category : 'checking' }
MFCatalogCheck >> checkPluralsOf: aMessage at: aKey [
	"A message that has only numbers and `*` as keys needs no plural forms, unless the source language uses some there."

	| usesForms |
	aMessage hasSelectors ifFalse: [ ^ self ].
	usesForms := (self usesPluralForms: aMessage) or: [ self usesPluralForms: (sourceMessages at: aKey ifAbsent: [ nil ]) ].
	aMessage selectors withIndexDo: [ :selector :index |
			(MFPluralKeys function: (aMessage functionOf: selector) locale: locale) ifNotNil: [ :pluralKeys |
					| keys |
					keys := self keysOf: aMessage at: index.
					usesForms ifTrue: [ self reportMissing: (pluralKeys missingIn: keys) of: selector at: aKey ].
					self reportUnused: (pluralKeys unusedIn: keys) of: selector at: aKey ] ]
]

{ #category : 'initialization' }
MFCatalogCheck >> initialize [

	super initialize.
	problems := OrderedCollection new.
	sourceMessages := Dictionary new
]

{ #category : 'private' }
MFCatalogCheck >> keysOf: aMessage at: anIndex [
	"The keys for one selector, without `*`."

	| keys |
	keys := aMessage variants collect: [ :each | each keys at: anIndex ].
	^ (keys reject: [ :each | each isCatchall ]) collect: [ :each | each value ] as: Set
]

{ #category : 'reporting' }
MFCatalogCheck >> problem: aKind at: aKey description: aString [

	^ MFCatalogProblem new
		  setKind: aKind language: catalog language key: aKey description: aString;
		  yourself
]

{ #category : 'accessing' }
MFCatalogCheck >> problems [
	"What I find, a collection of MFCatalogProblem. The source language comes first."

	| source |
	source := translations sourceCatalog.
	self readSourceMessages: source.
	self checkCatalog: source.
	translations languages do: [ :each |
		each = source language ifFalse: [ self checkCatalog: (translations catalogAt: each ifAbsent: [ nil ]) ] ].
	^ problems
]

{ #category : 'checking' }
MFCatalogCheck >> read: aString at: aKey [
	"The message, or nil when it has an error."

	^ (MessageFormat locale: locale source: aString onError: [ :error |
		   problems add: ((self problem: #'broken-message' at: aKey description: error description)
				    setCause: error;
				    yourself) ]) message
]

{ #category : 'private' }
MFCatalogCheck >> readSourceMessages: aCatalog [
	"A broken message of the source language stays nil, and nothing can be compared with it."

	aCatalog keys do: [ :key |
			sourceMessages
				at: key
				put: (MessageFormat locale: aCatalog language source: (aCatalog sourceAt: key ifAbsent: [ '' ]) onError: [ ]) message ]
]

{ #category : 'reporting' }
MFCatalogCheck >> reportMissing: aString names: names at: aKey [
	"aString is `variable` or `markup`."

	names do: [ :each |
		self
			add: ('missing-{1}' format: { aString }) asSymbol
			at: aKey
			description: ('The source language uses the {1} {2}' format: {
						 aString.
						 each }) ]
]

{ #category : 'reporting' }
MFCatalogCheck >> reportMissing: associations of: aVariable at: aKey [

	associations do: [ :each |
			self add: #'missing-plural' at: aKey description: ('No variant has the key {1} for ${2}, which {3} needs for {4}' format: {
						 each key.
						 aVariable name.
						 catalog language.
						 each value }) ]
]

{ #category : 'reporting' }
MFCatalogCheck >> reportUnknown: aString names: names at: aKey [
	"aString is `variable` or `markup`."

	names do: [ :each |
		self
			add: ('unknown-{1}' format: { aString }) asSymbol
			at: aKey
			description: ('The source language has no {1} {2} in this message' format: {
						 aString.
						 each }) ]
]

{ #category : 'reporting' }
MFCatalogCheck >> reportUnused: keys of: aVariable at: aKey [

	keys do: [ :each |
			self add: #'unused-plural' at: aKey description: ('No number has the form {1} in {2}' format: {
						 each.
						 catalog language }) ]
]

{ #category : 'accessing' }
MFCatalogCheck >> translations: aTranslations [

	translations := aTranslations
]

{ #category : 'private' }
MFCatalogCheck >> usesPluralForms: aMessageOrNil [

	^ aMessageOrNil isNotNil and: [
			  aMessageOrNil hasSelectors and: [
					  aMessageOrNil variants anySatisfy: [ :variant |
						  variant keys anySatisfy: [ :key | key isCatchall not and: [ #( 'zero' 'one' 'two' 'few' 'many' ) includes: key value ] ] ] ] ]
]
