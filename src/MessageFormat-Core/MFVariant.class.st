"
I am one choice of a message with `.match`, such as `one {{One file}}`: a key for each selector, and the pattern to write when they fit.
"
Class {
	#name : 'MFVariant',
	#superclass : 'MFNode',
	#instVars : [
		'keys',
		'pattern'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFVariant class >> keys: aCollection pattern: aPattern [

	^ self new
		  keys: aCollection;
		  pattern: aPattern;
		  yourself
]

{ #category : 'visiting' }
MFVariant >> acceptVisitor: aVisitor [

	^ aVisitor visitVariant: self
]

{ #category : 'testing' }
MFVariant >> isCatchall [
	"Whether all my keys are `*`, so that I fit every value."

	^ keys allSatisfy: [ :each | each isCatchall ]
]

{ #category : 'accessing' }
MFVariant >> keys [

	^ keys
]

{ #category : 'accessing' }
MFVariant >> keys: aCollection [

	keys := aCollection
]

{ #category : 'accessing' }
MFVariant >> pattern [

	^ pattern
]

{ #category : 'accessing' }
MFVariant >> pattern: aNode [

	pattern := aNode
]
