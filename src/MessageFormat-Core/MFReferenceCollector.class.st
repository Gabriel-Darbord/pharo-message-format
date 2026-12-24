"
I collect the variables that a message reads, the functions that it uses, and the names of its markup.
"
Class {
	#name : 'MFReferenceCollector',
	#superclass : 'MFNodeVisitor',
	#instVars : [
		'variables',
		'functions',
		'declared',
		'markups'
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

{ #category : 'instance creation' }
MFReferenceCollector class >> onAll: nodes [

	| collector |
	collector := self new.
	collector visitAll: nodes.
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
	markups := OrderedCollection new.
	declared := Set new
]

{ #category : 'accessing' }
MFReferenceCollector >> markups [

	^ markups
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
MFReferenceCollector >> visitMarkup: aMarkup [

	markups addIfNotPresent: aMarkup name.
	super visitMarkup: aMarkup
]

{ #category : 'visiting' }
MFReferenceCollector >> visitVariable: aVariable [

	(declared includes: aVariable name) ifFalse: [ variables addIfNotPresent: aVariable name ]
]
