"
I write a list as a language does it.

```smalltalk
(MFListFormat locale: 'en') format: #( 'Anna' 'Ben' 'Carla' ).
"">>> 'Anna, Ben, and Carla'""

(MFListFormat locale: 'en')
	type: 'or';
	format: #( 'red' 'blue' ).
"">>> 'red or blue'""

(MFListFormat locale: 'en')
	type: 'unit';
	width: 'narrow';
	format: #( '5′' '3″' ).
"">>> '5′ 3″'""
```

The type is `and`, `or` or `unit`, and the width is `long`, `short` or `narrow`.

The texts between the elements come from CLDR. In a few languages they change with the text that follows: my joiner knows these rules.
"
Class {
	#name : 'MFListFormat',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'type',
		'width',
		'joiner'
	],
	#category : 'MessageFormat-Locales-Lists',
	#package : 'MessageFormat-Locales',
	#tag : 'Lists'
}

{ #category : 'instance creation' }
MFListFormat class >> locale: aNameOrLocale [

	^ self new
		  locale: (aNameOrLocale isString
				   ifTrue: [ MFLocale named: aNameOrLocale ]
				   ifFalse: [ aNameOrLocale ]);
		  yourself
]

{ #category : 'private' }
MFListFormat >> add: anElement with: aTemplate to: parts [
	"In LDML the place {0} is always the start of the pattern, so nothing has to be put before the parts that are there."

	parts addAll: (aTemplate pieces allButFirst collect: [ :each |
				 each isString
					 ifTrue: [ #literal -> (joiner join: each before: anElement) ]
					 ifFalse: [ #element -> anElement ] ])
]

{ #category : 'formatting' }
MFListFormat >> format: aCollection [
	"The elements are strings."

	^ String streamContents: [ :stream | (self partsFor: aCollection) do: [ :each | stream nextPutAll: each value ] ]
]

{ #category : 'initialization' }
MFListFormat >> initialize [

	super initialize.
	type := 'and'.
	width := 'long'
]

{ #category : 'accessing' }
MFListFormat >> locale: aLocale [
	"An older name of a language, such as `iw` for `he`, has the same rules."

	locale := aLocale.
	joiner := MFListJoiner for: aLocale fullId language
]

{ #category : 'formatting' }
MFListFormat >> partsFor: aCollection [
	"The parts of the text: `#element` for each string of the collection, in its order, and `#literal` for what stands around them."

	| parts |
	parts := OrderedCollection new.
	aCollection size < 2 ifTrue: [
			^ parts
				  addAll: (aCollection collect: [ :each | #element -> each ] as: OrderedCollection);
				  yourself ].
	aCollection doWithIndex: [ :each :index |
			index = 1
				ifTrue: [ parts add: #element -> each ]
				ifFalse: [ self add: each with: (self templateAt: index of: aCollection size) to: parts ] ].
	^ parts
]

{ #category : 'private' }
MFListFormat >> patternAt: aString [
	"The string is `2` for a list of two, and `start`, `middle` or `end` for the places of a longer one."

	| types |
	types := locale sectionAt: 'lists'.
	^ ((types at: type ifAbsent: [ MFError signal: ('There is no list of the type `{1}`' format: { type }) ])
		   at: width
		   ifAbsent: [ MFError signal: ('There is no list of the width `{1}`' format: { width }) ]) at: aString
]

{ #category : 'printing' }
MFListFormat >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: locale name;
		nextPut: $)
]

{ #category : 'private' }
MFListFormat >> templateAt: anInteger of: aSize [
	"The template that adds an element, and that has the elements before it in its first place."

	| key pattern |
	key := 'middle'.
	anInteger = 2 ifTrue: [ key := 'start' ].
	anInteger = aSize ifTrue: [ key := 'end' ].
	aSize = 2 ifTrue: [ key := '2' ].
	pattern := self patternAt: key.
	^ locale
		  at: {
				  #template.
				  pattern }
		  ifAbsentPut: [ MFTemplate from: pattern ]
]

{ #category : 'accessing' }
MFListFormat >> type: aString [
	"`and`, `or` or `unit`."

	type := aString
]

{ #category : 'accessing' }
MFListFormat >> width: aString [
	"`long`, `short` or `narrow`."

	width := aString
]
