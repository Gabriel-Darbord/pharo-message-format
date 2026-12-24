"
I am all the messages of a program: a catalog for each language, and the source language, which the messages are written in first.

A directory has one file for each language, `en.json`, `fr.json`, `pt-BR.json`:

```smalltalk
translations := MFTranslations on: 'messages' asFileReference sourceLanguage: 'en'.
translations loadLanguages.
translations check do: [ :problem | Transcript show: problem; cr ].
(translations language: 'fr') format: 'mail.new' with: { 'count' -> 3 }
```

`language:` answers a MFTranslator, which the program asks for its texts. `loadLanguages` loads the data of CLDR for all my languages. `check` finds what is wrong or missing in a translation.

```
| translations |
translations := MFTranslations sourceLanguage: 'en'.
translations language: 'en' messages: { 'files' -> '{$n :integer} files' } asDictionary.
(translations language: 'en') format: 'files' with: { 'n' -> 1200 }
"">>> '1,200 files'""
```
"
Class {
	#name : 'MFTranslations',
	#superclass : 'Object',
	#instVars : [
		'sourceLanguage',
		'catalogs',
		'functions',
		'timeZone',
		'isolatesDirections'
	],
	#category : 'MessageFormat-Catalogs-Catalogs',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Catalogs'
}

{ #category : 'instance creation' }
MFTranslations class >> on: aDirectory sourceLanguage: aName [
	"Read all files `*.json` of the directory. Signal MFCatalogError for one that cannot be read."

	| instance |
	instance := self sourceLanguage: aName.
	(aDirectory asFileReference filesMatching: '*.json') do: [ :each | instance addCatalog: (MFCatalog readFrom: each) ].
	instance sourceCatalog.
	^ instance
]

{ #category : 'instance creation' }
MFTranslations class >> sourceLanguage: aName [
	"No messages yet. Give them with `language:messages:`."

	^ self new
		  setSourceLanguage: aName;
		  yourself
]

{ #category : 'adding' }
MFTranslations >> addCatalog: aCatalog [

	catalogs at: aCatalog language put: aCatalog
]

{ #category : 'accessing' }
MFTranslations >> catalogAt: aLanguage ifAbsent: aBlock [

	^ catalogs at: aLanguage ifAbsent: aBlock
]

{ #category : 'private' }
MFTranslations >> catalogWithDataOf: aName [

	| tree |
	aName = 'root' ifTrue: [ ^ nil ].
	tree := MFLocaleData current tree.
	^ self languages
		  detect: [ :each | (tree bestNameFor: (MFLocaleId from: each)) = aName ]
		  ifFound: [ :each | catalogs at: each ]
		  ifNone: [ nil ]
]

{ #category : 'private' }
MFTranslations >> catalogsFor: aLocale [
	"Where to look for a message, from the best to the last one, which is the source language."

	^ (self catalogsOf: aLocale)
		  addIfNotPresent: self sourceCatalog;
		  yourself
]

{ #category : 'private' }
MFTranslations >> catalogsOf: aLocale [
	"The catalogs of the language itself and of its parents, the nearest first. The file `zh-TW` serves `zh-Hant` too, because CLDR has one locale for both."

	| found |
	found := OrderedCollection new.
	{ aLocale name } , aLocale parentNames do: [ :name |
		(catalogs at: name ifAbsent: [ self catalogWithDataOf: name ]) ifNotNil: [ :catalog | found addIfNotPresent: catalog ] ].
	^ found
]

{ #category : 'checking' }
MFTranslations >> check [
	"What is wrong or missing in my catalogs: a collection of MFCatalogProblem, by language and key."

	^ (MFCatalogCheck on: self) problems
]

{ #category : 'accessing' }
MFTranslations >> functions [

	^ functions
]

{ #category : 'accessing' }
MFTranslations >> functions: aFunctionRegistry [
	"The functions that all messages can use."

	functions := aFunctionRegistry
]

{ #category : 'initialization' }
MFTranslations >> initialize [

	super initialize.
	catalogs := Dictionary new.
	functions := MFFunctionRegistry standard.
	isolatesDirections := true
]

{ #category : 'accessing' }
MFTranslations >> isolatesDirections [

	^ isolatesDirections
]

{ #category : 'accessing' }
MFTranslations >> isolatesDirections: aBoolean [
	"Whether marks of the writing direction stand around values. See the method of the same name in MessageFormat."

	isolatesDirections := aBoolean
]

{ #category : 'accessing' }
MFTranslations >> language: aNameOrLocale [
	"What writes the messages in one language. A language without a catalog is written in the source language."

	^ MFTranslator new
		  setTranslations: self locale: (aNameOrLocale isString
				   ifTrue: [ MFLocale named: aNameOrLocale ]
				   ifFalse: [ aNameOrLocale ]);
		  yourself
]

{ #category : 'adding' }
MFTranslations >> language: aName messages: aDictionary [
	"Give the messages of a language without a file."

	self addCatalog: (MFCatalog language: aName messages: aDictionary)
]

{ #category : 'accessing' }
MFTranslations >> languages [
	"The names of the languages that have a catalog, sorted."

	^ catalogs keys sorted
]

{ #category : 'loading' }
MFTranslations >> loadLanguages [
	"Load the data of CLDR for each of my languages."

	MFLocaleData current load: self languages
]

{ #category : 'initialization' }
MFTranslations >> setSourceLanguage: aName [

	sourceLanguage := (MFLocaleId from: aName) name
]

{ #category : 'accessing' }
MFTranslations >> sourceCatalog [

	^ catalogs
		  at: sourceLanguage
		  ifAbsent: [ MFCatalogError signal: ('There are no messages in the source language, {1}' format: { sourceLanguage }) ]
]

{ #category : 'accessing' }
MFTranslations >> sourceLanguage [

	^ sourceLanguage
]

{ #category : 'accessing' }
MFTranslations >> timeZone [

	^ timeZone
]

{ #category : 'accessing' }
MFTranslations >> timeZone: aNameOrTimeZone [
	"The time zone of the dates in all messages. A MFTranslator can have another one, for a user who is somewhere else."

	timeZone := aNameOrTimeZone asMessageTimeZone
]
