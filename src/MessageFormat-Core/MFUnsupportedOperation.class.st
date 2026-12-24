"
The standard allows this option or value, but this library does not do it.
"
Class {
	#name : 'MFUnsupportedOperation',
	#superclass : 'MFFunctionError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFUnsupportedOperation >> type [

	^ #'unsupported-operation'
]
