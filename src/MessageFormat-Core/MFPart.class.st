"
I am a piece of a formatted message, for a program that shows more than a plain string: a number in another colour, or a name as a link. My `type` is #text, #string, #number, #datetime, #fallback, #bidiIsolation, or the type that a function of yours gives.

A number and a date have `parts` of their own, for example #integer, #group and #fraction. `text` is what I add to the string. `id` is the option `u:id` of the message, which names one placeholder.

```
((MessageFormat locale: 'en' source: 'Total: {12.5 :number}') resultFor: Dictionary new) parts last parts
	collect: [ :each | each type ] as: Array
"""""">>> #(#integer #decimal #fraction)""""""
```
"
Class {
	#name : 'MFPart',
	#superclass : 'Object',
	#instVars : [
		'type',
		'value',
		'parts',
		'source',
		'direction',
		'locale',
		'id'
	],
	#category : 'MessageFormat-Core-Results',
	#package : 'MessageFormat-Core',
	#tag : 'Results'
}

{ #category : 'instance creation' }
MFPart class >> fallback: aString [
	"The standard writes the piece of the message in braces."

	^ (self type: #fallback value: '{' , aString , '}')
		  source: aString;
		  yourself
]

{ #category : 'instance creation' }
MFPart class >> type: aSymbol pieces: associations [
	"The associations are a kind and a text, as the formats of numbers and dates answer them."

	^ (self type: aSymbol value: (String streamContents: [ :stream | associations do: [ :each | stream nextPutAll: each value ] ]))
		  parts: (associations collect: [ :each | self type: each key value: each value ] as: Array);
		  yourself
]

{ #category : 'instance creation' }
MFPart class >> type: aSymbol value: aString [

	^ self new
		  type: aSymbol;
		  value: aString;
		  yourself
]

{ #category : 'accessing' }
MFPart >> direction [

	^ direction
]

{ #category : 'accessing' }
MFPart >> direction: aSymbol [

	direction := aSymbol
]

{ #category : 'accessing' }
MFPart >> id [
	"The option `u:id` of the message, or nil."

	^ id
]

{ #category : 'accessing' }
MFPart >> id: aString [

	id := aString
]

{ #category : 'initialization' }
MFPart >> initialize [

	super initialize.
	parts := #(  )
]

{ #category : 'testing' }
MFPart >> isMarkup [

	^ false
]

{ #category : 'accessing' }
MFPart >> locale [
	"The name of the language that wrote me, or nil."

	^ locale
]

{ #category : 'accessing' }
MFPart >> locale: aString [

	locale := aString
]

{ #category : 'accessing' }
MFPart >> parts [
	"The pieces of a number or a date. Empty for all others."

	^ parts
]

{ #category : 'accessing' }
MFPart >> parts: aCollection [

	parts := aCollection
]

{ #category : 'printing' }
MFPart >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: type;
		space;
		print: self text;
		nextPut: $)
]

{ #category : 'accessing' }
MFPart >> source [
	"The piece of the message that has no value, for a part of the type #fallback."

	^ source
]

{ #category : 'accessing' }
MFPart >> source: aString [

	source := aString
]

{ #category : 'accessing' }
MFPart >> text [
	"What I add to the string."

	^ value
]

{ #category : 'accessing' }
MFPart >> type [

	^ type
]

{ #category : 'accessing' }
MFPart >> type: aSymbol [

	type := aSymbol
]

{ #category : 'accessing' }
MFPart >> value [

	^ value
]

{ #category : 'accessing' }
MFPart >> value: aString [

	value := aString
]
