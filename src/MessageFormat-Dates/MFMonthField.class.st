"
I am the month, as a number or a name. `L` is the form of the name that stands alone, as in a calendar; `M` is the one inside a date.
"
Class {
	#name : 'MFMonthField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFMonthField class >> appendName [

	^ 'Month'
]

{ #category : 'accessing' }
MFMonthField class >> kind [

	^ #month
]

{ #category : 'accessing' }
MFMonthField class >> rank [

	^ 4
]

{ #category : 'accessing' }
MFMonthField class >> symbols [

	^ 'ML'
]

{ #category : 'testing' }
MFMonthField >> isNumeric [

	^ length < 3
]

{ #category : 'ranges' }
MFMonthField >> rangeLength [

	^ self isNumeric
		  ifTrue: [ 1 ]
		  ifFalse: [ length ]
]

{ #category : 'ranges' }
MFMonthField >> rangeSymbol [

	^ $M
]

{ #category : 'comparing' }
MFMonthField >> shortNameLength [

	^ 3
]

{ #category : 'comparing' }
MFMonthField >> symbolDistance [

	^ symbol = $M
		  ifTrue: [ 0 ]
		  ifFalse: [ 1 ]
]

{ #category : 'adapting' }
MFMonthField >> symbolFor: aField hourSymbol: aCharacter [

	^ symbol
]

{ #category : 'writing' }
MFMonthField >> textFor: aMoment in: aFormat [

	self isNumeric ifTrue: [ ^ aFormat digits: aMoment month width: length ].
	^ aFormat
		  nameAt: {
				  'months'.
				  (symbol = $M
					   ifTrue: [ 'format' ]
					   ifFalse: [ 'stand-alone' ]).
				  self widthName }
		  index: aMoment month
]
