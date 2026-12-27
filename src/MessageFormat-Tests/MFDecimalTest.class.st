"
I test the class that my name starts with.
"
Class {
	#name : 'MFDecimalTest',
	#superclass : 'TestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
MFDecimalTest >> testFloatIsItsShortestDecimal [

	self assert: (MFDecimal from: 0.1) magnitude equals: 1 / 10.
	self assert: (MFDecimal from: 1.0e21) magnitude equals: (10 raisedTo: 21)
]

{ #category : 'tests' }
MFDecimalTest >> testNegativeZero [

	self assert: (MFDecimal from: -0.0) isNegative.
	self assert: (MFDecimal readFrom: '-0') isNegative.
	self deny: (MFDecimal from: 0) isNegative
]

{ #category : 'tests' }
MFDecimalTest >> testOrder [

	#( '1' 0 '9.99' 0 '10' 1 '0.1' -1 '0.099' -2 '0' 0 '123456' 5 '1e-7' -7 '9e-7' -7 ) pairsDo: [ :text :order |
		self assert: text -> (MFDecimal readFrom: text) order equals: text -> order ]
]

{ #category : 'tests' }
MFDecimalTest >> testReadLiterals [

	self assert: (MFDecimal readFrom: '-1.50e3') asNumber equals: -1500.
	self assert: (MFDecimal readFrom: '1E-2') asNumber equals: 1 / 100.
	self assert: (MFDecimal readFrom: '0.0') magnitude equals: 0
]

{ #category : 'tests' }
MFDecimalTest >> testRefuseHugeExponents [
	"A translation must not be able to fill the memory."

	self assert: (MFDecimal readFrom: '1e1000') order equals: 1000.
	self assert: (MFDecimal readFrom: '1e1001') isNil.
	self assert: (MFDecimal readFrom: '1e-999999999') isNil
]

{ #category : 'tests' }
MFDecimalTest >> testRefuseOtherText [
	"The standard reads numbers as JSON does."

	#( '' '+1' '01' '.5' '1.' '1e' '1e+' '--1' '1 ' ' 1' '0x1' 'NaN' '1,5' '-' 'e5' ) do: [ :each |
		self assert: each -> (MFDecimal readFrom: each) equals: each -> nil ]
]

{ #category : 'tests' }
MFDecimalTest >> testSameSign [

	| zero negativeZero |
	zero := MFDecimal from: 0.
	negativeZero := MFDecimal readFrom: '-0'.
	self assert: (negativeZero hasSameSignAs: zero).
	self assert: ((MFDecimal from: 3) hasSameSignAs: zero).
	self deny: ((MFDecimal from: 3) hasSameSignAs: negativeZero).
	self deny: ((MFDecimal from: Float infinity) hasSameSignAs: (MFDecimal from: Float infinity negated))
]

{ #category : 'tests' }
MFDecimalTest >> testScaledDecimalIsExact [

	self assert: (MFDecimal from: 0.10s2) magnitude equals: 1 / 10.
	self assert: (MFDecimal from: -12345678901234567890.123s3) magnitude equals: 12345678901234567890123 / 1000
]

{ #category : 'tests' }
MFDecimalTest >> testSpecialNumbers [

	self assert: (MFDecimal from: Float nan) special equals: #nan.
	self assert: (MFDecimal from: Float infinity negated) isNegative.
	self assert: (MFDecimal from: Float infinity) asNumber equals: Float infinity
]
