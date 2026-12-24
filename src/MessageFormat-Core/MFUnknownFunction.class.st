"
The message names a function that is not registered. See MFFunctionRegistry.
"
Class {
	#name : 'MFUnknownFunction',
	#superclass : 'MFResolutionError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFUnknownFunction >> type [

	^ #'unknown-function'
]
