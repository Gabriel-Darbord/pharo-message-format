"
I am a text of a pattern, without the backslashes of its source.
"
Class {
	#name : 'MFText',
	#superclass : 'MFNode',
	#instVars : [
		'value'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFText class >> value: aString [

	^ self new
		  value: aString;
		  yourself
]

{ #category : 'visiting' }
MFText >> acceptVisitor: aVisitor [

	^ aVisitor visitText: self
]

{ #category : 'testing' }
MFText >> startsLikeDeclaration [

	^ (value
		   detect: [ :each | ((MFParser isWhitespace: each) or: [ MFParser isDirectionMark: each ]) not ]
		   ifNone: [ nil ]) = $.
]

{ #category : 'accessing' }
MFText >> value [

	^ value
]

{ #category : 'accessing' }
MFText >> value: aString [

	value := aString
]
