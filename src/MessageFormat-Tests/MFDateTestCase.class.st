"
I am the superclass of the tests that need time zones. I put a few of them in a file system in memory.
"
Class {
	#name : 'MFDateTestCase',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Support',
	#package : 'MessageFormat-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
MFDateTestCase class >> isAbstract [

	^ self == MFDateTestCase
]

{ #category : 'private' }
MFDateTestCase >> plain: aString [
	"English writes a narrow space before PM that no line can break. A plain one is easier to read here."

	^ aString copyReplaceAll: (Character codePoint: 16r202F) asString with: ' '
]

{ #category : 'running' }
MFDateTestCase >> setUp [

	super setUp.
	MFTimeZoneFiles default: self zoneFiles
]

{ #category : 'running' }
MFDateTestCase >> tearDown [

	MFTimeZoneFiles default: nil.
	super tearDown
]

{ #category : 'private' }
MFDateTestCase >> textOf: aResult [

	^ self plain: aResult text
]

{ #category : 'private' }
MFDateTestCase >> write: aName offset: seconds rule: aString in: aDirectory [

	| file |
	file := aDirectory resolveString: aName.
	file parent ensureCreateDirectory.
	file binaryWriteStreamDo: [ :stream |
			stream nextPutAll: (MFTimeZoneFileWriter new
					 offset: seconds isDaylight: false;
					 rule: aString;
					 bytes) ]
]

{ #category : 'accessing' }
MFDateTestCase >> zoneFiles [
	"The rules of today, as if the zones never had others."

	| directory |
	directory := FileSystem memory root / 'zoneinfo'.
	self
		write: 'Europe/Paris'
		offset: 3600
		rule: 'CET-1CEST,M3.5.0,M10.5.0/3'
		in: directory.
	self
		write: 'America/New_York'
		offset: -18000
		rule: 'EST5EDT,M3.2.0,M11.1.0'
		in: directory.
	self
		write: 'Asia/Tokyo'
		offset: 32400
		rule: 'JST-9'
		in: directory.
	self
		write: 'Asia/Kolkata'
		offset: 19800
		rule: 'IST-5:30'
		in: directory.
	self
		write: 'Australia/Sydney'
		offset: 36000
		rule: 'AEST-10AEDT,M10.1.0,M4.1.0/3'
		in: directory.
	directory / 'broken' writeStreamDo: [ :stream | stream << 'no zone at all, only a text that is long enough for a header' ].
	^ MFTimeZoneFiles on: directory
]
