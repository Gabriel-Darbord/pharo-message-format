"
I am the year. Two letters are the last two digits.
"
Class {
	#name : 'MFYearField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFYearField class >> appendName [

	^ 'Year'
]

{ #category : 'accessing' }
MFYearField class >> kind [

	^ #year
]

{ #category : 'accessing' }
MFYearField class >> rank [

	^ 2
]

{ #category : 'accessing' }
MFYearField class >> symbols [
	"`Y` is the year of a week. CLDR has it by mistake in a pattern without a week, `Y-MM` of `ksh`. No pattern with a week is read, so it always means the year here."

	^ 'yY'
]

{ #category : 'ranges' }
MFYearField >> rangeLength [

	^ length
]

{ #category : 'ranges' }
MFYearField >> rangeSymbol [

	^ $y
]

{ #category : 'adapting' }
MFYearField >> symbolFor: aField hourSymbol: aCharacter [

	^ symbol
]

{ #category : 'writing' }
MFYearField >> textFor: aMoment in: aFormat [

	| year |
	year := aMoment calendarDate yearOfEra.
	year = 1 ifTrue: [ aFormat nameOfFirstYear ifNotNil: [ :name | ^ name ] ].
	^ aFormat
		  digits: (length = 2
				   ifTrue: [ year \\ 100 ]
				   ifFalse: [ year ])
		  width: length
]
