"
I am a value written in the message itself, such as `42` or `|two words|`. The bars and backslashes are not part of my value.
"
Class {
	#name : 'MFLiteral',
	#superclass : 'MFNode',
	#instVars : [
		'value'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFLiteral class >> value: aString [

	^ self new
		  value: aString;
		  yourself
]

{ #category : 'visiting' }
MFLiteral >> acceptVisitor: aVisitor [

	^ aVisitor visitLiteral: self
]

{ #category : 'accessing' }
MFLiteral >> fallbackSource [

	^ String streamContents: [ :stream |
			  stream nextPut: $|.
			  value do: [ :each |
					  ('|\' includes: each) ifTrue: [ stream nextPut: $\ ].
					  stream nextPut: each ].
			  stream nextPut: $| ]
]

{ #category : 'testing' }
MFLiteral >> isLiteral [

	^ true
]

{ #category : 'accessing' }
MFLiteral >> value [

	^ value
]

{ #category : 'accessing' }
MFLiteral >> value: aString [

	value := aString
]
