"
I am the name of a value, written `$count`. My name does not hold the `$`.
"
Class {
	#name : 'MFVariable',
	#superclass : 'MFNode',
	#instVars : [
		'name'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFVariable class >> name: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'visiting' }
MFVariable >> acceptVisitor: aVisitor [

	^ aVisitor visitVariable: self
]

{ #category : 'accessing' }
MFVariable >> fallbackSource [

	^ '$' , name
]

{ #category : 'testing' }
MFVariable >> isVariable [

	^ true
]

{ #category : 'accessing' }
MFVariable >> name [

	^ name
]

{ #category : 'accessing' }
MFVariable >> name: aString [

	name := aString
]
