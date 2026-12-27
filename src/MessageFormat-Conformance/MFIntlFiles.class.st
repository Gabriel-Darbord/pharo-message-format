"
I hold what MFIntlConformanceTest reads: the cases that Node wrote, and the data of the release of CLDR that Node has.

The program `checks/intl.sh` fills a directory, and the variable `MESSAGEFORMAT_INTL` of the environment names it. The first time I make `data` in it, which takes a few minutes. Without the variable I hold nothing.
"
Class {
	#name : 'MFIntlFiles',
	#superclass : 'TestResource',
	#instVars : [
		'directory',
		'data',
		'zones'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFIntlFiles >> buildData [
	"The new directory gets its name at the end, so that nobody takes half of the data for all of it."

	| target |
	target := directory / 'data-unfinished'.
	MFDataBuilder new
		source: directory / 'cldr';
		unicode: directory / 'ucd';
		target: target;
		build.
	target renameTo: 'data'
]

{ #category : 'accessing' }
MFIntlFiles >> data [

	^ data
]

{ #category : 'accessing' }
MFIntlFiles >> directory [
	"nil when nobody made the cases."

	^ directory
]

{ #category : 'running' }
MFIntlFiles >> setUp [

	super setUp.
	directory := (OSEnvironment current at: 'MESSAGEFORMAT_INTL' ifAbsent: [ ^ self ]) asFileReference.
	(directory / 'data') exists ifFalse: [ self buildData ].
	data := MFLocaleData on: directory / 'data'.
	data
		loadAll;
		loadAllCalendars.
	zones := MFTimeZoneFiles default.
	MFTimeZoneFiles default: (MFTimeZoneFiles on: directory / 'zoneinfo')
]

{ #category : 'running' }
MFIntlFiles >> tearDown [

	zones ifNotNil: [ MFTimeZoneFiles default: zones ].
	super tearDown
]
