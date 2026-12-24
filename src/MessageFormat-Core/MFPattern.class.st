"
I am what a message writes: texts (MFText), expressions (MFExpression) and markup (MFMarkup), in their order.
"
Class {
	#name : 'MFPattern',
	#superclass : 'MFNode',
	#instVars : [
		'parts'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFPattern class >> parts: aCollection [

	^ self new
		  parts: aCollection;
		  yourself
]

{ #category : 'visiting' }
MFPattern >> acceptVisitor: aVisitor [

	^ aVisitor visitPattern: self
]

{ #category : 'initialization' }
MFPattern >> initialize [

	super initialize.
	parts := #(  )
]

{ #category : 'accessing' }
MFPattern >> parts [

	^ parts
]

{ #category : 'accessing' }
MFPattern >> parts: aCollection [

	parts := aCollection
]
