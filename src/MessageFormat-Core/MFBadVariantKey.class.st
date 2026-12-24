"
A key of a variant can never be chosen by its selector, such as the key `horse` for a number.
"
Class {
	#name : 'MFBadVariantKey',
	#superclass : 'MFFunctionError',
	#category : 'MessageFormat-Core-Errors',
	#package : 'MessageFormat-Core',
	#tag : 'Errors'
}

{ #category : 'accessing' }
MFBadVariantKey >> type [

	^ #'bad-variant-key'
]
