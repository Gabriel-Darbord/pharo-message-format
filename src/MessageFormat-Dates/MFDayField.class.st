"
I am the day of the month.
"
Class {
	#name : 'MFDayField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFDayField class >> appendName [

	^ 'Day'
]

{ #category : 'accessing' }
MFDayField class >> kind [

	^ #day
]

{ #category : 'accessing' }
MFDayField class >> rank [

	^ 10
]

{ #category : 'accessing' }
MFDayField class >> symbols [

	^ 'd'
]

{ #category : 'writing' }
MFDayField >> textFor: aMoment in: aFormat [

	^ aFormat digits: aMoment calendarDate day width: length
]
