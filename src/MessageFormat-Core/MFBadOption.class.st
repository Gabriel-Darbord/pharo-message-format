"
An option of a function has a value that the function does not take, or a needed option is missing.
"
Class {
	#name : 'MFBadOption',
	#superclass : 'MFFunctionError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFBadOption >> type [

	^ #'bad-option'
]
