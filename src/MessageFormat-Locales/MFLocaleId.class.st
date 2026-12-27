"
I am the name of a locale in its parts: a language, and maybe a script, a region, variants and the keywords of the extension `u`. I accept `fr-CA`, `fr_CA` and `FR-ca`, and I print the first form.

```
(MFLocaleId from: 'zh_hant_tw-u-nu-hanidec') script.
"">>> 'Hant'""

((MFLocaleId from: 'zh-Hant-TW-u-nu-hanidec') keywordAt: 'nu').
"">>> 'hanidec'""
```
"
Class {
	#name : 'MFLocaleId',
	#superclass : 'Object',
	#instVars : [
		'language',
		'script',
		'region',
		'variants',
		'keywords'
	],
	#category : 'MessageFormat-Locales-Locales',
	#package : 'MessageFormat-Locales',
	#tag : 'Locales'
}

{ #category : 'instance creation' }
MFLocaleId class >> from: aString [

	^ self new
		  readFrom: aString;
		  yourself
]

{ #category : 'instance creation' }
MFLocaleId class >> language: aLanguage script: aScript region: aRegion [

	^ self new
		  language: aLanguage;
		  script: aScript;
		  region: aRegion;
		  yourself
]

{ #category : 'initialization' }
MFLocaleId >> initialize [

	super initialize.
	language := 'und'.
	variants := #(  ).
	keywords := Dictionary new
]

{ #category : 'private' }
MFLocaleId >> is: aString lettersOfSize: aSize [

	^ aString size = aSize and: [ aString allSatisfy: [ :each | each isLetter ] ]
]

{ #category : 'private' }
MFLocaleId >> isRegion: aString [

	^ (self is: aString lettersOfSize: 2) or: [ aString size = 3 and: [ aString isAllDigits ] ]
]

{ #category : 'accessing' }
MFLocaleId >> keywordAt: aString [
	"The value of a keyword of the extension `u`, such as `latn` for `nu`, or nil."

	^ keywords at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MFLocaleId >> language [

	^ language
]

{ #category : 'accessing' }
MFLocaleId >> language: aString [

	language := aString
]

{ #category : 'accessing' }
MFLocaleId >> name [
	"My language, script and region, as CLDR writes them."

	^ '-' join: ({
			   language.
			   script.
			   region } copyWithout: nil)
]

{ #category : 'printing' }
MFLocaleId >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self name;
		nextPut: $)
]

{ #category : 'reading' }
MFLocaleId >> readExtensions: aCollection [
	"Read the keywords after `u`. A value can have several parts: `islamic-umalqura`. The first of two equal keywords counts. Other extensions say nothing that a message needs, and what follows `x` belongs to a program: it ends the name."

	| isUnicode key |
	isUnicode := false.
	aCollection do: [ :each |
			| part |
			part := each asLowercase.
			part = 'x' ifTrue: [ ^ self ].
			part size = 1 ifTrue: [
					isUnicode := part = 'u'.
					key := nil ].
			(isUnicode and: [ part size = 2 ]) ifTrue: [ key := (keywords includesKey: part) ifFalse: [ part ] ].
			(key isNotNil and: [ part size > 2 ]) ifTrue: [
				keywords at: key put: (keywords at: key ifPresent: [ :value | value , '-' , part ] ifAbsent: [ part ]) ] ]
]

{ #category : 'reading' }
MFLocaleId >> readFrom: aString [
	"The parts have fixed forms: 4 letters are a script, 2 letters or 3 digits a region."

	| parts index |
	parts := (aString copyReplaceAll: '_' with: '-') substrings: '-'.
	parts ifEmpty: [ ^ self ].
	(#( 'root' 'und' ) includes: parts first asLowercase) ifFalse: [ language := parts first asLowercase ].
	index := 2.
	(self is: (parts at: index ifAbsent: [ '' ]) lettersOfSize: 4) ifTrue: [
			script := (parts at: index) asLowercase capitalized.
			index := index + 1 ].
	(self isRegion: (parts at: index ifAbsent: [ '' ])) ifTrue: [
			region := (parts at: index) asUppercase.
			index := index + 1 ].
	[ index <= parts size and: [ (parts at: index) size > 1 ] ] whileTrue: [
			variants := variants copyWith: (parts at: index) asLowercase.
			index := index + 1 ].
	self readExtensions: (parts allButFirst: index - 1)
]

{ #category : 'accessing' }
MFLocaleId >> region [

	^ region
]

{ #category : 'accessing' }
MFLocaleId >> region: aString [

	region := aString
]

{ #category : 'accessing' }
MFLocaleId >> script [

	^ script
]

{ #category : 'accessing' }
MFLocaleId >> script: aString [

	script := aString
]

{ #category : 'accessing' }
MFLocaleId >> variants [

	^ variants
]
