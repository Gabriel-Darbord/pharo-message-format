"
I read one compiled time zone file, in the format of RFC 9636. The file has its data twice: first with times of 4 bytes, for old programs, and then with times of 8 bytes. I read the second part, or the first one when the file is of version 1.
"
Class {
	#name : 'MFTimeZoneFileReader',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'typeCount',
		'timeCount',
		'nameSize',
		'leapCount',
		'standardCount',
		'utcCount'
	],
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'instance creation' }
MFTimeZoneFileReader class >> on: aBinaryStream [

	^ self new
		  stream: aBinaryStream;
		  yourself
]

{ #category : 'private' }
MFTimeZoneFileReader >> nextInteger: aSize [
	"The files have the first byte first, and negative numbers as the complement of two."

	| value limit |
	value := (stream next: aSize) inject: 0 into: [ :number :byte | number * 256 + byte ].
	limit := 1 bitShift: aSize * 8.
	^ value * 2 >= limit
		  ifTrue: [ value - limit ]
		  ifFalse: [ value ]
]

{ #category : 'reading' }
MFTimeZoneFileReader >> readHeader [
	"Answer the version of the format: 1, 2 or more."

	| version |
	(stream next: 4) asByteArray = 'TZif' asByteArray ifFalse: [ MFError signal: 'This is no time zone file' ].
	version := stream next.
	stream next: 15.
	utcCount := self nextInteger: 4.
	standardCount := self nextInteger: 4.
	leapCount := self nextInteger: 4.
	timeCount := self nextInteger: 4.
	typeCount := self nextInteger: 4.
	nameSize := self nextInteger: 4.
	^ version = 0
		  ifTrue: [ 1 ]
		  ifFalse: [ version - $0 asInteger ]
]

{ #category : 'reading' }
MFTimeZoneFileReader >> readRule [
	"The last line of the file. It can be empty."

	| line |
	stream next.
	line := (stream upTo: 10) asByteArray utf8Decoded.
	^ line ifNotEmpty: [ MFTimeZoneRule from: line ] ifEmpty: [ nil ]
]

{ #category : 'reading' }
MFTimeZoneFileReader >> readTypes [

	^ (1 to: typeCount) collect: [ :each |
			  | offset isDaylight |
			  offset := self nextInteger: 4.
			  isDaylight := stream next = 1.
			  stream next.
			  MFClockType offset: offset isMarkedDaylight: isDaylight ]
]

{ #category : 'reading' }
MFTimeZoneFileReader >> readZoneNamed: aString [

	| size times indexes types |
	size := 4.
	self readHeader > 1 ifTrue: [
			self skipBody: size.
			self readHeader.
			size := 8 ].
	times := (1 to: timeCount) collect: [ :each | self nextInteger: size ].
	indexes := (stream next: timeCount) asArray.
	types := self readTypes.
	stream next: nameSize + (leapCount * (size + 4)) + standardCount + utcCount.
	^ MFRegionTimeZone
		  name: aString
		  times: times
		  types: { types first } , (indexes collect: [ :each | types at: each + 1 ])
		  rule: (size = 8 ifTrue: [ self readRule ])
]

{ #category : 'reading' }
MFTimeZoneFileReader >> skipBody: aSize [

	stream next: timeCount * (aSize + 1) + (typeCount * 6) + nameSize + (leapCount * (aSize + 4)) + standardCount + utcCount
]

{ #category : 'initialization' }
MFTimeZoneFileReader >> stream: aBinaryStream [

	stream := aBinaryStream
]
