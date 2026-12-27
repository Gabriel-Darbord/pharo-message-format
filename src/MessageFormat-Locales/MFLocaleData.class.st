"
I hold the data of CLDR for the languages that a program loaded. My files are in `data/` of the repository: one for each locale, and `supplemental` for what belongs to all.

`MFLocaleData current` is the instance that messages use. The baseline gives it the root and English. A program adds what it needs:

`MFLocaleData current load: #( 'fr' 'ar' )`

A language comes with its regions, such as `fr-CA`, and with its parents. The text of the files stays compressed in the image. A section is read when a message needs it, and `flush` forgets what was read.

The names of the Gregorian calendar are always there. The ones of another calendar are read for all loaded languages with `MFLocaleData current loadCalendar: 'hebrew'`.
"
Class {
	#name : 'MFLocaleData',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'sections',
		'values',
		'records',
		'locales',
		'tree',
		'calendars'
	],
	#classInstVars : [
		'current',
		'defaultDirectory'
	],
	#category : 'MessageFormat-Locales-Data',
	#package : 'MessageFormat-Locales',
	#tag : 'Data'
}

{ #category : 'accessing' }
MFLocaleData class >> current [
	"The data that messages use. The first time I read the root and English."

	^ current ifNil: [
			  current := (self on: self defaultDirectory)
				             load: 'en';
				             yourself ]
]

{ #category : 'accessing' }
MFLocaleData class >> current: aLocaleData [
	"Use other data, or start again with nil."

	current := aLocaleData
]

{ #category : 'accessing' }
MFLocaleData class >> defaultDirectory [
	"The directory `data` of the repository that this code was loaded from. A program that has its files in another place says so with `defaultDirectory:`."

	defaultDirectory ifNotNil: [ :directory | directory exists ifTrue: [ ^ directory ] ].
	^ self repositoryDirectories detect: [ :each | (each / 'supplemental.jsonl') exists ] ifNone: [
			  MFMissingData signal:
				  'The files of the languages are not found. They are in the directory `data` of the repository of MessageFormat. Say where it is with: MFLocaleData defaultDirectory: ''...'' asFileReference' ]
]

{ #category : 'accessing' }
MFLocaleData class >> defaultDirectory: aFileReference [

	defaultDirectory := aFileReference
]

{ #category : 'instance creation' }
MFLocaleData class >> on: aDirectory [

	^ self new
		  directory: aDirectory;
		  yourself
]

{ #category : 'private' }
MFLocaleData class >> repositoryDirectories [
	"Where Iceberg has this package. An image without Iceberg has no such place."

	| iceberg |
	iceberg := self class environment at: #IceRepository ifAbsent: [ ^ #(  ) ].
	^ iceberg registry
		  select: [ :each | each location isNotNil and: [ each includesPackageNamed: self package name ] ]
		  thenCollect: [ :each | each location asFileReference / 'data' ]
]

{ #category : 'calendars' }
MFLocaleData >> addCalendarSections: names [
	"Read some sections of the files that are loaded. All files are read before anything changes, so a file that fails leaves me as I was."

	| select supplemental added |
	select := [ :each | names includes: each ].
	supplemental := self readFile: 'supplemental' select: select.
	added := records collect: [ :each | self readFile: each name select: select ].
	sections addAll: supplemental.
	records keysAndValuesDo: [ :name :record | record addSections: (added at: name) ].
	calendars addAll: names.
	self flush
]

{ #category : 'accessing' }
MFLocaleData >> availableNames [
	"The names of the locales that have a file."

	^ self supplementalAt: 'locales'
]

{ #category : 'calendars' }
MFLocaleData >> checkCalendar: aString [
	"Signal an error when the names and patterns of a calendar are not loaded."

	(calendars includes: 'calendar-' , aString) ifFalse: [
			MFMissingData signal:
				('The calendar {1} is not loaded. Load it with: MFLocaleData current loadCalendar: {1}' format: { aString printString }) ]
]

{ #category : 'calendars' }
MFLocaleData >> dataNameOfCalendar: aString [
	"The name under which the data of a calendar stand: `islamic` for `islamic-civil`."

	^ (self supplementalAt: 'calendars')
		  at: aString
		  ifAbsent: [ MFMissingData signal: ('CLDR has no calendar {1}' format: { aString printString }) ]
]

{ #category : 'accessing' }
MFLocaleData >> digitsOf: aNumberingSystem [
	"The ten digits, or nil when the name is unknown or the system does not write numbers digit by digit."

	^ (self supplementalAt: 'digits') at: aNumberingSystem ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MFLocaleData >> directory [

	^ directory
]

{ #category : 'accessing' }
MFLocaleData >> directory: aFileReference [

	directory := aFileReference asFileReference.
	sections := self readFile: 'supplemental'.
	self flush
]

{ #category : 'accessing' }
MFLocaleData >> flush [
	"Forget what was read from the sections. They are read again when a message needs them."

	values := Dictionary new.
	locales := Dictionary new.
	tree := nil.
	records do: [ :each | each flush ]
]

{ #category : 'initialization' }
MFLocaleData >> initialize [

	super initialize.
	records := Dictionary new.
	calendars := Set new.
	self flush
]

{ #category : 'testing' }
MFLocaleData >> isLoaded: aString [
	"Whether a message can be written in this language without reading a file."

	^ records includesKey: (self tree bestNameFor: (MFLocaleId from: aString))
]

{ #category : 'calendars' }
MFLocaleData >> isWanted: aSectionName [
	"The sections of a calendar stay in the files until a program asks for this calendar."

	^ (aSectionName beginsWith: 'calendar-') not or: [ calendars includes: aSectionName ]
]

{ #category : 'loading' }
MFLocaleData >> load: aNameOrCollection [
	"Read one language or several. `fr` brings `fr-CA` and all others; `fr-CA` brings only itself and its parents."

	aNameOrCollection isString ifFalse: [ ^ aNameOrCollection do: [ :each | self load: each ] ].
	(self namesToLoadFor: aNameOrCollection) do: [ :each | self recordNamed: each ].
	locales := Dictionary new
]

{ #category : 'loading' }
MFLocaleData >> loadAll [

	self load: self availableNames
]

{ #category : 'calendars' }
MFLocaleData >> loadAllCalendars [

	self loadCalendar: (self supplementalAt: 'calendars') keys
]

{ #category : 'calendars' }
MFLocaleData >> loadCalendar: aNameOrCollection [
	"Read the names and patterns of one calendar or several, such as `hebrew`. They count for the languages that are loaded now and for all that come later. The Gregorian calendar is always here."

	| name names |
	aNameOrCollection isString ifFalse: [ ^ aNameOrCollection do: [ :each | self loadCalendar: each ] ].
	name := self dataNameOfCalendar: aNameOrCollection.
	name = 'gregorian' ifTrue: [ ^ self ].
	names := #( 'calendar-generic' ) , { ('calendar-' , name) } reject: [ :each | calendars includes: each ].
	names ifNotEmpty: [ self addCalendarSections: names ]
]

{ #category : 'accessing' }
MFLocaleData >> loadedNames [

	^ records keys sorted
]

{ #category : 'accessing' }
MFLocaleData >> localeNamed: aString [
	"A language that CLDR does not know has the values of the root. One that is known and not loaded is an error."

	^ locales at: aString ifAbsentPut: [
			  | id name |
			  id := MFLocaleId from: aString.
			  name := self tree bestNameFor: id.
			  MFLocale new
				  setId: id record: (records at: name ifAbsent: [
								   MFMissingData signal: ('The language {1} is not loaded. Load it with: MFLocaleData current load: {2}' format: {
													    aString.
													    id language printString }) ])
				  data: self;
				  yourself ]
]

{ #category : 'private' }
MFLocaleData >> namesToLoadFor: aString [

	| id name |
	id := self tree canonicalize: (MFLocaleId from: aString).
	name := self tree bestNameFor: id.
	name = id language ifFalse: [ ^ { name } ].
	^ self availableNames select: [ :each | (each copyUpTo: $-) = name ]
]

{ #category : 'accessing' }
MFLocaleData >> normalizer [

	^ values at: #normalizer ifAbsentPut: [
			  MFNormalizer
				  decompositions: (self supplementalAt: 'decompositions')
				  classes: (self supplementalAt: 'combiningClasses')
				  exclusions: (self supplementalAt: 'compositionExclusions') ]
]

{ #category : 'printing' }
MFLocaleData >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' (CLDR ';
		nextPutAll: self version;
		nextPutAll: ', ';
		print: records size;
		nextPutAll: ' locales)'
]

{ #category : 'private' }
MFLocaleData >> readFile: aName [
	"The sections of a file by their names, not read yet."

	^ self readFile: aName select: [ :each | self isWanted: each ]
]

{ #category : 'private' }
MFLocaleData >> readFile: aName select: aBlock [
	"The sections whose names are fine for aBlock."

	| file result |
	file := directory / (aName , '.jsonl').
	file exists ifFalse: [ MFMissingData signal: ('The file {1} is not found' format: { file fullName }) ].
	result := Dictionary new.
	file readStreamDo: [ :stream |
			[ stream atEnd ] whileFalse: [
					| line name |
					line := stream upTo: Character lf.
					name := (line copyAfter: $") copyUpTo: $".
					(line isNotEmpty and: [ aBlock value: name ]) ifTrue: [ result at: name put: (MFDataSection text: line) ] ] ].
	^ result
]

{ #category : 'private' }
MFLocaleData >> recordNamed: aName [
	"The record of a locale. Read its file, and first the ones of its parents, when they are not here."

	^ records at: aName ifAbsentPut: [
			  MFLocaleRecord
				  name: aName
				  parent: ((self tree parentOf: aName) ifNotNil: [ :parent | self recordNamed: parent ])
				  sections: (self readFile: aName) ]
]

{ #category : 'accessing' }
MFLocaleData >> sizeInBytes [
	"What the compressed sections take in the image."

	^ (sections sumNumbers: [ :each | each sizeInBytes ]) + (records sumNumbers: [ :each | each sizeInBytes ])
]

{ #category : 'accessing' }
MFLocaleData >> sizeInBytesOf: aCollection [
	"What the compressed sections with these names, such as `lists`, take in the image for all languages that are loaded."

	^ (aCollection sumNumbers: [ :each | sections at: each ifPresent: [ :section | section sizeInBytes ] ifAbsent: [ 0 ] ])
	  + (records sumNumbers: [ :each | each sizeInBytesOf: aCollection ])
]

{ #category : 'accessing' }
MFLocaleData >> supplementalAt: aName [

	^ values at: aName ifAbsentPut: [ (sections at: aName) read ]
]

{ #category : 'accessing' }
MFLocaleData >> tree [

	^ tree ifNil: [
			  tree := MFLocaleTree new
				          parents: (self supplementalAt: 'parents');
				          likely: (self supplementalAt: 'likely');
				          aliases: (self supplementalAt: 'aliases');
				          names: (self supplementalAt: 'locales') asSet;
				          yourself ]
]

{ #category : 'loading' }
MFLocaleData >> unload: aName [
	"Remove a language with its regions."

	records keys select: [ :each | (each copyUpTo: $-) = aName ] thenDo: [ :each | records removeKey: each ].
	locales := Dictionary new
]

{ #category : 'accessing' }
MFLocaleData >> version [
	"The version of CLDR, such as `49.1.0`."

	^ (self supplementalAt: 'version') at: 'cldr'
]
