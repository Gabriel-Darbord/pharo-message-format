"
A selector names a variable that no declaration gives a function to, so nothing says how to compare it with the keys.
"
Class {
	#name : 'MFMissingSelectorAnnotation',
	#superclass : 'MFDataModelError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFMissingSelectorAnnotation >> type [

	^ #'missing-selector-annotation'
]
