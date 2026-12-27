"
I am one text with the number that ICU reads in it. My subclasses know where the texts come from.

A difference between ICU and this library has a reason only when I can show the habit that makes it. The methods with the pragma `reason:` each know one habit, and the class side says in which order they are tried.
"
Class {
	#name : 'MFReadingCase',
	#superclass : 'Object',
	#instVars : [
		'settings',
		'format'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'testing' }
MFReadingCase class >> isAbstract [

	^ self == MFReadingCase
]

{ #category : 'accessing' }
MFReadingCase class >> reasonSelectors [
	"The first one that fits counts."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFReadingCase class >> reasons [
	"The pragmas of the methods that know a reason."

	^ self reasonSelectors collect: [ :selector | self >> selector pragmaAt: #reason: ]
]

{ #category : 'accessing' }
MFReadingCase >> actual [
	"What this library reads."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFReadingCase >> expected [
	"What ICU reads."

	^ self subclassResponsibility
]

{ #category : 'explaining' }
MFReadingCase >> explanation [
	"The reason why ICU has another answer, or nil."

	self class reasons do: [ :pragma | (self perform: pragma methodSelector) ifTrue: [ ^ pragma argumentAt: 1 ] ].
	^ nil
]

{ #category : 'accessing' }
MFReadingCase >> format [

	^ format
]

{ #category : 'testing' }
MFReadingCase >> isAmount [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFReadingCase >> text [

	^ self subclassResponsibility
]
