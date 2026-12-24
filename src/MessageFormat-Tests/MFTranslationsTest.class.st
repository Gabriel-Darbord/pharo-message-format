"
I check where a program gets a text from when it has the messages of several languages.
"
Class {
	#name : 'MFTranslationsTest',
	#superclass : 'MFTestCase',
	#instVars : [
		'translations'
	],
	#category : 'MessageFormat-Tests-Catalogs',
	#package : 'MessageFormat-Tests',
	#tag : 'Catalogs'
}

{ #category : 'running' }
MFTranslationsTest >> setUp [

	super setUp.
	translations := MFTranslations sourceLanguage: 'en'.
	translations
		isolatesDirections: false;
		language: 'en' messages: {
				('size' -> 'Size: {$n :number}').
				('late' -> 'At {$t :time precision=minute}').
				('hello' -> 'Hello {$name}!') } asDictionary;
		language: 'fr' messages: { ('size' -> 'Taille : {$n :number}') } asDictionary;
		language: 'de' messages: { ('hello' -> 'Hallo {$name') } asDictionary
]

{ #category : 'tests' }
MFTranslationsTest >> testBrokenTranslation [
	"The source language takes its place, and the program can learn why."

	| errors german |
	errors := OrderedCollection new.
	german := translations language: 'de'.
	german onError: [ :error | errors add: error type ].
	self assert: (german format: 'hello' with: { ('name' -> 'Ada') }) equals: 'Hello Ada!'.
	self assert: errors asArray equals: #( #'syntax-error' ).
	self assert: (german format: 'hello') equals: 'Hello {$name}!'.
	self assert: errors asArray equals: #( #'syntax-error' #'unresolved-variable' )
]

{ #category : 'tests' }
MFTranslationsTest >> testDirectory [

	| directory |
	directory := FileSystem memory root / 'messages'.
	directory ensureCreateDirectory.
	self should: [ MFTranslations on: directory sourceLanguage: 'en' ] raise: MFCatalogError.
	{
		('en.json' -> '{"a": "yes"}').
		('fr.json' -> '{"a": "oui"}').
		('notes.txt' -> 'No messages') } do: [ :each | directory / each key writeStreamDo: [ :stream | stream nextPutAll: each value ] ].
	translations := MFTranslations on: directory sourceLanguage: 'en'.
	self assert: translations languages equals: #( 'en' 'fr' ).
	self assert: ((translations language: 'fr') format: 'a') equals: 'oui'
]

{ #category : 'tests' }
MFTranslationsTest >> testFunctions [

	translations functions: (MFFunctionRegistry standard copy
			 at: 'my:shout' put: [ :value | value asUppercase ];
			 yourself).
	translations language: 'fr' messages: { ('hello' -> 'Salut {$name :my:shout} !') } asDictionary.
	self assert: ((translations language: 'fr') format: 'hello' with: { ('name' -> 'Ada') }) equals: 'Salut ADA !'
]

{ #category : 'tests' }
MFTranslationsTest >> testIncludesKey [

	self assert: ((translations language: 'fr') includesKey: 'hello').
	self deny: ((translations language: 'fr') includesKey: 'bye')
]

{ #category : 'tests' }
MFTranslationsTest >> testKeepsMessages [

	| french |
	french := translations language: 'fr'.
	self assert: (french messageAt: 'size') identicalTo: (french messageAt: 'size')
]

{ #category : 'tests' }
MFTranslationsTest >> testMissingKey [

	self
		should: [ (translations language: 'fr') format: 'bye' ]
		raise: MFMissingMessage
		whoseDescriptionIncludes: 'bye'
		description: 'No language has the key'
]

{ #category : 'tests' }
MFTranslationsTest >> testObject [

	self assert: ((translations language: 'en') format: 'size' with: 1 / 4 reading: { ('n' -> #denominator) }) equals: 'Size: 4'
]

{ #category : 'tests' }
MFTranslationsTest >> testParents [
	"A French text for Switzerland has the numbers of Switzerland. An English one keeps English numbers."

	| swiss |
	translations language: 'de' messages: { ('size' -> 'Größe: {$n :number}') } asDictionary.
	swiss := translations language: 'de-CH'.
	self assert: (swiss format: 'size' with: { ('n' -> 1234567) }) equals: 'Größe: 1''234''567'.
	translations language: 'en' messages: { ('other' -> 'Size: {$n :number}') } asDictionary.
	self assert: ((translations language: 'de-CH') format: 'other' with: { ('n' -> 1234567) }) equals: 'Size: 1,234,567'
]

{ #category : 'tests' }
MFTranslationsTest >> testSameDataAsOtherName [
	"CLDR has one locale for Chinese in Taiwan and Chinese in traditional writing."

	translations language: 'zh-TW' messages: { ('hello' -> '你好') } asDictionary.
	self assert: ((translations language: 'zh-Hant') format: 'hello') equals: '你好'.
	self assert: ((translations language: 'zh-HK') format: 'hello') equals: '你好'.
	self assert: ((translations language: 'zh') format: 'hello' with: { ('name' -> 'Ada') }) equals: 'Hello Ada!'
]

{ #category : 'tests' }
MFTranslationsTest >> testTimeZone [

	| values |
	values := { ('t' -> (DateAndTime
		            year: 2026
		            month: 7
		            day: 1
		            hour: 12
		            minute: 0
		            second: 0
		            offset: 0 hours)) }.
	translations timeZone: 2 hours.
	self assert: ((translations language: 'en') format: 'late' with: values) equals: ('At 2:00{1}PM' format: { (Character codePoint: 16r202F) }).
	self
		assert: ((translations language: 'en')
				 timeZone: 3 hours;
				 format: 'late' with: values)
		equals: ('At 3:00{1}PM' format: { (Character codePoint: 16r202F) })
]
