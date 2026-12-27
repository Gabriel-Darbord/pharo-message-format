"
I am the name of the time zone. `z` is the short name such as CET, `zzzz` the long one. `O` is the distance from UTC. CLDR also has names such as ""Pacific Time"", with the letter `v`; a message never asks for them, so I write `z` instead.
"
Class {
	#name : 'MFZoneField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFZoneField class >> appendName [

	^ 'Timezone'
]

{ #category : 'accessing' }
MFZoneField class >> kind [

	^ #timeZoneName
]

{ #category : 'accessing' }
MFZoneField class >> rank [

	^ 16
]

{ #category : 'accessing' }
MFZoneField class >> symbols [

	^ 'zZOv'
]

{ #category : 'testing' }
MFZoneField >> isNumeric [

	^ false
]

{ #category : 'ranges' }
MFZoneField >> rangeLength [

	^ length
]

{ #category : 'ranges' }
MFZoneField >> rangeSymbol [

	^ $v
]

{ #category : 'ranges' }
MFZoneField >> rangeSymbolFor: aField [

	^ aField symbol
]

{ #category : 'comparing' }
MFZoneField >> symbolDistance [

	^ #( 0 1 1 2 ) at: (self class symbols indexOf: symbol)
]

{ #category : 'writing' }
MFZoneField >> textFor: aMoment in: aFormat [
	"A moment without a zone has nothing to say. `Z` and `O` are the distance from UTC, `z` and `v` the name."

	| names isLong |
	aMoment isFloating ifTrue: [ ^ '' ].
	names := aFormat zoneNames.
	isLong := length > 3.
	^ ('ZO' includes: symbol)
		  ifTrue: [ names offsetTextFor: aMoment offset isLong: isLong ]
		  ifFalse: [ names nameFor: aMoment isLong: isLong ]
]
