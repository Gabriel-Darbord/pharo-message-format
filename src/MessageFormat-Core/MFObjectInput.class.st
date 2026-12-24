"
I let a message read an object, but only what the program lists. Each entry of the list is a selector without arguments, or the name of a variable with the selector or block that gives the value. A translation that names something else gets no value.

```
(MFObjectInput on: 3/4 reading: { #numerator. 'below' -> #denominator }) at: 'below' ifAbsent: [ nil ]
"""""">>> 4""""""
```
"
Class {
	#name : 'MFObjectInput',
	#superclass : 'Object',
	#instVars : [
		'object',
		'readers'
	],
	#category : 'MessageFormat-Core-Formatting',
	#package : 'MessageFormat-Core',
	#tag : 'Formatting'
}

{ #category : 'instance creation' }
MFObjectInput class >> on: anObject reading: aCollection [

	^ self new
		  setObject: anObject readers: aCollection;
		  yourself
]

{ #category : 'converting' }
MFObjectInput >> asMessageInput [

	^ self
]

{ #category : 'accessing' }
MFObjectInput >> at: aName ifAbsent: aBlock [

	^ readers at: aName ifPresent: [ :reader | reader value: object ] ifAbsent: aBlock
]

{ #category : 'accessing' }
MFObjectInput >> keys [

	^ readers keys
]

{ #category : 'initialization' }
MFObjectInput >> setObject: anObject readers: aCollection [
	"A symbol answers `value:` as a block does, by sending itself."

	object := anObject.
	readers := Dictionary new.
	aCollection do: [ :each |
			each isSymbol
				ifTrue: [ readers at: each asString put: each ]
				ifFalse: [ readers at: each key asString put: each value ] ]
]
