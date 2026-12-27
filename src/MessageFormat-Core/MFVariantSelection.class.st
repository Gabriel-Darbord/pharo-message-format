"
I choose the variant of a message with `.match`, as the standard says: every key must fit the value of its selector, and among those that fit the first selector decides which variant is better. `*` fits all values and is the weakest key. A value that cannot choose, because of an error, fits only `*`.
"
Class {
	#name : 'MFVariantSelection',
	#superclass : 'Object',
	#instVars : [
		'selectors',
		'formatting'
	],
	#category : 'MessageFormat-Core-Formatting',
	#package : 'MessageFormat-Core',
	#tag : 'Formatting'
}

{ #category : 'selecting' }
MFVariantSelection >> bestOf: variants [
	"There is always one: a message is valid only with a variant that has `*` for all keys."

	| best |
	variants do: [ :each | ((self fits: each) and: [ best isNil or: [ self is: each betterThan: best ] ]) ifTrue: [ best := each ] ].
	^ best
]

{ #category : 'private' }
MFVariantSelection >> fits: aVariant [

	aVariant keys with: selectors do: [ :key :selector | (key isCatchall or: [ self key: key fits: selector ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
MFVariantSelection >> is: aVariant betterThan: anotherVariant [

	aVariant keys withIndexDo: [ :key :index |
			| other |
			other := anotherVariant keys at: index.
			(key isCatchall or: [ other isCatchall ])
				ifTrue: [ key isCatchall = other isCatchall ifFalse: [ ^ other isCatchall ] ]
				ifFalse: [
						(self textOf: key) = (self textOf: other) ifFalse: [
							^ (selectors at: index) is: (self textOf: key) betterThan: (self textOf: other) ] ] ].
	^ false
]

{ #category : 'private' }
MFVariantSelection >> key: aKey fits: aValue [

	aValue isSelectable ifFalse: [ ^ false ].
	^ [ aValue matches: (self textOf: aKey) ]
		  on: Error
		  do: [ :error |
				  formatting report: error asMessageError at: aKey.
				  false ]
]

{ #category : 'initialization' }
MFVariantSelection >> setSelectors: values formatting: aFormatting [

	selectors := values.
	formatting := aFormatting
]

{ #category : 'private' }
MFVariantSelection >> textOf: aKey [

	^ UnicodeNormalizationForm nfc normalize: aKey value
]
