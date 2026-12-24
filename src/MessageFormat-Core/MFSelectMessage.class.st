"
I am a message with `.match`: my variants each have keys and a pattern, and the values of my selectors choose the variant.
"
Class {
	#name : 'MFSelectMessage',
	#superclass : 'MFMessage',
	#instVars : [
		'selectors',
		'variants'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
MFSelectMessage >> acceptVisitor: aVisitor [

	^ aVisitor visitSelectMessage: self
]

{ #category : 'testing' }
MFSelectMessage >> hasSelectors [

	^ true
]

{ #category : 'initialization' }
MFSelectMessage >> initialize [

	super initialize.
	selectors := #(  ).
	variants := #(  )
]

{ #category : 'accessing' }
MFSelectMessage >> keysOf: aName [
	"The keys that the variants have for a selector, without `*`. Empty when there is no such selector."

	| index |
	index := selectors findFirst: [ :each | each name = aName ].
	index = 0 ifTrue: [ ^ #(  ) ].
	^ (variants
		   collect: [ :each | each keys at: index ]
		   as: OrderedCollection)
		  reject: [ :each | each isCatchall ]
		  thenCollect: [ :each | each value ]
]

{ #category : 'accessing' }
MFSelectMessage >> patterns [

	^ variants collect: [ :each | each pattern ]
]

{ #category : 'accessing' }
MFSelectMessage >> selectors [

	^ selectors
]

{ #category : 'accessing' }
MFSelectMessage >> selectors: aCollection [

	selectors := aCollection
]

{ #category : 'accessing' }
MFSelectMessage >> variants [

	^ variants
]

{ #category : 'accessing' }
MFSelectMessage >> variants: aCollection [

	variants := aCollection
]
