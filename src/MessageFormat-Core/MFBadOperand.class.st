"
A function was given a value that it cannot use, such as `:number` with a word.
"
Class {
	#name : 'MFBadOperand',
	#superclass : 'MFFunctionError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFBadOperand >> type [

	^ #'bad-operand'
]
