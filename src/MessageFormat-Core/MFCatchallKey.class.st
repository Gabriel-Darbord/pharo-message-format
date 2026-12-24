"
I am the key `*`, which fits every value.
"
Class {
	#name : 'MFCatchallKey',
	#superclass : 'MFNode',
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
MFCatchallKey >> acceptVisitor: aVisitor [

	^ aVisitor visitCatchallKey: self
]

{ #category : 'testing' }
MFCatchallKey >> isCatchall [

	^ true
]
