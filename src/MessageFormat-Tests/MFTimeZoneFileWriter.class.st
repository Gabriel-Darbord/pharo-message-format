"
I write a file of the time zone database for the tests, in the second version of the format, so that no test depends on the files of the computer.

```
(MFTimeZoneFileWriter new
	 offset: 3600 isDaylight: false;
	 rule: 'CET-1CEST,M3.5.0,M10.5.0/3';
	 bytes) size
"""""">>> 136""""""
```
"
Class {
	#name : 'MFTimeZoneFileWriter',
	#superclass : 'Object',
	#instVars : [
		'changes',
		'types',
		'rule'
	],
	#category : 'MessageFormat-Tests-Support',
	#package : 'MessageFormat-Tests',
	#tag : 'Support'
}

{ #category : 'adding' }
MFTimeZoneFileWriter >> at: utcSeconds use: aNumber [
	"From that time on the setting with this number is valid. The first one is 0."

	changes add: utcSeconds -> aNumber
]

{ #category : 'accessing' }
MFTimeZoneFileWriter >> bytes [

	^ ByteArray streamContents: [ :stream |
			  self writeHeaderFor: 0 types: 1 on: stream.
			  stream next: 10 put: 0.
			  self writeHeaderFor: changes size types: types size on: stream.
			  changes do: [ :each | self write: each key size: 8 on: stream ].
			  changes do: [ :each | stream nextPut: each value ].
			  types do: [ :each |
					  self write: each key size: 4 on: stream.
					  stream nextPut: (each value
							   ifTrue: [ 1 ]
							   ifFalse: [ 0 ]).
					  stream nextPut: 0 ].
			  stream
				  nextPutAll: 'ABC' asByteArray;
				  nextPut: 0.
			  stream
				  nextPut: 10;
				  nextPutAll: rule asByteArray;
				  nextPut: 10 ]
]

{ #category : 'initialization' }
MFTimeZoneFileWriter >> initialize [

	super initialize.
	changes := OrderedCollection new.
	types := OrderedCollection new.
	rule := ''
]

{ #category : 'adding' }
MFTimeZoneFileWriter >> offset: seconds isDaylight: aBoolean [
	"A setting of the clocks. The first one is valid before all changes."

	types add: seconds -> aBoolean
]

{ #category : 'accessing' }
MFTimeZoneFileWriter >> rule: aString [
	"What happens after the last change, in the form of POSIX."

	rule := aString
]

{ #category : 'private' }
MFTimeZoneFileWriter >> write: anInteger size: aSize on: aStream [

	aSize to: 1 by: -1 do: [ :index | aStream nextPut: (anInteger bitAnd: (1 bitShift: aSize * 8) - 1) >> (index - 1 * 8) \\ 256 ]
]

{ #category : 'private' }
MFTimeZoneFileWriter >> writeHeaderFor: changeCount types: typeCount on: aStream [

	aStream
		nextPutAll: 'TZif2' asByteArray;
		next: 15 put: 0.
	{
		0.
		0.
		0.
		changeCount.
		typeCount.
		4 } do: [ :each | self write: each size: 4 on: aStream ]
]
