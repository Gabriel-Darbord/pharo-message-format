"
I write a message back as source. The spaces of the first source are not kept, but reading my text gives the same message again.

```
(MFParser parse: '.input {  $n   :number  } {{ {$n} }}') asMessageSource lines first
"">>> '.input {$n :number}'""
```
"
Class {
	#name : 'MFSourceWriter',
	#superclass : 'MFNodeVisitor',
	#instVars : [
		'stream'
	],
	#category : 'MessageFormat-Core-Visitors',
	#package : 'MessageFormat-Core',
	#tag : 'Visitors'
}

{ #category : 'writing' }
MFSourceWriter class >> write: aNode [

	^ String streamContents: [ :stream |
		  self new
			  stream: stream;
			  visit: aNode ]
]

{ #category : 'private' }
MFSourceWriter >> isSimple: aPattern [
	"Whether a pattern can stand alone, without `{{` and `}}`. A first `.` would start a declaration."

	^ (aPattern parts anySatisfy: [ :each | each startsLikeDeclaration ]) not
]

{ #category : 'accessing' }
MFSourceWriter >> stream: aStream [

	stream := aStream
]

{ #category : 'visiting' }
MFSourceWriter >> visitAttribute: anAttribute [

	stream
		space;
		nextPut: $@.
	self writeName: anAttribute name.
	anAttribute value ifNotNil: [ :value |
		stream nextPut: $=.
		self visit: value ]
]

{ #category : 'visiting' }
MFSourceWriter >> visitCatchallKey: aKey [

	stream nextPut: $*
]

{ #category : 'visiting' }
MFSourceWriter >> visitExpression: anExpression [

	stream nextPut: ${.
	anExpression operand ifNotNil: [ :operand | self visit: operand ].
	anExpression function ifNotNil: [ :function |
		anExpression operand ifNotNil: [ stream space ].
		self visit: function ].
	self visitAll: anExpression attributes.
	stream nextPut: $}
]

{ #category : 'visiting' }
MFSourceWriter >> visitFunctionReference: aFunctionReference [

	stream nextPut: $:.
	self writeName: aFunctionReference name.
	self visitAll: aFunctionReference options
]

{ #category : 'visiting' }
MFSourceWriter >> visitInputDeclaration: aDeclaration [

	stream nextPutAll: '.input '.
	self visit: aDeclaration expression.
	stream lf
]

{ #category : 'visiting' }
MFSourceWriter >> visitLiteral: aLiteral [

	(MFParser isUnquotedLiteral: aLiteral value) ifTrue: [
		^ stream nextPutAll: aLiteral value ].
	stream nextPut: $|.
	self write: aLiteral value escaping: '\|'.
	stream nextPut: $|
]

{ #category : 'visiting' }
MFSourceWriter >> visitLocalDeclaration: aDeclaration [

	stream nextPutAll: '.local '.
	self visit: aDeclaration variable.
	stream nextPutAll: ' = '.
	self visit: aDeclaration expression.
	stream lf
]

{ #category : 'visiting' }
MFSourceWriter >> visitMarkup: aMarkup [

	stream
		nextPut: ${;
		nextPut: (aMarkup isClose
				 ifTrue: [ $/ ]
				 ifFalse: [ $# ]).
	self writeName: aMarkup name.
	self
		visitAll: aMarkup options;
		visitAll: aMarkup attributes.
	aMarkup isStandalone ifTrue: [ stream nextPutAll: ' /' ].
	stream nextPut: $}
]

{ #category : 'visiting' }
MFSourceWriter >> visitOption: anOption [

	stream space.
	self writeName: anOption name.
	stream nextPut: $=.
	self visit: anOption value
]

{ #category : 'visiting' }
MFSourceWriter >> visitPatternMessage: aMessage [

	(aMessage declarations isEmpty and: [ self isSimple: aMessage pattern ]) ifTrue: [
		^ self visit: aMessage pattern ].
	self visitAll: aMessage declarations.
	self writeQuoted: aMessage pattern
]

{ #category : 'visiting' }
MFSourceWriter >> visitSelectMessage: aMessage [

	self visitAll: aMessage declarations.
	stream nextPutAll: '.match'.
	aMessage selectors do: [ :each |
		stream space.
		self visit: each ].
	aMessage variants do: [ :each |
		stream lf.
		self visit: each ]
]

{ #category : 'visiting' }
MFSourceWriter >> visitText: aText [

	self write: aText value escaping: '\{}'
]

{ #category : 'visiting' }
MFSourceWriter >> visitVariable: aVariable [

	stream nextPut: $$.
	self writeName: aVariable name
]

{ #category : 'visiting' }
MFSourceWriter >> visitVariant: aVariant [

	aVariant keys do: [ :each |
		self visit: each.
		stream space ].
	self writeQuoted: aVariant pattern
]

{ #category : 'private' }
MFSourceWriter >> write: aString escaping: specialCharacters [

	aString do: [ :each |
		(specialCharacters includes: each) ifTrue: [ stream nextPut: $\ ].
		stream nextPut: each ]
]

{ #category : 'private' }
MFSourceWriter >> writeName: aString [
	"A name that a program made may hold what the grammar cannot write."

	(MFParser isIdentifier: aString) ifFalse: [
		(MFSyntaxError reason: 'The standard has no way to write the name ' , aString printString) signal ].
	stream nextPutAll: aString
]

{ #category : 'private' }
MFSourceWriter >> writeQuoted: aPattern [

	stream nextPutAll: '{{'.
	self visit: aPattern.
	stream nextPutAll: '}}'
]
