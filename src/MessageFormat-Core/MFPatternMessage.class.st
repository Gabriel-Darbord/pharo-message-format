"
I am a message with one pattern.
"
Class {
	#name : 'MFPatternMessage',
	#superclass : 'MFMessage',
	#instVars : [
		'pattern'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
MFPatternMessage >> acceptVisitor: aVisitor [

	^ aVisitor visitPatternMessage: self
]

{ #category : 'accessing' }
MFPatternMessage >> pattern [

	^ pattern
]

{ #category : 'accessing' }
MFPatternMessage >> pattern: aNode [

	pattern := aNode
]

{ #category : 'accessing' }
MFPatternMessage >> patterns [

	^ { pattern }
]
