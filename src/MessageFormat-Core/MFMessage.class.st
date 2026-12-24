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
