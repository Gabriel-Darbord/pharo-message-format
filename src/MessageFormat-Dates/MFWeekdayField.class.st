"
I am the day of the week. `c` is the form that stands alone. `e` is the number of the day in the week, which starts on another day in another region.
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
	"`E` comes first: it is the letter of most patterns."

	^ 'Eec'
]

{ #category : 'testing' }
MFWeekdayField >> isNumeric [
	"`e` and `c` alone are the number of the day in the week."

	^ symbol ~= $E and: [ length < 3 ]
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

	^ symbol = $E
		  ifTrue: [ 1 ]
		  ifFalse: [ 3 ]
]

{ #category : 'ranges' }
MFWeekdayField >> stretchedFrom: someLengths to: aSkeleton [
	"The language chose a number, whatever was asked for."

	^ self isNumeric
		  ifTrue: [ self ]
		  ifFalse: [ super stretchedFrom: someLengths to: aSkeleton ]
]

{ #category : 'comparing' }
MFWeekdayField >> symbolDistance [

	^ (self class symbols indexOf: symbol) - 1
]

{ #category : 'adapting' }
MFWeekdayField >> symbolFor: aField hourSymbol: aCharacter [

	^ symbol
]

{ #category : 'writing' }
MFWeekdayField >> textFor: aMoment in: aFormat [

	self isNumeric ifTrue: [ ^ aFormat digits: (aFormat numberOfWeekday: aMoment weekday) width: length ].
	^ aFormat
		  nameAt: {
				  'days'.
				  (symbol = $c
					   ifTrue: [ 'stand-alone' ]
					   ifFalse: [ 'format' ]).
				  self widthName }
		  index: aMoment weekday
]
