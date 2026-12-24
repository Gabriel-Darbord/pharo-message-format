"
A function of a message failed. A function of yours signals one of my subclasses, or me when none fits.

An error of another class that leaves a function of yours becomes one of me, so that the message still gives a text.
"
Class {
	#name : 'MFFunctionError',
	#superclass : 'MFMessageError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFFunctionError >> type [

	^ #'function-error'
]
