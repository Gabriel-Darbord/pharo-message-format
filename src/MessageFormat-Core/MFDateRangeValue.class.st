"
I am a range of two dates or times in a message, such as `10–12 January`. My moment is the first one, and both are shown in its time zone.
"
Class {
	#name : 'MFDateRangeValue',
	#superclass : 'MFDateValue',
	#instVars : [
		'end'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'accessing' }
MFDateRangeValue >> end [

	^ end
]

{ #category : 'accessing' }
MFDateRangeValue >> end: aDateValue [

	end := aDateValue
]

{ #category : 'converting' }
MFDateRangeValue >> shownParts [

	| first |
	first := self shownMoment.
	^ (options rangeFormatFrom: first to: end moment in: context locale) partsFrom: first to: end moment
]

{ #category : 'accessing' }
MFDateRangeValue >> unwrap [

	^ original ifNil: [ MFRange from: moment asDateOrTime to: end unwrap ]
]
