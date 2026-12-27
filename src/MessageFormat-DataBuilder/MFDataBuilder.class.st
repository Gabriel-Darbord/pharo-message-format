"
I make the files of `data/` from a release of cldr-json and the Unicode character database. Only somebody who changes the version of the data needs me: `scripts/fetch-cldr.sh` fetches the release, and `docs/data.md` says how to call me.

`source` is the directory of the unzipped cldr-json, with `common` of the same version of CLDR in it: see MFLocaleXMLReader. `unicode` is the one that has UnicodeData.txt and CompositionExclusions.txt, and `target` is the directory to write.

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
		'systems',
		'skeletons'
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
	systems := OrderedDictionary new.
	skeletons := OrderedDictionary new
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

{ #category : 'private' }
MFDataBuilder >> remember: aDictionary at: aName ifAbsentPut: aBlock [
	"The last ones stay in memory: a locale and its parents are asked for one after the other."

	^ aDictionary at: aName ifAbsent: [
			  | new |
			  new := aBlock value.
			  aDictionary size > 12 ifTrue: [ aDictionary removeKey: aDictionary keys first ].
			  aDictionary at: aName put: new.
			  new ]
]

{ #category : 'building' }
MFDataBuilder >> sectionsOf: aName [

	^ self remember: sections at: aName ifAbsentPut: [
			  MFLocaleDataReader new
				  source: source;
				  name: (self directoryNameOf: aName);
				  systems: (self systemsOf: aName);
				  skeletons: (self skeletonsOf: aName);
				  sections ]
]

{ #category : 'building' }
MFDataBuilder >> skeletonsOf: aName [
	"For each calendar the skeletons for which the locale, or a parent of it, has a pattern in the XML."

	^ self remember: skeletons at: aName ifAbsentPut: [
			  | new |
			  new := MFCalendarSkeletonsReader new
				         source: (self xmlOf: aName);
				         skeletons.
			  (self parentOf: aName) ifNotNil: [ :parent |
					  (self skeletonsOf: parent) keysAndValuesDo: [ :calendar :all |
						  new at: calendar put: (new at: calendar ifAbsent: [ Set new ]) , all ] ].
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
	"The signs and patterns of numbering systems in the XML of the locale, and in the ones of its parents where it has none."

	^ self remember: systems at: aName ifAbsentPut: [
			  | new |
			  new := MFNumberSystemsReader new
				         source: (self xmlOf: aName);
				         systems.
			  (self parentOf: aName) ifNil: [ new ] ifNotNil: [ :parent | self merge: new into: (self systemsOf: parent) ] ]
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

{ #category : 'private' }
MFDataBuilder >> xmlOf: aName [
	"What the locale has in the XML of CLDR."

	^ source / 'common' / 'main' / ((self xmlNameOf: aName) , '.xml') readStreamEncoded: 'utf8' do: [ :stream | stream contents ]
]
