"
I am the value of `:test:function`, which the tests of the standard define in their `README.md`.
"
Class {
	#name : 'MFTestValue',
	#superclass : 'MFValue',
	#instVars : [
		'number',
		'decimalPlaces',
		'failsToFormat',
		'failsToSelect'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'converting' }
MFTestValue >> asNumberValue [

	^ MFNumberValue number: number
]

{ #category : 'converting' }
MFTestValue >> asPart [

	| pieces |
	failsToFormat ifTrue: [ ^ MFBadOption signal: 'The test asks for this error' ].
	pieces := OrderedCollection new.
	number isNegative ifTrue: [ pieces add: #minusSign -> '-' ].
	pieces add: #integer -> number magnitude truncated printString.
	decimalPlaces = 1 ifTrue: [
			pieces
				add: #decimal -> '.';
				add: #fraction -> (number magnitude fractionPart * 10) truncated printString ].
	^ self part: (MFPart type: #test pieces: pieces)
]

{ #category : 'converting' }
MFTestValue >> asTestValue [

	^ self copy
]

{ #category : 'accessing' }
MFTestValue >> decimalPlaces [

	^ decimalPlaces
]

{ #category : 'accessing' }
MFTestValue >> decimalPlaces: anInteger [

	decimalPlaces := anInteger
]

{ #category : 'accessing' }
MFTestValue >> direction [

	^ #ltr
]

{ #category : 'accessing' }
MFTestValue >> failsToFormat: aBoolean [

	failsToFormat := aBoolean
]

{ #category : 'accessing' }
MFTestValue >> failsToSelect: aBoolean [

	failsToSelect := aBoolean
]

{ #category : 'initialization' }
MFTestValue >> initialize [

	super initialize.
	decimalPlaces := 0.
	failsToFormat := false.
	failsToSelect := false
]

{ #category : 'selecting' }
MFTestValue >> is: aKey betterThan: anotherKey [

	^ aKey = '1.0'
]

{ #category : 'testing' }
MFTestValue >> isSelectable [

	^ isSelectable and: [ failsToSelect not ]
]

{ #category : 'selecting' }
MFTestValue >> matches: aKey [

	^ number asNumber = 1 and: [ aKey = '1' or: [ decimalPlaces = 1 and: [ aKey = '1.0' ] ] ]
]

{ #category : 'accessing' }
MFTestValue >> number: aDecimal [

	number := aDecimal
]

{ #category : 'accessing' }
MFTestValue >> optionText [

	^ number plainText
]

{ #category : 'accessing' }
MFTestValue >> unwrap [

	^ number asNumber
]
