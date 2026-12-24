"
I am the root of the errors of MessageFormat. Handle me to handle everything that this library signals.

One family is about messages: MFMessageError and its subclasses, which know the place of the mistake. The others are about languages and settings, such as MFMissingData.
"
Class {
	#name : 'MFError',
	#superclass : 'Error',
	#category : 'MessageFormat-Locales-Errors',
	#package : 'MessageFormat-Locales',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFError >> description [
	"My text says all, so the name of my class is not in front of it."

	^ messageText ifNil: [ super description ]
]
