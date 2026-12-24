"
I walk through a message, node by node. Each method of mine visits the nodes below; a subclass redefines the ones that it needs.
"
Class {
	#name : 'MFNodeVisitor',
	#superclass : 'Object',
	#category : 'MessageFormat-Core-Visitors',
	#package : 'MessageFormat-Core',
	#tag : 'Visitors'
}

{ #category : 'visiting' }
MFNodeVisitor >> visit: aNode [

	^ aNode acceptVisitor: self
]

{ #category : 'visiting' }
MFNodeVisitor >> visitAll: aCollection [

	aCollection do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
MFNodeVisitor >> visitAttribute: anAttribute [

	anAttribute value ifNotNil: [ :value | self visit: value ]
]

{ #category : 'visiting' }
MFNodeVisitor >> visitCatchallKey: aKey [
	"Nothing is below me."
]

{ #category : 'visiting' }
MFNodeVisitor >> visitDeclaration: aDeclaration [

	self visit: aDeclaration variable.
	^ self visit: aDeclaration expression
]

{ #category : 'visiting' }
MFNodeVisitor >> visitExpression: anExpression [

	anExpression operand ifNotNil: [ :operand | self visit: operand ].
	anExpression function ifNotNil: [ :function | self visit: function ].
	self visitAll: anExpression attributes
]

{ #category : 'visiting' }
MFNodeVisitor >> visitFunctionReference: aFunctionReference [

	self visitAll: aFunctionReference options
]

{ #category : 'visiting' }
MFNodeVisitor >> visitInputDeclaration: aDeclaration [

	^ self visitDeclaration: aDeclaration
]

{ #category : 'visiting' }
MFNodeVisitor >> visitLiteral: aLiteral [
	"Nothing is below me."
]

{ #category : 'visiting' }
MFNodeVisitor >> visitLocalDeclaration: aDeclaration [

	^ self visitDeclaration: aDeclaration
]

{ #category : 'visiting' }
MFNodeVisitor >> visitMarkup: aMarkup [

	self
		visitAll: aMarkup options;
		visitAll: aMarkup attributes
]

{ #category : 'visiting' }
MFNodeVisitor >> visitOption: anOption [

	^ self visit: anOption value
]

{ #category : 'visiting' }
MFNodeVisitor >> visitPattern: aPattern [

	self visitAll: aPattern parts
]

{ #category : 'visiting' }
MFNodeVisitor >> visitPatternMessage: aMessage [

	self visitAll: aMessage declarations.
	^ self visit: aMessage pattern
]

{ #category : 'visiting' }
MFNodeVisitor >> visitSelectMessage: aMessage [

	self
		visitAll: aMessage declarations;
		visitAll: aMessage selectors;
		visitAll: aMessage variants
]

{ #category : 'visiting' }
MFNodeVisitor >> visitText: aText [
	"Nothing is below me."
]

{ #category : 'visiting' }
MFNodeVisitor >> visitVariable: aVariable [
	"Nothing is below me."
]

{ #category : 'visiting' }
MFNodeVisitor >> visitVariant: aVariant [

	self visitAll: aVariant keys.
	^ self visit: aVariant pattern
]
