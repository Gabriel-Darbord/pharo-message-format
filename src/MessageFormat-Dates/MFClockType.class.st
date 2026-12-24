"
I am one setting of the clocks of a region: the distance from UTC in seconds, and whether the time zone file marks it as daylight saving time.
"
Class {
	#name : 'MFClockType',
	#superclass : 'Object',
	#instVars : [
		'offset',
		'isMarkedDaylight'
	],
	#category : 'MessageFormat-Dates-Zones',
	#package : 'MessageFormat-Dates',
	#tag : 'Zones'
}

{ #category : 'instance creation' }
MFClockType class >> offset: seconds isMarkedDaylight: aBoolean [

	^ self new
		  setOffset: seconds isMarkedDaylight: aBoolean;
		  yourself
]

{ #category : 'testing' }
MFClockType >> isDaylightNextTo: aCollection [
	"The neighbours are the settings before and after me. Compare with one that has the other mark."

	| other |
	other := aCollection detect: [ :each | each isMarkedDaylight ~= isMarkedDaylight ] ifNone: [ ^ isMarkedDaylight ].
	^ offset > other offset
]

{ #category : 'testing' }
MFClockType >> isMarkedDaylight [

	^ isMarkedDaylight
]

{ #category : 'accessing' }
MFClockType >> offset [

	^ offset
]

{ #category : 'initialization' }
MFClockType >> setOffset: seconds isMarkedDaylight: aBoolean [

	offset := seconds.
	isMarkedDaylight := aBoolean
]
