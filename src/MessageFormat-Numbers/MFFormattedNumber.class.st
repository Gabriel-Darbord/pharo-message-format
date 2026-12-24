"
I am a number that was written: the parts of the text, and the digits that were kept. The plural category of a language depends on these digits.
"
Class {
	#name : 'MFFormattedNumber',
	#superclass : 'Object',
	#instVars : [
		'parts',
		'number'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'instance creation' }
MFFormattedNumber class >> parts: aCollection number: aRoundedNumber [

	^ self new
		  setParts: aCollection number: aRoundedNumber;
		  yourself
]

{ #category : 'accessing' }
MFFormattedNumber >> number [
	"The digits that were kept, or nil for a number that has none, such as infinity."

	^ number
]

{ #category : 'accessing' }
MFFormattedNumber >> parts [
	"Associations of a kind and a text. The kinds have the names of ECMAScript: #integer, #group, #decimal, #fraction, #minusSign, #currency, #literal and so on."

	^ parts
]

{ #category : 'printing' }
MFFormattedNumber >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self text;
		nextPut: $)
]

{ #category : 'initialization' }
MFFormattedNumber >> setParts: aCollection number: aRoundedNumber [

	parts := aCollection.
	number := aRoundedNumber
]

{ #category : 'accessing' }
MFFormattedNumber >> text [

	^ String streamContents: [ :stream | parts do: [ :each | stream nextPutAll: each value ] ]
]
