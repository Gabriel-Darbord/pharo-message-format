"
The source of a message does not follow the grammar of the standard.
"
Class {
	#name : 'MFSyntaxError',
	#superclass : 'MFMessageError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFSyntaxError >> type [

	^ #'syntax-error'
]
