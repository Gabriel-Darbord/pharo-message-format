"
I am a message as a tree of nodes: declarations, then one pattern (MFPatternMessage) or several to choose from (MFSelectMessage). I know nothing of languages and values: MessageFormat formats me.

```
(MFParser parse: '.local $x = {$total :number} {{Total: {$x}}}') externalVariables asArray
"">>> #('total')""
```
"
Class {
	#name : 'MFMessage',
	#superclass : 'MFNode',
	#instVars : [
		'declarations'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
MFMessage >> declarations [

	^ declarations
]

{ #category : 'accessing' }
MFMessage >> declarations: aCollection [

	declarations := aCollection
]

{ #category : 'accessing' }
MFMessage >> externalVariables [
	"The names of the values that a program must give."

	^ (MFReferenceCollector on: self) variables
]

{ #category : 'accessing' }
MFMessage >> functionNames [
	"The names of the functions that I use."

	^ (MFReferenceCollector on: self) functions
]

{ #category : 'accessing' }
MFMessage >> functionOf: aVariable [
	"The MFFunctionReference that the declarations give to a variable, or nil. A variable declared with another one has its function."

	| declaration operand |
	declaration := declarations detect: [ :each | each variable name = aVariable name ] ifNone: [ ^ nil ].
	declaration expression function ifNotNil: [ :function | ^ function ].
	operand := declaration expression operand.
	^ (operand isVariable and: [ operand name ~= aVariable name ]) ifTrue: [ self functionOf: operand ]
]

{ #category : 'testing' }
MFMessage >> hasSelectors [

	^ false
]

{ #category : 'initialization' }
MFMessage >> initialize [

	super initialize.
	declarations := #(  )
]

{ #category : 'accessing' }
MFMessage >> markupNames [
	"The names of my markup: `link` for `{#link}` and `{/link}`."

	^ (MFReferenceCollector on: self) markups
]

{ #category : 'accessing' }
MFMessage >> patterns [
	"All the patterns that I can write."

	^ self subclassResponsibility
]

{ #category : 'validating' }
MFMessage >> validationErrors [
	"The data model errors of the standard, in the order of the source. Empty for a valid message."

	^ self validationErrorsIn: nil
]

{ #category : 'validating' }
MFMessage >> validationErrorsIn: aSource [
	"The data model errors. aSource is the text that I was read from: the errors show their place in it."

	^ MFValidator new errorsOf: self in: aSource
]
