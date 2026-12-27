"
I find the entries of CLDR behind each text that is not the same with the data of two releases. `docs/conformance.md` says how to run me.

MFIntlComparison compares `Intl` with the data of the release that Node has, and the library ships a newer one. For each case I write the text with both. When they differ, I take the changed entries of the newer release into the older one, one group after the other, see MFMixedLocaleData, until I know a few that change the old text into the new one by themselves, sign by sign. These entries are the reason, for example `#( 'lists' 'and' 'long' 'end' )` for a comma that went away. A text for which there are none is in `differences`.

Here both releases are the same, so nothing needs an entry:

```smalltalk
comparison := MFReleaseComparison older: MFLocaleData current newer: MFLocaleData current.
comparison compare: (STONJSON fromString: '{""kind"":""list"",""locale"":""en"",""value"":[""a"",""b""],""options"":{""type"":""and"",""style"":""long""},""text"":""a and b""}').
comparison explained isEmpty
"">>> true""
```
"
Class {
	#name : 'MFReleaseComparison',
	#superclass : 'Object',
	#instVars : [
		'older',
		'newer',
		'writer',
		'changes',
		'explained',
		'differences',
		'intl',
		'known'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'instance creation' }
MFReleaseComparison class >> older: aLocaleData newer: anotherLocaleData [

	^ self new
		  setOlder: aLocaleData newer: anotherLocaleData;
		  yourself
]

{ #category : 'private' }
MFReleaseComparison >> changesFor: aCase [
	"All changes in the sections that are read to write the case. A change can make it read other sections."

	| used all data |
	used := Set new.
	all := #(  ).
	[
		data := self dataWith: all.
		self textFor: aCase by: (self writerWith: data).
		used includesAll: data usedSections ] whileFalse: [
			used addAll: data usedSections.
			all := (used flatCollect: [ :each | self changesIn: each ] as: Set) asArray ].
	^ all
]

{ #category : 'private' }
MFReleaseComparison >> changesFrom: anObject to: another at: aPath do: aBlock [

	anObject = another ifTrue: [ ^ self ].
	(anObject isDictionary and: [ another isDictionary ]) ifFalse: [ ^ aBlock value: aPath ].
	(anObject keys asSet
		 addAll: another keys;
		 yourself) asArray sort do: [ :key |
			| path |
			path := aPath copyWith: key.
			(anObject includesKey: key) & (another includesKey: key)
				ifTrue: [
						self
							changesFrom: (anObject at: key)
							to: (another at: key)
							at: path
							do: aBlock ]
				ifFalse: [ aBlock value: path ] ]
]

{ #category : 'private' }
MFReleaseComparison >> changesIn: aSection [
	"The paths of the entries in which both releases differ. aSection has the name of a locale, or nil, and the one of the section."

	^ changes at: aSection ifAbsentPut: [
			  | sections |
			  sections := {
				              older.
				              newer } collect: [ :data |
					              aSection key
						              ifNil: [ data supplementalAt: aSection value ]
						              ifNotNil: [ :name | (data localeNamed: name) sectionAt: aSection value ] ].
			  Array streamContents: [ :stream |
					  self
						  changesFrom: sections first
						  to: sections last
						  at: { aSection value }
						  do: [ :path | stream nextPut: path ] ] ]
]

{ #category : 'comparing' }
MFReleaseComparison >> compare: aCase [

	| text |
	intl compare: aCase.
	intl counts size \\ 1000 = 0 ifTrue: [ self forgetLocales ].
	text := self textFor: aCase by: writer.
	text = (aCase at: 'ours' ifAbsent: [ aCase at: 'text' ]) ifTrue: [ ^ self ].
	aCase at: 'newer' put: text.
	(self entriesOf: aCase)
		ifNil: [ differences add: aCase ]
		ifNotNil: [ :entries | entries do: [ :each | (explained at: each ifAbsentPut: [ OrderedCollection new ]) add: aCase ] ]
]

{ #category : 'comparing' }
MFReleaseComparison >> compareFile: aFileReference [

	aFileReference readStreamDo: [ :stream | [ stream atEnd ] whileFalse: [ self compare: (STONJSON fromString: stream nextLine) ] ]
]

{ #category : 'private' }
MFReleaseComparison >> dataWith: entries [

	^ MFMixedLocaleData older: older newer: newer entries: entries
]

{ #category : 'accessing' }
MFReleaseComparison >> differences [
	"The cases whose text changed, and no entries say why. The text with the newer data is at the key `newer`."

	^ differences
]

{ #category : 'private' }
MFReleaseComparison >> entriesOf: aCase [
	"The entries that change the text, or nil. The ones that were found for the same locale before come first."

	| sets |
	sets := known at: (aCase at: 'locale') ifAbsentPut: [ OrderedCollection new ].
	^ sets
		  detect: [ :each | self is: aCase writtenWith: each ]
		  ifNone: [ (self newEntriesOf: aCase) ifNotNil: [ :entries | sets add: entries ] ]
]

{ #category : 'accessing' }
MFReleaseComparison >> explained [
	"The cases whose text changed, by the entry that changed it. A case can have several entries."

	^ explained
]

{ #category : 'private' }
MFReleaseComparison >> fewestOf: all for: aCase [
	"The last entry of the shortest beginning of `all` that gives the text is needed. Then the same with this entry and the ones before it, until the needed ones are enough."

	| needed rest |
	needed := OrderedCollection new.
	rest := all.
	[ self is: aCase writtenWith: needed ] whileFalse: [
			| size |
			size := self shortestOf: rest with: needed for: aCase.
			needed add: (rest at: size).
			rest := rest first: size - 1 ].
	^ needed asArray
]

{ #category : 'private' }
MFReleaseComparison >> forgetLocales [
	"The sections of all languages, read twice, do not fit in the memory of an image."

	writer forgetLocales.
	older flush.
	newer flush
]

{ #category : 'initialization' }
MFReleaseComparison >> initialize [

	super initialize.
	changes := Dictionary new.
	known := Dictionary new.
	explained := Dictionary new.
	differences := OrderedCollection new
]

{ #category : 'accessing' }
MFReleaseComparison >> intl [
	"The comparison of the older data with `Intl`. It reads each case before I do."

	^ intl
]

{ #category : 'private' }
MFReleaseComparison >> is: aCase writtenWith: entries [
	"Whether these entries alone change the older text into the newer one."

	^ (self textFor: aCase by: (self writerWith: (self dataWith: entries))) = (aCase at: 'newer')
]

{ #category : 'private' }
MFReleaseComparison >> newEntriesOf: aCase [

	| all |
	all := self changesFor: aCase.
	^ (self is: aCase writtenWith: all) ifTrue: [ self fewestOf: all for: aCase ]
]

{ #category : 'initialization' }
MFReleaseComparison >> setOlder: aLocaleData newer: anotherLocaleData [

	older := aLocaleData.
	newer := anotherLocaleData.
	intl := self writerWith: older.
	writer := self writerWith: newer
]

{ #category : 'private' }
MFReleaseComparison >> shortestOf: rest with: needed for: aCase [
	"How many of the first entries of `rest` give the text together with the needed ones. All of them do, and none does not."

	| tooFew enough |
	tooFew := 0.
	enough := rest size.
	[ enough - tooFew > 1 ] whileTrue: [
			| middle |
			middle := tooFew + enough // 2.
			(self is: aCase writtenWith: (rest first: middle) , needed)
				ifTrue: [ enough := middle ]
				ifFalse: [ tooFew := middle ] ].
	^ enough
]

{ #category : 'private' }
MFReleaseComparison >> textFor: aCase by: aComparison [

	^ [ aComparison textFor: aCase ]
		  on: Error
		  do: [ :error | error description ]
]

{ #category : 'private' }
MFReleaseComparison >> writerWith: aLocaleData [

	^ MFIntlComparison new
		  data: aLocaleData;
		  yourself
]
