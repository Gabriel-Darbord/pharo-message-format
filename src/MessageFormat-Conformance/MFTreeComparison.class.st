"
I read random messages and compare my trees and errors with the ones of the npm package `messageformat`. The program `checks/message-trees.mjs` writes the file; `docs/conformance.md` says how to run both.

Two answers are the same when both are a syntax error, or when both are the same tree with the same kinds of data model errors. I also write each message back as text and read it again, which must give the same tree.

The package accepts two things that the grammar of the standard forbids. I count these messages in `explained`, and all other differences are in `differences`.

```
| comparison |
comparison := MFTreeComparison new.
comparison compareLine: '{""source"": ""Hello {$name}!"", ""errors"": [], ""tree"": {""type"": ""message"", ""declarations"": [], ""pattern"": [""Hello "", {""type"": ""expression"", ""arg"": {""type"": ""variable"", ""name"": ""name""}}, ""!""]}}'.
comparison differences size
"""""">>> 0""""""
```
"
Class {
	#name : 'MFTreeComparison',
	#superclass : 'Object',
	#instVars : [
		'counts',
		'differences',
		'explained'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'comparing' }
MFTreeComparison >> compareFile: aFileReference [

	aFileReference readStreamDo: [ :stream | [ stream atEnd ] whileFalse: [ self compareLine: stream nextLine ] ]
]

{ #category : 'comparing' }
MFTreeComparison >> compareLine: aString [

	| case message errors tree |
	case := STONJSON fromString: aString.
	errors := [
		          message := MFParser parse: (case at: 'source').
		          message validationErrors ]
		          on: MFSyntaxError
		          do: [ :error | { error } ].
	errors := (errors collect: [ :each | each type asString ] as: Set) asArray sorted.
	counts add: (self kindOf: errors).
	message ifNotNil: [ tree := self treeOf: message ].
	((self is: errors with: tree sameAs: case) and: [ message isNil or: [ self isRead: message ] ]) ifTrue: [ ^ self ].
	case
		at: 'ourErrors' put: errors;
		at: 'ourTree' put: tree.
	(self explanationOf: case) ifNil: [ differences add: case ] ifNotNil: [ :reason | explained add: reason ]
]

{ #category : 'accessing' }
MFTreeComparison >> counts [
	"How many messages were `valid`, `with a data model error` and `with a syntax error`, a Bag."

	^ counts
]

{ #category : 'accessing' }
MFTreeComparison >> differences [
	"The messages with another answer. Mine is at the keys `ourTree` and `ourErrors`."

	^ differences
]

{ #category : 'accessing' }
MFTreeComparison >> explained [
	"The reasons of the differences that the grammar of the standard explains, a Bag."

	^ explained
]

{ #category : 'private' }
MFTreeComparison >> explanationOf: aCase [
	"The reason why the package accepts what I refuse, or nil."

	| variants |
	(aCase at: 'ourErrors') = #( 'syntax-error' ) ifFalse: [ ^ nil ].
	((aCase at: 'source') includes: Character null) ifTrue: [ ^ 'The package accepts the character U+0000' ].
	variants := (aCase at: 'tree') at: 'variants' ifAbsent: [ #(  ) ].
	(variants anySatisfy: [ :each | (each at: 'keys') isEmpty ]) ifTrue: [ ^ 'The package accepts a variant without a key' ].
	^ (self isSameWithSingleMarks: aCase)
		  ifTrue: [ 'The package accepts several direction marks beside a name' ]
		  ifFalse: [ nil ]
]

{ #category : 'initialization' }
MFTreeComparison >> initialize [

	super initialize.
	counts := Bag new.
	explained := Bag new.
	differences := OrderedCollection new
]

{ #category : 'private' }
MFTreeComparison >> is: errors with: aTree sameAs: aCase [
	"The package stops at the first error and then gives no tree. It takes an option that is there twice for such an error, so a syntax error may follow that it does not see."

	aCase at: 'tree' ifPresent: [ :expected | ^ expected = aTree and: [ (aCase at: 'errors') = errors ] ].
	^ errors = #( 'syntax-error' ) or: [
		  (aCase at: 'errors') = #( 'duplicate-option-name' ) and: [ errors includes: 'duplicate-option-name' ] ]
]

{ #category : 'private' }
MFTreeComparison >> isRead: aMessage [
	"Whether my own text of the message gives the same message."

	^ (self treeOf: (MFParser parse: aMessage asMessageSource)) = (self treeOf: aMessage)
]

{ #category : 'private' }
MFTreeComparison >> isSameWithSingleMarks: aCase [
	"Whether I give the tree of the package once each run of direction marks is cut to one mark."

	| marks source |
	marks := #( 16r061C 16r200E 16r200F 16r2066 16r2067 16r2068 16r2069 ).
	source := String streamContents: [ :stream |
			          (aCase at: 'source') inject: nil into: [ :previous :each |
					          ((marks includes: each codePoint) and: [ previous isNotNil and: [ marks includes: previous codePoint ] ]) ifFalse: [
						          stream nextPut: each ].
					          each ] ].
	^ [ (self treeOf: (MFParser parse: source)) = (aCase at: 'tree') ]
		  on: MFSyntaxError
		  do: [ false ]
]

{ #category : 'private' }
MFTreeComparison >> kindOf: errors [

	errors ifEmpty: [ ^ 'valid' ].
	^ errors = #( 'syntax-error' )
		  ifTrue: [ 'with a syntax error' ]
		  ifFalse: [ 'with a data model error' ]
]

{ #category : 'private' }
MFTreeComparison >> treeOf: aMessage [
	"The data model as JSON gives it back, because the order of its keys says nothing."

	^ STONJSON fromString: (STONJSON toString: aMessage asDataModel)
]
