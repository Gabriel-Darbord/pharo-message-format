"
The program gave no value for a variable of the message.
"
Class {
	#name : 'MFUnresolvedVariable',
	#superclass : 'MFResolutionError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFUnresolvedVariable >> type [

	^ #'unresolved-variable'
]
