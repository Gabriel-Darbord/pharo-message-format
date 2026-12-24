"
A variable is declared twice, or declared after it was used.
"
Class {
	#name : 'MFDuplicateDeclaration',
	#superclass : 'MFDataModelError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFDuplicateDeclaration >> type [

	^ #'duplicate-declaration'
]
