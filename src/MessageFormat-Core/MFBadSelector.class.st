"
A selector has a value that cannot choose a variant, such as a date.
"
Class {
	#name : 'MFBadSelector',
	#superclass : 'MFResolutionError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFBadSelector >> type [

	^ #'bad-selector'
]
