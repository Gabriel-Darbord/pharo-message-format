"
I am a block of Pharo code in a class comment or in a page of the documentation. A comment that starts with `>>>` says the value of the code above it, and I compare the two.

```
(MFDocumentExample allIn: MFLocaleId comment place: 'MFLocaleId') first failure
"">>> nil""
```

One block can have more than one value. The code for the second value runs after the code for the first one, with the same variables.
"
Class {
	#name : 'MFDocumentExample',
	#superclass : 'Object',
	#instVars : [
		'place',
		'lines',
		'language'
	],
	#category : 'MessageFormat-Tests-Documentation',
	#package : 'MessageFormat-Tests',
	#tag : 'Documentation'
}

{ #category : 'instance creation' }
MFDocumentExample class >> allIn: aString place: aPlace [
	"The blocks of Pharo code between three back quotes. A block of another language names it, or has no value. aPlace is a name for the reader of a failure."

	| examples current |
	examples := OrderedCollection new.
	aString lines do: [ :line |
			(line beginsWith: '```')
				ifFalse: [ current ifNotNil: [ current addLine: line ] ]
				ifTrue: [
						current := current ifNil: [ self new setPlace: aPlace language: (line allButFirst: 3) ] ifNotNil: [
								           current isCode ifTrue: [ examples add: current ].
								           nil ] ] ].
	^ examples
]

{ #category : 'accessing' }
MFDocumentExample >> addLine: aString [

	lines add: aString
]

{ #category : 'private' }
MFDocumentExample >> assignedNames [
	"The variables that get a value at the start of a line."

	| words |
	words := lines collect: [ :each | each substrings ].
	^ (words select: [ :each | each size > 1 and: [ each second = ':=' ] ] thenCollect: [ :each | each first ]) asSet sorted
]

{ #category : 'checking' }
MFDocumentExample >> failure [
	"What is wrong with me, or nil."

	^ [ self wrongName ifNil: [ self wrongValue ] ]
		  on: Error
		  do: [ :error | self failure: error description ]
]

{ #category : 'private' }
MFDocumentExample >> failure: aString [

	^ '{1}: {2} in{3}' format: {
			  place.
			  aString.
			  (String cr join: { '' } , lines) }
]

{ #category : 'testing' }
MFDocumentExample >> hasValue [

	^ lines anySatisfy: [ :each | self isValue: each ]
]

{ #category : 'testing' }
MFDocumentExample >> isCode [

	^ language = 'smalltalk' or: [ language isEmpty and: [ self hasValue ] ]
]

{ #category : 'testing' }
MFDocumentExample >> isValue: aLine [

	^ aLine trimBoth beginsWith: '">>> '
]

{ #category : 'initialization' }
MFDocumentExample >> setPlace: aString language: aName [

	place := aString.
	language := aName.
	lines := OrderedCollection new
]

{ #category : 'private' }
MFDocumentExample >> sourceUpTo: anInteger [
	"The first lines, with a declaration of the variables as a Playground would add it."

	^ String streamContents: [ :stream |
		  (lines first beginsWith: '|') ifFalse: [
			  stream nextPutAll: '| '.
			  self assignedNames do: [ :each | stream nextPutAll: each; space ].
			  stream nextPutAll: '|'; cr ].
		  (lines first: anInteger) do: [ :each | stream nextPutAll: each; cr ] ]
]

{ #category : 'private' }
MFDocumentExample >> valueIn: aLine [
	"The value that the comment of a line promises."

	^ Smalltalk compiler evaluate: (aLine trimBoth allButFirst: 5) allButLast
]

{ #category : 'checking' }
MFDocumentExample >> wrongName [
	"A name of a class or of a message that the image does not have. This also checks the code that has no value, such as one that opens a window."

	| method |
	method := OpalCompiler new
		          source: 'example ' , (self sourceUpTo: lines size);
		          class: UndefinedObject;
		          compile.
	^ (method ast sendNodes collect: [ :each | each selector ])
		  detect: [ :each | each implementors isEmpty ]
		  ifFound: [ :each | self failure: 'nothing implements ' , each ]
		  ifNone: [ nil ]
]

{ #category : 'checking' }
MFDocumentExample >> wrongValue [

	lines doWithIndex: [ :each :index |
			(self isValue: each) ifTrue: [
					| actual expected |
					actual := Smalltalk compiler evaluate: (self sourceUpTo: index - 1).
					expected := self valueIn: each.
					actual = expected ifFalse: [
							^ self failure: ('{1} instead of {2}' format: {
										   actual printString.
										   expected printString }) ] ] ].
	^ nil
]
