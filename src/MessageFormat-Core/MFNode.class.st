"
I am a part of a message, as MFParser reads it. I know my place in the source: the positions `start` to `stop`. A node that a program makes itself has no place.

My subclasses follow the data model of the standard. MFNodeVisitor walks through them, `asDataModel` answers me as the dictionaries of the standard, and `asMessageSource` as text.
"
Class {
	#name : 'MFNode',
	#superclass : 'Object',
	#instVars : [
		'start',
		'stop'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
MFNode >> acceptVisitor: aVisitor [

	^ self subclassResponsibility
]

{ #category : 'converting' }
MFNode >> asDataModel [
	"Answer me in the interchange data model of the standard: dictionaries, arrays and strings."

	^ MFDataModelWriter new visit: self
]

{ #category : 'converting' }
MFNode >> asMessageSource [
	"Answer me as source. Reading it gives the same node again."

	^ MFSourceWriter write: self
]

{ #category : 'accessing' }
MFNode >> from: aStart to: aStop [
	"Say where I stand in the source of the message."

	start := aStart.
	stop := aStop
]

{ #category : 'testing' }
MFNode >> isCatchall [
	"Whether I am the key `*`."

	^ false
]

{ #category : 'testing' }
MFNode >> isLiteral [

	^ false
]

{ #category : 'testing' }
MFNode >> isVariable [

	^ false
]

{ #category : 'printing' }
MFNode >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	[ aStream nextPutAll: self asMessageSource ]
		on: Error
		do: [ aStream nextPutAll: 'not complete' ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
MFNode >> start [

	^ start
]

{ #category : 'testing' }
MFNode >> startsLikeDeclaration [
	"Whether a pattern that starts with me is read as `.input` and the like when it stands without `{{`."

	^ false
]

{ #category : 'accessing' }
MFNode >> stop [

	^ stop
]
