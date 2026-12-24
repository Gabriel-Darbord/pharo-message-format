"
I collect the variables that a message reads and the functions that it uses.
"
Class {
	#name : 'MFReferenceCollector',
	#superclass : 'MFNodeVisitor',
	#instVars : [
		'variables',
		'functions',
		'declared'
	],
	#category : 'MessageFormat-Core-Visitors',
	#package : 'MessageFormat-Core',
	#tag : 'Visitors'
}

{ #category : 'instance creation' }
MFReferenceCollector class >> on: aNode [

	| collector |
	collector := self new.
	collector visit: aNode.
	^ collector
]

{ #category : 'accessing' }
MFReferenceCollector >> functions [

	^ functions
]

{ #category : 'initialization' }
MFReferenceCollector >> initialize [

	super initialize.
	variables := OrderedCollection new.
	functions := OrderedCollection new.
	declared := Set new
]

{ #category : 'accessing' }
MFReferenceCollector >> variables [

	^ variables
]

{ #category : 'visiting' }
MFReferenceCollector >> visitFunctionReference: aFunctionReference [

	functions addIfNotPresent: aFunctionReference name.
	super visitFunctionReference: aFunctionReference
]

{ #category : 'visiting' }
MFReferenceCollector >> visitInputDeclaration: aDeclaration [

	self visit: aDeclaration expression.
	declared add: aDeclaration variable name
]

{ #category : 'visiting' }
MFReferenceCollector >> visitLocalDeclaration: aDeclaration [

	self visit: aDeclaration expression.
	declared add: aDeclaration variable name
]

{ #category : 'visiting' }
MFReferenceCollector >> visitVariable: aVariable [

	(declared includes: aVariable name) ifFalse: [ variables addIfNotPresent: aVariable name ]
]
