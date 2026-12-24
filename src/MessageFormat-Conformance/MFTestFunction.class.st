"
I am `:test:function`, `:test:select` and `:test:format`. The tests of the standard need these three functions, and define them in their `README.md`. The second one cannot write its value, and the third one cannot choose a variant.
"
Class {
	#name : 'MFTestFunction',
	#superclass : 'MFFunction',
	#instVars : [
		'canFormat',
		'canSelect'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFTestFunction >> canFormat: aBoolean [

	canFormat := aBoolean
]

{ #category : 'accessing' }
MFTestFunction >> canSelect: aBoolean [

	canSelect := aBoolean
]

{ #category : 'initialization' }
MFTestFunction >> initialize [

	super initialize.
	canFormat := true.
	canSelect := true
]

{ #category : 'resolving' }
MFTestFunction >> resolve: aCall [

	| value places fails |
	value := aCall operand asTestValue.
	places := aCall textAt: 'decimalPlaces' ifAbsent: [ value decimalPlaces asString ].
	(#( '0' '1' ) includes: places) ifFalse: [ MFBadOption signal: 'decimalPlaces must be 0 or 1' ].
	value decimalPlaces: places asInteger.
	fails := aCall textAt: 'fails' ifAbsent: [ 'never' ].
	(#( 'never' 'select' 'format' 'always' ) includes: fails) ifFalse: [ aCall badOption: 'fails' reason: 'wrong value' ].
	(#( 'format' 'always' ) includes: fails) ifTrue: [ value failsToFormat: true ].
	(#( 'select' 'always' ) includes: fails) ifTrue: [ value failsToSelect: true ].
	canFormat ifFalse: [ value failsToFormat: true ].
	value isSelectable: canSelect.
	^ value
]
