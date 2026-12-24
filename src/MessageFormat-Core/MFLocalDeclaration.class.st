"
I am `.local $total = {$price :currency currency=EUR}`: a variable that the message makes for itself.
"
Class {
	#name : 'MFLocalDeclaration',
	#superclass : 'MFDeclaration',
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
MFLocalDeclaration >> acceptVisitor: aVisitor [

	^ aVisitor visitLocalDeclaration: self
]

{ #category : 'accessing' }
MFLocalDeclaration >> namesReadBeforeBinding [

	^ (MFReferenceCollector on: expression) variables
]
