"
I am the name of a year in the cycle of 60 years of the Chinese calendar, `U` in a pattern.
"
Class {
	#name : 'MFCyclicYearField',
	#superclass : 'MFYearField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFCyclicYearField class >> kind [

	^ #yearName
]

{ #category : 'accessing' }
MFCyclicYearField class >> symbols [

	^ 'U'
]

{ #category : 'testing' }
MFCyclicYearField >> isNumeric [

	^ false
]

{ #category : 'ranges' }
MFCyclicYearField >> rangeSymbol [

	^ symbol
]

{ #category : 'writing' }
MFCyclicYearField >> textFor: aMoment in: aFormat [

	^ aFormat
		  nameAt: {
				  'years'.
				  'format'.
				  self widthName }
		  index: aMoment calendarDate yearOfCycle
]
