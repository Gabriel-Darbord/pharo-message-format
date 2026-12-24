"
I am an error of the standard, found while a message is read or formatted. I know the source of the message and the place of the mistake: the positions `start` to `stop`, the line and the column.

`type` answers the name that the tests of the standard give to the error, such as `syntax-error`. There is one subclass of mine for each error of the standard.

```
[ MFParser parse: 'Hello {$name' ] on: MFSyntaxError do: [ :error | error column ]
"">>> 13""
```
"
Class {
	#name : 'MFMessageError',
	#superclass : 'MFError',
	#instVars : [
		'source',
		'start',
		'stop'
	],
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'instance creation' }
MFMessageError class >> reason: aString [
	"The error without its place, which whoever formats the message adds."

	^ self new
		  messageText: aString;
		  yourself
]

{ #category : 'instance creation' }
MFMessageError class >> reason: aString at: aNode in: aSource [
	"The error for the place of a node."

	^ self new
		  source: aSource start: aNode start stop: aNode stop;
		  messageText: aString;
		  yourself
]

{ #category : 'converting' }
MFMessageError >> asMessageError [

	^ self
]

{ #category : 'accessing' }
MFMessageError >> column [
	"The column of the mistake in its line, from 1, or nil when the place is not known."

	^ self hasPlace ifTrue: [ start - self startOfLine + 1 ]
]

{ #category : 'accessing' }
MFMessageError >> description [
	"What is wrong, and where. The debugger and the Transcript show this text."

	^ String streamContents: [ :stream |
			  stream nextPutAll: self type.
			  self hasPlace ifTrue: [
					  stream
						  nextPutAll: ' at line ';
						  print: self line;
						  nextPutAll: ', column ';
						  print: self column ].
			  messageText ifNotNil: [
					  stream
						  nextPutAll: ': ';
						  nextPutAll: messageText ] ]
]

{ #category : 'accessing' }
MFMessageError >> excerpt [
	"The line of the mistake, with a mark below it. Empty when the place is not known."

	| from to |
	self hasPlace ifFalse: [ ^ '' ].
	from := self startOfLine.
	to := (start to: source size)
		      detect: [ :index | self isLineEnd: (source at: index) ]
		      ifFound: [ :index | index - 1 ]
		      ifNone: [ source size ].
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: (source copyFrom: from to: to);
				  cr.
			  from to: start - 1 do: [ :index |
					  stream nextPut: ((source at: index) = Character tab
							   ifTrue: [ Character tab ]
							   ifFalse: [ Character space ]) ].
			  stream next: ((stop min: to) - start + 1 max: 1) put: $^ ]
]

{ #category : 'testing' }
MFMessageError >> hasPlace [

	^ source isNotNil and: [ start isNotNil ]
]

{ #category : 'private' }
MFMessageError >> isLineEnd: aCharacter [

	^ aCharacter = Character cr or: [ aCharacter = Character lf ]
]

{ #category : 'accessing' }
MFMessageError >> line [
	"The line of the mistake in the source, from 1, or nil when the place is not known."

	^ self hasPlace ifTrue: [ 1 + ((source first: start - 1) occurrencesOf: Character lf) + self loneReturnsBeforeStart ]
]

{ #category : 'private' }
MFMessageError >> loneReturnsBeforeStart [
	"Pharo ends its lines with a return alone; a return before a line feed is counted with it."

	^ (1 to: start - 1) count: [ :index |
		  (source at: index) = Character cr and: [ (source at: index + 1 ifAbsent: [ nil ]) ~= Character lf ] ]
]

{ #category : 'private' }
MFMessageError >> placeAt: aNode in: aString [
	"Give me a place, unless I know one that is more exact."

	self hasPlace ifTrue: [ ^ self ].
	source := aString.
	start := aNode start.
	stop := aNode stop
]

{ #category : 'accessing' }
MFMessageError >> reason [
	"What is wrong, without the place."

	^ messageText ifNil: [ '' ]
]

{ #category : 'accessing' }
MFMessageError >> source [

	^ source
]

{ #category : 'initialization' }
MFMessageError >> source: aString start: aStart stop: aStop [

	source := aString.
	start := aStart.
	stop := aStop
]

{ #category : 'accessing' }
MFMessageError >> start [

	^ start
]

{ #category : 'private' }
MFMessageError >> startOfLine [

	^ 1 + ((1 to: start - 1) reversed detect: [ :index | self isLineEnd: (source at: index) ] ifNone: [ 0 ])
]

{ #category : 'accessing' }
MFMessageError >> stop [

	^ stop
]

{ #category : 'accessing' }
MFMessageError >> type [
	"The name of this error in the tests of the standard."

	^ self subclassResponsibility
]
