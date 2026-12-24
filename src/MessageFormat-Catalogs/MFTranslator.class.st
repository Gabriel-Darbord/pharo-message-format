"
I give a program its texts in one language. MFTranslations makes me: see there.

I look for a message in the language that the program asks for, then in its parents as CLDR says, `es-419` for `es-MX`, and last in the source language. A message of the source language is written wholly as this language does, numbers included.

A message with a wrong source counts as not translated. The block of `onError:` is given its error, and all errors that happen when a message is formatted.

```
| translations |
translations := MFTranslations sourceLanguage: 'en'.
translations language: 'en' messages: { 'files' -> '{$n :integer} files' } asDictionary.
(translations language: 'en') format: 'files' with: { 'n' -> 1200 }
"">>> '1,200 files'""
```
"
Class {
	#name : 'MFTranslator',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'catalogs',
		'translations',
		'timeZone',
		'messages',
		'errorBlock'
	],
	#category : 'MessageFormat-Catalogs-Catalogs',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Catalogs'
}

{ #category : 'formatting' }
MFTranslator >> format: aKey [
	"The text of a message without values."

	^ self format: aKey with: Dictionary new
]

{ #category : 'formatting' }
MFTranslator >> format: aKey with: values [
	"The text. The values are a dictionary, or associations in an array. Signal MFMissingMessage when no language has the key."

	^ (self messageAt: aKey) format: values onError: [ :error | self handle: error ]
]

{ #category : 'formatting' }
MFTranslator >> format: aKey with: anObject reading: aCollection [
	"The text with values of an object. The collection lists what the message can read: see MFObjectInput."

	^ self format: aKey with: (MFObjectInput on: anObject reading: aCollection)
]

{ #category : 'private' }
MFTranslator >> handle: anError [

	errorBlock cull: anError
]

{ #category : 'testing' }
MFTranslator >> includesKey: aKey [
	"Whether my language, one of its parents or the source language has the message."

	^ catalogs anySatisfy: [ :each | (each sourceAt: aKey ifAbsent: [ nil ]) isNotNil ]
]

{ #category : 'initialization' }
MFTranslator >> initialize [

	super initialize.
	messages := Dictionary new.
	errorBlock := [ ]
]

{ #category : 'accessing' }
MFTranslator >> locale [

	^ locale
]

{ #category : 'private' }
MFTranslator >> localeOf: aCatalog [
	"My own language for its messages and the ones of its parents, so that a French message has the numbers of Canada for `fr-CA`. A text that only the source language has is written as this language does."

	^ ((translations catalogsOf: locale) includes: aCatalog)
		  ifTrue: [ locale ]
		  ifFalse: [ locale data localeNamed: aCatalog language ]
]

{ #category : 'accessing' }
MFTranslator >> messageAt: aKey [
	"The MessageFormat of a key. I read a message the first time it is asked for, and keep it."

	^ messages at: aKey ifAbsentPut: [ self readMessageAt: aKey ]
]

{ #category : 'private' }
MFTranslator >> messageFrom: aString in: aCatalog [

	| message |
	message := MessageFormat locale: (self localeOf: aCatalog) source: aString onError: [ :error | self handle: error ].
	message
		functions: translations functions;
		isolatesDirections: translations isolatesDirections.
	timeZone ifNotNil: [ message timeZone: timeZone ].
	^ message
]

{ #category : 'accessing' }
MFTranslator >> onError: aBlock [
	"The block is given each MFMessageError, of a message that cannot be read or of a value that does not fit. At first nothing happens: the text shows the fallback."

	errorBlock := aBlock
]

{ #category : 'printing' }
MFTranslator >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: locale name;
		nextPut: $)
]

{ #category : 'private' }
MFTranslator >> readMessageAt: aKey [
	"The first message that can be read. When all have a mistake, the last one writes its fallback."

	| message |
	catalogs do: [ :each |
			(each sourceAt: aKey ifAbsent: [ nil ]) ifNotNil: [ :source |
					message := self messageFrom: source in: each.
					message isValid ifTrue: [ ^ message ] ] ].
	^ message ifNil: [ MFMissingMessage signal: ('No language has the message {1}' format: { aKey }) ]
]

{ #category : 'initialization' }
MFTranslator >> setTranslations: aTranslations locale: aLocale [

	translations := aTranslations.
	locale := aLocale.
	timeZone := aTranslations timeZone.
	catalogs := aTranslations catalogsFor: aLocale
]

{ #category : 'accessing' }
MFTranslator >> timeZone: aNameOrTimeZone [
	"The time zone of the user, instead of the one of all translations."

	timeZone := aNameOrTimeZone asMessageTimeZone.
	messages := Dictionary new
]
