"
I am the data of one release of CLDR with some entries of another one. MFReleaseComparison writes a text with me to find which entries changed it.

An entry is a path: the name of a section, and then the keys in it. An entry that the newer release does not have is missing in me too. The entries count in all locales, because a pattern can come from a parent.

```smalltalk
data := MFMixedLocaleData older: MFLocaleData current newer: MFLocaleData current entries: #( #( 'lists' 'and' 'long' 'end' ) ).
(MFListFormat locale: (data localeNamed: 'en')) format: #( 'a' 'b' )
"">>> 'a and b'""
```
"
Class {
	#name : 'MFMixedLocaleData',
	#superclass : 'MFLocaleData',
	#instVars : [
		'older',
		'newer',
		'entries',
		'usedSections'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'instance creation' }
MFMixedLocaleData class >> older: aLocaleData newer: anotherLocaleData entries: paths [

	^ self new
		  setOlder: aLocaleData newer: anotherLocaleData entries: paths;
		  yourself
]

{ #category : 'initialization' }
MFMixedLocaleData >> addPath: aPath [
	"A longer path below the end of another one adds nothing."

	| node |
	node := entries.
	aPath allButLast do: [ :key |
		node := node at: key ifPresent: [ :next | next ifEmpty: [ ^ self ] ] ifAbsentPut: [ Dictionary new ] ].
	node at: aPath last put: Dictionary new
]

{ #category : 'calendars' }
MFMixedLocaleData >> checkCalendar: aString [

	older checkCalendar: aString.
	newer checkCalendar: aString
]

{ #category : 'accessing' }
MFMixedLocaleData >> localeNamed: aString [

	^ locales at: aString ifAbsentPut: [
			  | id |
			  id := MFLocaleId from: aString.
			  MFLocale new
				  setId: id record: (MFMixedLocaleRecord named: (self tree bestNameFor: id) in: self) data: self;
				  yourself ]
]

{ #category : 'private' }
MFMixedLocaleData >> mix: anObject with: another at: aNode [
	"The values of another at the paths below aNode, and the ones of anObject everywhere else."

	| result |
	aNode ifEmpty: [ ^ another ].
	(anObject isDictionary and: [ another isDictionary ]) ifFalse: [ ^ another ].
	result := anObject copy.
	aNode keysAndValuesDo: [ :key :node |
			(another includesKey: key) | node isNotEmpty
				ifTrue: [
						self
							mix: result
							with: another
							at: node
							key: key ]
				ifFalse: [ result removeKey: key ifAbsent: [ nil ] ] ].
	^ result
]

{ #category : 'private' }
MFMixedLocaleData >> mix: aDictionary with: another at: aNode key: aKey [

	| none |
	none := Dictionary new.
	(aDictionary includesKey: aKey) | (another includesKey: aKey) ifFalse: [ ^ self ].
	aDictionary
		at: aKey
		put: (self mix: (aDictionary at: aKey ifAbsent: [ none ]) with: (another at: aKey ifAbsent: [ none ]) at: aNode)
]

{ #category : 'private' }
MFMixedLocaleData >> mix: aSection with: another for: aName [

	^ entries at: aName ifPresent: [ :node | self mix: aSection with: another at: node ] ifAbsent: [ aSection ]
]

{ #category : 'accessing' }
MFMixedLocaleData >> section: aName of: aLocaleName [

	usedSections add: aLocaleName -> aName.
	^ self
		  mix: ((older localeNamed: aLocaleName) sectionAt: aName)
		  with: ((newer localeNamed: aLocaleName) sectionAt: aName)
		  for: aName
]

{ #category : 'initialization' }
MFMixedLocaleData >> setOlder: aLocaleData newer: anotherLocaleData entries: paths [
	"The paths become a tree of dictionaries. An empty one stands for the end of a path, with all that is below."

	older := aLocaleData.
	newer := anotherLocaleData.
	usedSections := Set new.
	entries := Dictionary new.
	paths do: [ :path | self addPath: path ]
]

{ #category : 'accessing' }
MFMixedLocaleData >> supplementalAt: aName [

	^ values at: aName ifAbsentPut: [
			  usedSections add: nil -> aName.
			  self mix: (older supplementalAt: aName) with: (newer supplementalAt: aName) for: aName ]
]

{ #category : 'accessing' }
MFMixedLocaleData >> usedSections [
	"The sections that were read, each with the name of its locale, or with nil when it belongs to all."

	^ usedSections
]
