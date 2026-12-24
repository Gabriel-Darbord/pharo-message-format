"
I am an option of a function or of markup. My value is a MFLiteral or a MFVariable.
"
Class {
	#name : 'MFOption',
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
MFOption class >> name: aString value: aNode [

	^ self new
		  name: aString;
		  value: aNode;
		  yourself
]

{ #category : 'visiting' }
MFOption >> acceptVisitor: aVisitor [

	^ aVisitor visitOption: self
]

{ #category : 'accessing' }
MFOption >> name [

	^ name
]

{ #category : 'accessing' }
MFOption >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MFOption >> value [

	^ value
]

{ #category : 'accessing' }
MFOption >> value: aNode [

	value := aNode
]
