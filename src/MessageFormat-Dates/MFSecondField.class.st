"
I am the second.
"
Class {
	#name : 'MFSecondField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFSecondField class >> appendName [

	^ 'Second'
]

{ #category : 'accessing' }
MFSecondField class >> kind [

	^ #second
]

{ #category : 'accessing' }
MFSecondField class >> rank [

	^ 14
]

{ #category : 'accessing' }
MFSecondField class >> symbols [

	^ 's'
]

{ #category : 'adapting' }
MFSecondField >> keepsLengthFor: aField in: aSkeletonOrNil [

	^ true
]

{ #category : 'writing' }
MFSecondField >> textFor: aMoment in: aFormat [

	^ aFormat digits: aMoment second width: length
]
