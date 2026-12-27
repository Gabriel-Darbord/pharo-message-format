"
I am a value that a language writes: a number, a date, a list or a relative time. So my text runs in the direction of the language, unless the message says another one.
"
Class {
	#name : 'MFLocalizedValue',
	#superclass : 'MFValue',
	#instVars : [
		'context'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'accessing' }
MFLocalizedValue >> direction [

	^ isIsolated
		  ifTrue: [ direction ]
		  ifFalse: [ direction ifNil: [ context localeDirection ] ]
]

{ #category : 'private' }
MFLocalizedValue >> partOf: aSymbol with: associations [
	"The associations are a kind and a text."

	^ self part: ((MFPart type: aSymbol pieces: associations)
			   locale: context locale name;
			   yourself)
]
