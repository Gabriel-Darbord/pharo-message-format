"
I am the hour. `h` counts from 1 to 12, `K` from 0 to 11, `H` from 0 to 23 and `k` from 1 to 24.
"
Class {
	#name : 'MFHourField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFHourField class >> appendName [

	^ 'Hour'
]

{ #category : 'accessing' }
MFHourField class >> kind [

	^ #hour
]

{ #category : 'accessing' }
MFHourField class >> rank [

	^ 12
]

{ #category : 'accessing' }
MFHourField class >> symbols [

	^ 'hHkK'
]

{ #category : 'testing' }
MFHourField >> isTwelveHours [

	^ 'hK' includes: symbol
]

{ #category : 'adapting' }
MFHourField >> keepsLengthFor: aField in: aSkeletonOrNil [
	"The language decides whether the hour has two digits."

	^ true
]

{ #category : 'ranges' }
MFHourField >> rangeSymbol [

	^ self isTwelveHours
		  ifTrue: [ $h ]
		  ifFalse: [ $H ]
]

{ #category : 'ranges' }
MFHourField >> rangeSymbolFor: aField [

	^ ('Kk' includes: aField symbol)
		  ifTrue: [ aField symbol ]
		  ifFalse: [ symbol ]
]

{ #category : 'comparing' }
MFHourField >> symbolDistance [

	^ #( 0 10 1 11 ) at: (self class symbols indexOf: symbol)
]

{ #category : 'adapting' }
MFHourField >> symbolFor: aField hourSymbol: aCharacter [
	"Japanese says 0:30 in the afternoon, and has K in its patterns. When the language prefers one of the two ways to count 12 or 24 hours, it is the way for both letters."

	aField symbol = aCharacter ifTrue: [ ^ aCharacter ].
	^ (MFDateField symbol: aCharacter length: 1) isTwelveHours = aField isTwelveHours
		  ifTrue: [ aCharacter ]
		  ifFalse: [ symbol ]
]

{ #category : 'writing' }
MFHourField >> textFor: aMoment in: aFormat [

	| hour |
	hour := aMoment hour.
	symbol = $h ifTrue: [ hour := hour - 1 \\ 12 + 1 ].
	symbol = $K ifTrue: [ hour := hour \\ 12 ].
	symbol = $k ifTrue: [ hour := hour - 1 \\ 24 + 1 ].
	^ aFormat digits: hour width: length
]
