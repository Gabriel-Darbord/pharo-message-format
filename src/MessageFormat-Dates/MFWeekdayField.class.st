"
I am the day of the week. `c` is the form that stands alone.
"
Class {
	#name : 'MFWeekdayField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFWeekdayField class >> appendName [

	^ 'Day-Of-Week'
]

{ #category : 'accessing' }
MFWeekdayField class >> kind [

	^ #weekday
]

{ #category : 'accessing' }
MFWeekdayField class >> rank [

	^ 7
]

{ #category : 'accessing' }
MFWeekdayField class >> symbols [

	^ 'Ec'
]

{ #category : 'testing' }
MFWeekdayField >> isNumeric [
	"`c` alone would be the number of the day in the week. The data of CLDR never asks for it."

	^ symbol = $c and: [ length < 3 ]
]

{ #category : 'ranges' }
MFWeekdayField >> rangeLength [
	"E, EE and EEE are the same."

	^ length > 3
		  ifTrue: [ length ]
		  ifFalse: [ 1 ]
]

{ #category : 'ranges' }
MFWeekdayField >> rangeSymbol [

	^ $E
]

{ #category : 'adapting' }
MFWeekdayField >> requestedLength [
	"E, EE and EEE are the same."

	^ length max: 3
]

{ #category : 'comparing' }
MFWeekdayField >> shortNameLength [

	^ symbol = $c
		  ifTrue: [ 3 ]
		  ifFalse: [ 1 ]
]

{ #category : 'comparing' }
MFWeekdayField >> symbolDistance [

	^ symbol = $c
		  ifTrue: [ 2 ]
		  ifFalse: [ 0 ]
]

{ #category : 'adapting' }
MFWeekdayField >> symbolFor: aField hourSymbol: aCharacter [

	^ symbol
]

{ #category : 'writing' }
MFWeekdayField >> textFor: aMoment in: aFormat [

	^ aFormat
		  nameAt: {
				  'days'.
				  (symbol = $E
					   ifTrue: [ 'format' ]
					   ifFalse: [ 'stand-alone' ]).
				  self widthName }
		  index: aMoment weekday
]
