"
I am the year of the Gregorian calendar in which a year of the Chinese or the Korean calendar starts, `r` in a pattern.
"
Class {
	#name : 'MFRelatedYearField',
	#superclass : 'MFYearField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFRelatedYearField class >> kind [

	^ #relatedYear
]

{ #category : 'accessing' }
MFRelatedYearField class >> symbols [

	^ 'r'
]

{ #category : 'ranges' }
MFRelatedYearField >> rangeSymbol [

	^ symbol
]

{ #category : 'comparing' }
MFRelatedYearField >> symbolDistance [

	^ 3
]

{ #category : 'writing' }
MFRelatedYearField >> textFor: aMoment in: aFormat [

	^ aFormat digits: aMoment calendarDate year width: length
]
