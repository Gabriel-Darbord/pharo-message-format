"
I am a list of values, with the options that say how to write it. Each of my elements is a MFValue of its own, so a number is written as the language does it.

A name can run in another direction than the message. So the marks that stand around a value in a message also stand around each element.
"
Class {
	#name : 'MFListValue',
	#superclass : 'MFLocalizedValue',
	#instVars : [
		'elements',
		'settings',
		'function'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFListValue class >> elements: aCollection settings: aDictionary function: aFunction context: aContext [

	^ self new
		  setElements: aCollection
		  settings: aDictionary
		  function: aFunction
		  context: aContext;
		  yourself
]

{ #category : 'converting' }
MFListValue >> asPart [
	"The language chooses its words by the text of an element, so the marks of the direction come after."

	| rest parts |
	rest := elements readStream.
	parts := OrderedCollection new.
	((function formatFor: settings in: context) partsFor: (elements collect: [ :each | each text ])) do: [ :part |
			| mark |
			mark := part key = #element
				        ifTrue: [ context isolationMarkFor: rest next ]
				        ifFalse: [ nil ].
			mark ifNotNil: [ parts add: #bidiIsolation -> mark asString ].
			parts add: part.
			mark ifNotNil: [ parts add: #bidiIsolation -> (Character codePoint: 16r2069) asString ] ].
	^ self partOf: #list with: parts
]

{ #category : 'converting' }
MFListValue >> elementsIn: aContext [

	^ elements
]

{ #category : 'accessing' }
MFListValue >> problems [

	^ elements flatCollect: [ :each | each problems ]
]

{ #category : 'initialization' }
MFListValue >> setElements: aCollection settings: aDictionary function: aFunction context: aContext [

	elements := aCollection.
	settings := aDictionary.
	function := aFunction.
	context := aContext
]

{ #category : 'accessing' }
MFListValue >> settings [

	^ settings
]

{ #category : 'accessing' }
MFListValue >> unwrap [

	^ elements collect: [ :each | each unwrap ]
]
