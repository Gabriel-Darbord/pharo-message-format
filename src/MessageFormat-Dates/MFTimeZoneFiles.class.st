"
I read time zones from a directory with compiled files of the time zone database of IANA. Linux and macOS have one, and keep it up to date. On Windows, or to be independent of the system, unpack the package `tzdata` of any distribution and say `MFTimeZoneFiles default: (MFTimeZoneFiles on: aDirectory)`.

The name of a zone can come from a translation. I accept only letters, digits and `_ + - /` in it, so that it never leaves the directory.

I read the format of RFC 9636.
"
Class {
	#name : 'MFTimeZoneFiles',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'zones'
	],
	#classInstVars : [
		'default'
	],
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'accessing' }
MFTimeZoneFiles class >> default [
	"The files of the system, unless the program said something else."

	^ default ifNil: [ default := self on: self systemDirectory ]
]

{ #category : 'accessing' }
MFTimeZoneFiles class >> default: aTimeZoneFiles [
	"nil looks for the files of the system again."

	default := aTimeZoneFiles
]

{ #category : 'instance creation' }
MFTimeZoneFiles class >> on: aDirectory [

	^ self new
		  directory: aDirectory;
		  yourself
]

{ #category : 'class initialization' }
MFTimeZoneFiles class >> reset [
	"An image can move to a computer whose files are at another place."

	<script>
	default := nil
]

{ #category : 'accessing' }
MFTimeZoneFiles class >> systemDirectory [
	"nil when the system has none, as Windows."

	^ #( '/usr/share/zoneinfo' '/usr/lib/zoneinfo' '/usr/share/lib/zoneinfo' '/etc/zoneinfo' )
		  detect: [ :each | each asFileReference exists ]
		  ifFound: [ :each | each asFileReference ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MFTimeZoneFiles >> directory [

	^ directory
]

{ #category : 'initialization' }
MFTimeZoneFiles >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'initialization' }
MFTimeZoneFiles >> initialize [

	super initialize.
	zones := Dictionary new
]

{ #category : 'testing' }
MFTimeZoneFiles >> isName: aString [
	"A name such as `America/Port-au-Prince` or `Etc/GMT+5`, that names a file below the directory."

	^ aString isNotEmpty and: [
			  (aString allSatisfy: [ :each | each asInteger < 128 and: [ each isAlphaNumeric or: [ '_+-/' includes: each ] ] ]) and: [
				  aString first isLetter ] ]
]

{ #category : 'private' }
MFTimeZoneFiles >> signalUnknown: aString [

	^ MFMissingData signal: ('There is no time zone `{1}`' format: { aString })
]

{ #category : 'accessing' }
MFTimeZoneFiles >> zoneNamed: aString [
	"Read a zone once. Signal MFMissingData when there is no such zone."

	^ zones at: aString ifAbsentPut: [
			  | file |
			  directory ifNil: [
				  MFMissingData signal: 'This computer has no time zone files at the usual places. See the comment of MFTimeZoneFiles' ].
			  file := (self isName: aString) ifTrue: [ directory resolveString: aString ].
			  (file isNotNil and: [ file isFile ]) ifFalse: [ self signalUnknown: aString ].
			  file binaryReadStreamDo: [ :stream | (MFTimeZoneFileReader on: stream) readZoneNamed: aString ] ]
]
