"
I am the era: AD or BC. I am written only when a year needs it.
"
Class {
	#name : 'MFEraField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFEraField class >> appendName [

	^ 'Era'
]

{ #category : 'accessing' }
MFEraField class >> kind [

	^ #era
]

{ #category : 'accessing' }
MFEraField class >> rank [

	^ 1
]

{ #category : 'accessing' }
MFEraField class >> symbols [

	^ 'G'
]

{ #category : 'testing' }
MFEraField >> isNumeric [

	^ false
]

{ #category : 'ranges' }
MFEraField >> rangeLength [

	^ length
]

{ #category : 'writing' }
MFEraField >> textFor: aMoment in: aFormat [

	^ aFormat nameAt: {
			  'eras'.
			  self widthName } index: (aMoment year > 0
			   ifTrue: [ 2 ]
			   ifFalse: [ 1 ])
]
