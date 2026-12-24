"
I am the minute.
"
Class {
	#name : 'MFMinuteField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFMinuteField class >> appendName [

	^ 'Minute'
]

{ #category : 'accessing' }
MFMinuteField class >> kind [

	^ #minute
]

{ #category : 'accessing' }
MFMinuteField class >> rank [

	^ 13
]

{ #category : 'accessing' }
MFMinuteField class >> symbols [

	^ 'm'
]

{ #category : 'adapting' }
MFMinuteField >> keepsLengthFor: aField in: aSkeletonOrNil [

	^ true
]

{ #category : 'writing' }
MFMinuteField >> textFor: aMoment in: aFormat [

	^ aFormat digits: aMoment minute width: length
]
