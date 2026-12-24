"
I am `.input {$count :number}`: a value that the program gives, with the function to use for it.
"
Class {
	#name : 'MFInputDeclaration',
	#superclass : 'MFDeclaration',
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
MFInputDeclaration >> acceptVisitor: aVisitor [

	^ aVisitor visitInputDeclaration: self
]

{ #category : 'accessing' }
MFInputDeclaration >> namesReadBeforeBinding [
	"My operand is the variable that I declare: only the options count."

	^ expression function
		  ifNil: [ #(  ) ]
		  ifNotNil: [ :function | (MFReferenceCollector on: function) variables ]
]
