"
A function of a message failed. A function of yours signals one of my subclasses, or me when none fits.

An error of another class that leaves a function of yours becomes one of me, so that the message still gives a text.
"
Class {
	#name : 'MFFunctionError',
	#superclass : 'MFMessageError',
	#instVars : [
		'cause'
	],
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFFunctionError >> cause [
	"The error of another class that left a function of a program, or nil."

	^ cause
]

{ #category : 'accessing' }
MFFunctionError >> cause: anError [

	cause := anError
]

{ #category : 'accessing' }
MFFunctionError >> type [

	^ #'function-error'
]
