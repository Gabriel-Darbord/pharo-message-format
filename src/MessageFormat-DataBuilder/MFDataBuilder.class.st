"
I make the files of `data/` from a release of cldr-json and the Unicode character database. Only somebody who changes the version of the data needs me: `scripts/fetch-cldr.sh` fetches the release, and `docs/data.md` says how to call me.

`source` is the directory of the unzipped cldr-json, with `common` of the same version of CLDR in it: see MFNumberSystemsReader. `unicode` is the one that has UnicodeData.txt and CompositionExclusions.txt, and `target` is the directory to write.

For each locale I write one file with a line for each section: numbers, currencies, dates, zones and units. A line holds only what is different from the parent of the locale. `null` says that the parent has a value and the locale has none.
"
Class {
	#name : 'MFDataBuilder',
	#superclass : 'Object',
	#instVars : [
		'source',
		'unicode',
		'target',
		'supplemental',
		'sections',
		'systems'
	],
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'building' }
MFDataBuilder >> build [
	"Write all files. The files of locales that the release no longer has are removed."

	target ensureCreateDirectory.
	target files select: [ :each | each extension = 'jsonl' ] thenDo: [ :each | each ensureDelete ].
	self write: self supplemental to: 'supplemental'.
	self localeNames do: [ :each | self buildLocale: each ]
]

{ #category : 'building' }
MFDataBuilder >> buildLocale: aName [

	| parent own |
	parent := self parentOf: aName.
	own := self sectionsOf: aName.
	self
		write: (parent ifNil: [ own ] ifNotNil: [ (MFSectionDifference removal: nil) from: (self sectionsOf: parent) to: own ])
		to: aName
]

{ #category : 'private' }
MFDataBuilder >> directoryNameOf: aName [

	^ aName = 'root'
		  ifTrue: [ 'und' ]
		  ifFalse: [ aName ]
]

{ #category : 'initialization' }
MFDataBuilder >> initialize [

	super initialize.
	sections := OrderedDictionary new.
	systems := OrderedDictionary new
]

{ #category : 'building' }
MFDataBuilder >> localeNames [
	"Parents come before their children, so that their sections are still in the cache."

	^ (source / 'cldr-numbers-full' / 'main') directories collect: [ :each | self nameOf: each basename ] as: SortedCollection
]

{ #category : 'private' }
MFDataBuilder >> merge: aDictionary into: aParent [

	| result |
	result := aParent copy.
	aDictionary keysAndValuesDo: [ :key :value |
			result at: key put: (value isDictionary
					 ifTrue: [ self merge: value into: (aParent at: key ifAbsent: [ Dictionary new ]) ]
					 ifFalse: [ value ]) ].
	^ result
]

{ #category : 'private' }
MFDataBuilder >> nameOf: aDirectoryName [
	"The release names the root `und`."

	^ aDirectoryName = 'und'
		  ifTrue: [ 'root' ]
		  ifFalse: [ aDirectoryName ]
]

{ #category : 'building' }
MFDataBuilder >> parentOf: aName [

	^ MFLocaleTree new
		  parents: (self supplemental at: 'parents');
		  likely: (self supplemental at: 'likely');
		  names: (self supplemental at: 'locales') asSet;
		  parentOf: aName
]

{ #category : 'building' }
MFDataBuilder >> sectionsOf: aName [
	"The last ones stay in memory: a locale and its parents are asked for one after the other."

	^ sections at: aName ifAbsent: [
			  | new |
			  sections size > 12 ifTrue: [ sections removeKey: sections keys first ].
			  new := MFLocaleDataReader new
				         source: source;
				         name: (self directoryNameOf: aName);
				         systems: (self systemsOf: aName);
				         sections.
			  sections at: aName put: new.
			  new ]
]

{ #category : 'accessing' }
MFDataBuilder >> source: aFileReference [

	source := aFileReference asFileReference
]

{ #category : 'building' }
MFDataBuilder >> supplemental [

	^ supplemental ifNil: [
			  supplemental := MFSupplementalDataReader new
				                  source: source;
				                  unicode: unicode;
				                  names: self localeNames;
				                  sections ]
]

{ #category : 'building' }
MFDataBuilder >> systemsOf: aName [
	"The signs and patterns of numbering systems in the XML of the locale, and in the ones of its parents where it has none. The last ones stay in memory."

	^ systems at: aName ifAbsent: [
			  | file new |
			  file := source / 'common' / 'main' / ((self xmlNameOf: aName) , '.xml').
			  new := MFNumberSystemsReader new
				         source: (file readStreamEncoded: 'utf8' do: [ :stream | stream contents ]);
				         systems.
			  (self parentOf: aName) ifNotNil: [ :parent | new := self merge: new into: (self systemsOf: parent) ].
			  systems size > 12 ifTrue: [ systems removeKey: systems keys first ].
			  systems at: aName put: new.
			  new ]
]

{ #category : 'accessing' }
MFDataBuilder >> target: aFileReference [

	target := aFileReference asFileReference
]

{ #category : 'accessing' }
MFDataBuilder >> unicode: aFileReference [

	unicode := aFileReference asFileReference
]

{ #category : 'writing' }
MFDataBuilder >> write: aDictionary to: aName [
	"Each line is a JSON object with one section. The keys are sorted, so that two versions of the data can be compared."

	target / (aName , '.jsonl') writeStreamDo: [ :stream |
			aDictionary keys sorted do: [ :key |
					stream nextPut: ${.
					self writeJson: key on: stream.
					stream nextPut: $:.
					self writeJson: (aDictionary at: key) on: stream.
					stream
						nextPut: $};
						lf ] ]
]

{ #category : 'writing' }
MFDataBuilder >> writeJson: anObject on: aStream [

	anObject isDictionary ifFalse: [ ^ STONJSON put: anObject onStream: aStream ].
	aStream nextPut: ${.
	anObject keys sorted
		do: [ :key |
				STONJSON put: key onStream: aStream.
				aStream nextPut: $:.
				self writeJson: (anObject at: key) on: aStream ]
		separatedBy: [ aStream nextPut: $, ].
	aStream nextPut: $}
]

{ #category : 'private' }
MFDataBuilder >> xmlNameOf: aName [
	"CLDR writes a variant in capitals in the XML, and cldr-json does not: `be_TARASK` is `be-tarask`."

	| parts |
	parts := aName substrings: '-'.
	^ '_' join: { parts first } , (parts allButFirst collect: [ :each |
				   each size > 4
					   ifTrue: [ each asUppercase ]
					   ifFalse: [ each ] ])
]
