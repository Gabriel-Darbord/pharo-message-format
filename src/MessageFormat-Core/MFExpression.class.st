"
I am a placeholder such as `{$count :number}`. I have an operand (MFLiteral or MFVariable), a function (MFFunctionReference), or both. Attributes are notes for translators and tools: they never change the text.
"
Class {
	#name : 'MFExpression',
	#superclass : 'MFNode',
	#instVars : [
		'operand',
		'function',
		'attributes'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFExpression class >> operand: anOperand function: aFunctionReference [

	^ self new
		  operand: anOperand;
		  function: aFunctionReference;
		  yourself
]

{ #category : 'visiting' }
MFExpression >> acceptVisitor: aVisitor [

	^ aVisitor visitExpression: self
]

{ #category : 'accessing' }
MFExpression >> attributes [

	^ attributes
]

{ #category : 'accessing' }
MFExpression >> attributes: aCollection [

	attributes := aCollection
]

{ #category : 'accessing' }
MFExpression >> fallbackSource [
	"The piece of me that is written when I have no value, as the standard defines it."

	^ operand ifNil: [ ':' , function name ] ifNotNil: [ operand fallbackSource ]
]

{ #category : 'accessing' }
MFExpression >> function [

	^ function
]

{ #category : 'accessing' }
MFExpression >> function: aNode [

	function := aNode
]

{ #category : 'initialization' }
MFExpression >> initialize [

	super initialize.
	attributes := #(  )
]

{ #category : 'accessing' }
MFExpression >> operand [

	^ operand
]

{ #category : 'accessing' }
MFExpression >> operand: aNode [

	operand := aNode
]
