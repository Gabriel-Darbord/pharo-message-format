"
I am a text of CLDR with places for other texts, such as `{0} and {1}`. I put parts into the places. A part is an association of a kind and a text, and my own text has the kind #literal.

```
((MFTemplate from: '{0} and {1}') fill: { { #element -> 'Anna' }. { #element -> 'Ben' } }) collect: [ :each | each value ] as: Array
"">>> #('Anna' ' and ' 'Ben')""
```
"
Class {
	#name : 'MFTemplate',
	#superclass : 'Object',
	#instVars : [
		'pieces'
	],
	#category : 'MessageFormat-Locales-Templates',
	#package : 'MessageFormat-Locales',
	#tag : 'Templates'
}

{ #category : 'instance creation' }
MFTemplate class >> from: aString [

	^ self new
		  readFrom: aString;
		  yourself
]

{ #category : 'filling' }
MFTemplate >> fill: anArray [
	"The parts of the whole text. The array has the parts for the place {0} first."

	^ self fill: anArray literalKind: #literal
]

{ #category : 'filling' }
MFTemplate >> fill: anArray literalKind: aSymbol [
	"As `fill:`, with another kind for my own text."

	| result |
	result := OrderedCollection new.
	pieces do: [ :each |
			each isString
				ifTrue: [ result add: aSymbol -> each ]
				ifFalse: [ result addAll: (anArray at: each + 1) ] ].
	^ result
]

{ #category : 'accessing' }
MFTemplate >> pieces [
	"My texts, and the numbers of my places, in their order."

	^ pieces
]

{ #category : 'initialization' }
MFTemplate >> readFrom: aString [

	| stream |
	pieces := OrderedCollection new.
	stream := aString readStream.
	[ stream atEnd ] whileFalse: [
			| text |
			text := stream upTo: ${.
			text ifNotEmpty: [ pieces add: text ].
			stream atEnd ifFalse: [ pieces add: (stream upTo: $}) asInteger ] ]
]
