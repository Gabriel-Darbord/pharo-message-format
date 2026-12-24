"
A variant has more or fewer keys than `.match` has selectors.
"
Class {
	#name : 'MFVariantKeyMismatch',
	#superclass : 'MFDataModelError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFVariantKeyMismatch >> type [

	^ #'variant-key-mismatch'
]
