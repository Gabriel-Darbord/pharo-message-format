"
I am a note such as `@translate=no`. My value is a MFLiteral, or nil when only my name is written.
"
Class {
	#name : 'MFAttribute',
	#superclass : 'MFNode',
	#instVars : [
		'name',
		'value'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFAttribute class >> name: aString value: aNode [

	^ self new
		  name: aString;
		  value: aNode;
		  yourself
]

{ #category : 'visiting' }
MFAttribute >> acceptVisitor: aVisitor [

	^ aVisitor visitAttribute: self
]

{ #category : 'accessing' }
MFAttribute >> name [

	^ name
]

{ #category : 'accessing' }
MFAttribute >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MFAttribute >> value [

	^ value
]

{ #category : 'accessing' }
MFAttribute >> value: aNode [

	value := aNode
]
