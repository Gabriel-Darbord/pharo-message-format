"
I know the tree of the locales of CLDR: which names exist, which locale is the parent of another, and which one serves best for a name that a program asks for.

Cutting the name is not enough. The parent of `es-MX` is `es-419`, the parent of `zh-Hant` is `root` and not `zh`, and `zh-TW` means `zh-Hant`.
"
Class {
	#name : 'MFLocaleTree',
	#superclass : 'Object',
	#instVars : [
		'parents',
		'likely',
		'names',
		'aliases'
	],
	#category : 'MessageFormat-Locales-Locales',
	#package : 'MessageFormat-Locales',
	#tag : 'Locales'
}

{ #category : 'private' }
MFLocaleTree >> alias: aString in: aKind [
	"A country that became several has all their names, the most likely first."

	^ (aliases at: aKind ifAbsent: [ ^ aString ]) at: aString ifPresent: [ :new | (new substrings: ' ') first ] ifAbsent: [ aString ]
]

{ #category : 'accessing' }
MFLocaleTree >> aliases: aDictionary [
	"New names for old ones, in three dictionaries: `language`, `script` and `territory`."

	aliases := aDictionary
]

{ #category : 'matching' }
MFLocaleTree >> bestNameFor: aLocaleId [
	"The name of the locale of the data that serves best. It is `root` when CLDR does not know the language in this script."

	| id full short |
	id := self canonicalize: aLocaleId.
	(names includes: id name) ifTrue: [ ^ id name ].
	full := self maximize: id.
	(names includes: full name) ifTrue: [ ^ full name ].
	short := MFLocaleId language: id language script: nil region: full region.
	(self maximize: short) script = full script ifTrue: [
			(names includes: short name) ifTrue: [ ^ short name ].
			parents at: short name ifPresent: [ :parent | ^ parent ] ].
	short := MFLocaleId language: id language script: full script region: nil.
	(names includes: short name) ifTrue: [ ^ short name ].
	^ ((names includes: id language) and: [ full script isNil or: [ full script = (self likelyScriptOf: id language) ] ])
		  ifTrue: [ id language ]
		  ifFalse: [ 'root' ]
]

{ #category : 'matching' }
MFLocaleTree >> canonicalize: aLocaleId [
	"The same locale with the names that are in use now: `iw` is `he`, `sh` is `sr-Latn`."

	| replacement |
	replacement := MFLocaleId from: (self alias: aLocaleId language in: 'language').
	^ MFLocaleId
		  language: replacement language
		  script: (aLocaleId script ifNil: [ replacement script ] ifNotNil: [ :script | self alias: script in: 'script' ])
		  region: (aLocaleId region ifNil: [ replacement region ] ifNotNil: [ :region | self alias: region in: 'territory' ])
]

{ #category : 'parents' }
MFLocaleTree >> chainOf: aName [
	"aName, its parent, and so on up to the root."

	^ Array streamContents: [ :stream |
			  | name |
			  name := aName.
			  [ name isNotNil ] whileTrue: [
					  stream nextPut: name.
					  name := self parentOf: name ] ]
]

{ #category : 'initialization' }
MFLocaleTree >> initialize [

	super initialize.
	parents := Dictionary new.
	likely := Dictionary new.
	names := Set new.
	aliases := Dictionary new
]

{ #category : 'private' }
MFLocaleTree >> join: aString with: anotherOrNil [

	^ anotherOrNil ifNil: [ aString ] ifNotNil: [
			  '-' join: {
					  aString.
					  anotherOrNil } ]
]

{ #category : 'accessing' }
MFLocaleTree >> likely: aDictionary [
	"Full names for short ones, such as `zh-Hant-TW` for `zh-TW`."

	likely := aDictionary
]

{ #category : 'likely subtags' }
MFLocaleTree >> likelyNameOf: aLocaleId [

	^ {
		  aLocaleId name.
		  (self join: aLocaleId language with: aLocaleId region).
		  (self join: aLocaleId language with: aLocaleId script).
		  aLocaleId language }
		  detect: [ :each | likely includesKey: each ]
		  ifFound: [ :each | likely at: each ]
		  ifNone: [ aLocaleId name ]
]

{ #category : 'likely subtags' }
MFLocaleTree >> likelyScriptOf: aLanguage [

	^ likely at: aLanguage ifPresent: [ :full | (MFLocaleId from: full) script ] ifAbsent: [ nil ]
]

{ #category : 'likely subtags' }
MFLocaleTree >> maximize: aLocaleId [
	"The same locale with its script and region: `zh-TW` is `zh-Hant-TW`. What cannot be known stays nil."

	| full |
	full := MFLocaleId from: (self likelyNameOf: aLocaleId).
	^ MFLocaleId
		  language: aLocaleId language
		  script: (aLocaleId script ifNil: [ full script ])
		  region: (aLocaleId region ifNil: [ full region ])
]

{ #category : 'accessing' }
MFLocaleTree >> names [
	"The names of all locales of the data."

	^ names
]

{ #category : 'accessing' }
MFLocaleTree >> names: aSet [

	names := aSet
]

{ #category : 'parents' }
MFLocaleTree >> parentOf: aName [
	"The name of the locale that has the values that aName lacks, or nil for the root."

	| id parent |
	aName = 'root' ifTrue: [ ^ nil ].
	parents at: aName ifPresent: [ :explicit | ^ explicit ].
	id := MFLocaleId from: aName.
	(id region isNil and: [ id script isNotNil and: [ id script ~= (self likelyScriptOf: id language) ] ]) ifTrue: [ ^ 'root' ].
	parent := aName copyUpToLast: $-.
	parent = aName ifTrue: [ ^ 'root' ].
	^ (names includes: parent)
		  ifTrue: [ parent ]
		  ifFalse: [ self parentOf: parent ]
]

{ #category : 'accessing' }
MFLocaleTree >> parents: aDictionary [

	parents := aDictionary
]
