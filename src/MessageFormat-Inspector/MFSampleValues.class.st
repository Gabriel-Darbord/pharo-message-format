"
I choose a value for each variable that a program must give to a message. The function of the variable says the kind: `3` for a number, a date and time, and the name of the variable for all others.

```
(MFSampleValues of: (MFParser parse: '{$who} {$n :number}')) at: 'n'
"">>> 3""
```
"
Class {
	#name : 'MFSampleValues',
	#superclass : 'MFNodeVisitor',
	#instVars : [
		'values',
		'declared'
	],
	#category : 'MessageFormat-Inspector-Preview',
	#package : 'MessageFormat-Inspector',
	#tag : 'Preview'
}

{ #category : 'instance creation' }
MFSampleValues class >> of: aMessage [
	"A dictionary, in the order in which the message reads its variables."

	| visitor |
	visitor := self new.
	visitor visit: aMessage.
	^ visitor values
]

{ #category : 'private' }
MFSampleValues >> add: aVariable value: anObject [
	"The first use decides. A variable that the message declares is not for the program to give."

	(declared includes: aVariable name) ifFalse: [ values at: aVariable name ifAbsentPut: [ anObject ] ]
]

{ #category : 'initialization' }
MFSampleValues >> initialize [

	super initialize.
	values := OrderedDictionary new.
	declared := Set new
]

{ #category : 'private' }
MFSampleValues >> sampleFor: aFunctionName [

	(#( 'number' 'integer' 'percent' 'currency' 'unit' 'offset' ) includes: aFunctionName) ifTrue: [ ^ 3 ].
	(#( 'date' 'time' 'datetime' ) includes: aFunctionName) ifTrue: [ ^ '2026-03-04T15:06:07Z' ].
	^ nil
]

{ #category : 'accessing' }
MFSampleValues >> values [

	^ values
]

{ #category : 'visiting' }
MFSampleValues >> visitDeclaration: aDeclaration [

	self visit: aDeclaration expression.
	declared add: aDeclaration variable name
]

{ #category : 'visiting' }
MFSampleValues >> visitExpression: anExpression [

	(anExpression operand isNotNil and: [ anExpression operand isVariable and: [ anExpression function isNotNil ] ]) ifTrue: [
		(self sampleFor: anExpression function name) ifNotNil: [ :sample | self add: anExpression operand value: sample ] ].
	super visitExpression: anExpression
]

{ #category : 'visiting' }
MFSampleValues >> visitVariable: aVariable [

	self add: aVariable value: aVariable name
]
