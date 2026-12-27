"
I am the part of the day. `a` is AM or PM, `b` also knows noon, and `B` says what the language says, such as ""in the afternoon"". Each language has its own hours for these.
"
Class {
	#name : 'MFDayPeriodField',
	#superclass : 'MFDateField',
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'accessing' }
MFDayPeriodField class >> appendName [

	^ ''
]

{ #category : 'accessing' }
MFDayPeriodField class >> kind [

	^ #dayPeriod
]

{ #category : 'accessing' }
MFDayPeriodField class >> rank [

	^ 11
]

{ #category : 'accessing' }
MFDayPeriodField class >> symbols [

	^ 'abB'
]

{ #category : 'testing' }
MFDayPeriodField >> isNumeric [

	^ false
]

{ #category : 'ranges' }
MFDayPeriodField >> rangeSymbol [
	"A skeleton names only the finer parts of the day. `h` alone stands for AM and PM too."

	^ symbol = $B ifTrue: [ symbol ]
]

{ #category : 'ranges' }
MFDayPeriodField >> rangeSymbolFor: aField [

	^ symbol = $a
		  ifTrue: [ aField symbol ]
		  ifFalse: [ symbol ]
]

{ #category : 'comparing' }
MFDayPeriodField >> symbolDistance [
	"`b` is nearer to `a` than to `B`."

	symbol = $a ifTrue: [ ^ 0 ].
	^ symbol = $b
		  ifTrue: [ 1 ]
		  ifFalse: [ 3 ]
]

{ #category : 'writing' }
MFDayPeriodField >> textFor: aMoment in: aFormat [
	"`a` is AM or PM, `b` also knows noon, and `B` the finer parts of the day."

	| periods isExact name |
	periods := aFormat dayPeriods.
	isExact := aFormat showsWholeHour: aMoment.
	name := symbol = $B
		        ifTrue: [ periods nameAt: aMoment hour isExact: isExact ]
		        ifFalse: [ (symbol = $b and: [ isExact and: [ aMoment hour = 12 ] ]) ifTrue: [ 'noon' ] ].
	^ periods textFor: name hour: aMoment hour width: self widthName
]
