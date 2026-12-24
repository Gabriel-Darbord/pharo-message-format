"
I am always at the same distance from UTC, in seconds. A date of Pharo and a date such as `2026-01-02T15:04:06+01:00` know no more about their time zone than this.

```
(MFTimeZone named: 'UTC') name
"""""">>> 'Etc/UTC'""""""
```
"
Class {
	#name : 'MFFixedTimeZone',
	#superclass : 'MFTimeZone',
	#instVars : [
		'offset'
	],
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'accessing' }
MFFixedTimeZone >> identifier [
	"`UTC` or `+05:30`. Zones with a part of a minute exist only in old times."

	offset = 0 ifTrue: [ ^ 'UTC' ].
	^ String streamContents: [ :stream |
			  stream
				  nextPut: (offset < 0
						   ifTrue: [ $- ]
						   ifFalse: [ $+ ]);
				  nextPutAll: (offset abs // 3600 printPaddedWith: $0 to: 2);
				  nextPut: $:;
				  nextPutAll: (offset abs // 60 \\ 60 printPaddedWith: $0 to: 2) ]
]

{ #category : 'accessing' }
MFFixedTimeZone >> name [

	^ offset = 0
		  ifTrue: [ 'Etc/UTC' ]
		  ifFalse: [ nil ]
]

{ #category : 'initialization' }
MFFixedTimeZone >> offset: seconds [

	offset := seconds
]

{ #category : 'accessing' }
MFFixedTimeZone >> offsetAt: utcSeconds [

	^ offset
]

{ #category : 'printing' }
MFFixedTimeZone >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: offset
]
