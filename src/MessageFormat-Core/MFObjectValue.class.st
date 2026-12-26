"
I hold an object that is no text, number or date. A message cannot write it, because its `printString` is for programmers and can show what the reader must not see. A function of yours can take the object and answer a text.
"
Class {
	#name : 'MFObjectValue',
	#superclass : 'MFValue',
	#instVars : [
		'object'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFObjectValue class >> on: anObject [

	^ self new
		  setObject: anObject;
		  yourself
]

{ #category : 'converting' }
MFObjectValue >> asPart [

	^ MFBadOperand signal: 'A message cannot write this object: it is no text, number or date'
]

{ #category : 'converting' }
MFObjectValue >> elementsIn: aContext [

	^ object asMessageElements collect: [ :each | each asMessageValueIn: aContext ]
]

{ #category : 'initialization' }
MFObjectValue >> setObject: anObject [

	object := anObject
]

{ #category : 'accessing' }
MFObjectValue >> unwrap [

	^ object
]
