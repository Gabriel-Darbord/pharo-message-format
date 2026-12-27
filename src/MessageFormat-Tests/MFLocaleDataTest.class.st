"
I test the loading of languages and how a locale takes values from its parents.
"
Class {
	#name : 'MFLocaleDataTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'running' }
MFLocaleDataTest >> newData [

	^ MFLocaleData on: MFLocaleData defaultDirectory
]

{ #category : 'tests' }
MFLocaleDataTest >> testDirectoryWithoutData [

	self should: [ MFLocaleData on: FileSystem memory root ] raise: MFMissingData
]

{ #category : 'tests' }
MFLocaleDataTest >> testEverySectionCanBeRead [

	self data availableNames do: [ :each |
			| locale |
			locale := self locale: each.
			#( 'numbers' 'currencies' 'dates' 'zones' 'units' ) do: [ :section |
				self deny: (locale sectionAt: section) isEmpty description: each ] ].
	self data flush
]

{ #category : 'tests' }
MFLocaleDataTest >> testFlushKeepsTheData [

	| data |
	data := self newData.
	data load: 'en'.
	data flush.
	self assert: (data localeNamed: 'en') dataName equals: 'en'
]

{ #category : 'tests' }
MFLocaleDataTest >> testLanguageThatIsNotLoaded [

	self
		should: [ self newData localeNamed: 'de-AT' ]
		raise: MFMissingData
		whoseDescriptionIncludes: 'MFLocaleData current load: ''de'''
		description: 'The text says what to do'
]

{ #category : 'tests' }
MFLocaleDataTest >> testLoadALanguageWithItsRegions [

	| data |
	data := self newData.
	data load: 'fr'.
	self assert: (data isLoaded: 'fr').
	self assert: (data isLoaded: 'fr-CA').
	self deny: (data isLoaded: 'de')
]

{ #category : 'tests' }
MFLocaleDataTest >> testLoadCalendar [
	"It counts for the languages before it and after it."

	| data hebrew |
	data := self newData.
	data load: 'en'.
	self
		should: [ data checkCalendar: 'hebrew' ]
		raise: MFMissingData
		whoseDescriptionIncludes: 'loadCalendar: ''hebrew'''
		description: 'The text says what to do'.
	data loadCalendar: 'hebrew'.
	data load: 'fr'.
	data checkCalendar: 'hebrew'.
	#( 'en' 'fr' ) do: [ :each |
			hebrew := (data localeNamed: each) sectionAt: 'dates' in: 'hebrew'.
			self assert: hebrew size > 5 ].
	self should: [ data checkCalendar: 'coptic' ] raise: MFMissingData.
	self should: [ data loadCalendar: 'klingon' ] raise: MFMissingData
]

{ #category : 'tests' }
MFLocaleDataTest >> testLoadCalendarAfterAFailure [
	"A file that cannot be read leaves the data as they were, so the calendar can be loaded later."

	| directory data file text |
	directory := FileSystem memory root.
	#( 'supplemental.jsonl' 'root.jsonl' 'en.jsonl' 'en-001.jsonl' 'en-GB.jsonl' ) do: [ :each |
		directory / each writeStreamDo: [ :stream | stream nextPutAll: (MFLocaleData defaultDirectory / each) contents ] ].
	data := (MFLocaleData on: directory)
		        load: 'en-GB';
		        yourself.
	#( 'supplemental.jsonl' 'en.jsonl' ) do: [ :each |
			file := directory / each.
			text := file contents.
			file delete.
			self should: [ data loadCalendar: 'hebrew' ] raise: MFMissingData.
			self should: [ data checkCalendar: 'hebrew' ] raise: MFMissingData.
			file writeStreamDo: [ :stream | stream nextPutAll: text ] ].
	data loadCalendar: 'hebrew'.
	MFLocaleData current: data.
	self
		assert: ((MessageFormat locale: 'en-GB' source: '{$d :date calendar=hebrew}') format:
				 { ('d' -> (Date year: 2026 month: 7 day: 1)) } asDictionary)
		equals: '16 Tamuz 5786'
]

{ #category : 'tests' }
MFLocaleDataTest >> testLoadOneRegionWithItsParents [

	| data |
	data := self newData.
	data load: #( 'es-MX' 'zh-TW' ).
	self assert: data loadedNames equals: #( 'es' 'es-419' 'es-MX' 'root' 'zh-Hant' )
]

{ #category : 'tests' }
MFLocaleDataTest >> testSizeOfSections [

	| data names |
	data := self newData.
	data load: 'en'.
	self assert: (data sizeInBytesOf: #( 'calendar-hebrew' )) equals: 0.
	data loadCalendar: 'hebrew'.
	names := #( 'lists' 'calendar-hebrew' 'pluralRanges' ).
	names do: [ :each | self assert: (data sizeInBytesOf: { each }) > 0 ].
	self assert: (data sizeInBytesOf: names) equals: (names sumNumbers: [ :each | data sizeInBytesOf: { each } ]).
	self assert: (data sizeInBytesOf: names) < data sizeInBytes
]

{ #category : 'tests' }
MFLocaleDataTest >> testUnknownLanguageNeedsNoFile [

	| data |
	data := self newData.
	data load: 'root'.
	self assert: (data localeNamed: 'tlh') dataName equals: 'root'
]

{ #category : 'tests' }
MFLocaleDataTest >> testUnload [

	| data |
	data := self newData.
	data load: 'ja'.
	data unload: 'ja'.
	self assert: data loadedNames equals: #( 'root' )
]

{ #category : 'tests' }
MFLocaleDataTest >> testValueThatOnlyTheParentHas [
	"The symbol $AR of French is not used in Canada, which writes the code ARS."

	self assert: (((self locale: 'fr') sectionAt: 'currencies') at: 'ARS' at: 'symbol') equals: '$AR'.
	self deny: ((((self locale: 'fr-CA') sectionAt: 'currencies') at: 'ARS') includesKey: 'symbol')
]

{ #category : 'tests' }
MFLocaleDataTest >> testValuesOfTheParents [
	"Austria changes the group sign of German, and keeps its decimal sign."

	| austria germany |
	austria := ((self locale: 'de-AT') sectionAt: 'numbers') at: 'latn' at: 'symbols'.
	germany := ((self locale: 'de') sectionAt: 'numbers') at: 'latn' at: 'symbols'.
	self assert: (austria at: 'decimal') equals: ','.
	self assert: (austria at: 'group') equals: (Character codePoint: 160) asString.
	self assert: (germany at: 'group') equals: '.'
]

{ #category : 'tests' }
MFLocaleDataTest >> testVersion [

	self assert: self data version equals: '49.1.0'
]
