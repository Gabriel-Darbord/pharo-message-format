"
I test the class that my name starts with.
"
Class {
	#name : 'MFNumberPatternTest',
	#superclass : 'TestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
MFNumberPatternTest >> testApostrophes [

	| pattern |
	pattern := MFNumberPattern from: '0 Mio''.'''.
	self assert: (pattern suffixFor: 0) equals: { (#literal -> ' Mio.') }.
	pattern := MFNumberPattern from: '0 o''''clock'.
	self assert: (pattern suffixFor: 0) equals: { (#literal -> ' o''clock') }
]

{ #category : 'tests' }
MFNumberPatternTest >> testGroups [

	| pattern |
	pattern := MFNumberPattern from: '#,##,##0.###'.
	self assert: pattern primaryGroup equals: 3.
	self assert: pattern secondaryGroup equals: 2.
	self assert: pattern minimumInteger equals: 1.
	self assert: pattern maximumFraction equals: 3
]

{ #category : 'tests' }
MFNumberPatternTest >> testInvalid [

	#( '0;0;0' '0.0.0' ) do: [ :each | self should: [ MFNumberPattern from: each ] raise: MFError ]
]

{ #category : 'tests' }
MFNumberPatternTest >> testNegativePattern [

	| pattern |
	pattern := MFNumberPattern from: '0;(0)'.
	self assert: (pattern prefixFor: -1) equals: { (#literal -> '(') }.
	self assert: (pattern prefixFor: 1) equals: { (#plusSign -> '+') }.
	self assertEmpty: (pattern prefixFor: 0)
]

{ #category : 'tests' }
MFNumberPatternTest >> testPlusTakesThePlaceOfTheMinus [

	| pattern |
	pattern := MFNumberPattern from: '0%;-0%'.
	self assert: (pattern prefixFor: 1) equals: { (#plusSign -> '+') }.
	self assert: (pattern suffixFor: 1) equals: { (#percentSign -> '%') }
]

{ #category : 'tests' }
MFNumberPatternTest >> testSignBeforeThePrefix [

	self assert: ((MFNumberPattern from: '¤0') prefixFor: -1) equals: {
			(#minusSign -> '-').
			(#currency -> '¤') }
]
