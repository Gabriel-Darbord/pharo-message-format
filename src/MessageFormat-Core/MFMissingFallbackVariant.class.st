"
No variant has only `*` as keys, so some values would have no text.
"
Class {
	#name : 'MFMissingFallbackVariant',
	#superclass : 'MFDataModelError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFMissingFallbackVariant >> type [

	^ #'missing-fallback-variant'
]
