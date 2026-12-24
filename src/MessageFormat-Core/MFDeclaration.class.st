"
I give a variable the value of an expression for the rest of the message.
"
Class {
	#name : 'MFDeclaration',
	#superclass : 'MFNode',
	#instVars : [
		'variable',
		'expression'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'accessing' }
MFDeclaration >> expression [

	^ expression
]

{ #category : 'accessing' }
MFDeclaration >> expression: aNode [

	expression := aNode
]

{ #category : 'accessing' }
MFDeclaration >> namesReadBeforeBinding [
	"The names of the variables that my expression reads, without the one that I am about."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFDeclaration >> variable [

	^ variable
]

{ #category : 'accessing' }
MFDeclaration >> variable: aNode [

	variable := aNode
]
