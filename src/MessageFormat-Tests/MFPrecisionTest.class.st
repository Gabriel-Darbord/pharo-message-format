"
I test the class that my name starts with.
"
Class {
	#name : 'MFPrecisionTest',
	#superclass : 'TestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'running' }
MFPrecisionTest >> assert: aPrecision rounds: pairs [

	pairs pairsDo: [ :text :expected |
		self assert: text -> (aPrecision roundDecimal: (MFDecimal readFrom: text)) printString equals: text -> expected ]
]

{ #category : 'tests' }
MFPrecisionTest >> testBothLimits [

	| precision |
	precision := (MFPrecision fraction: 1 to: 2)
		             setSignificant: 1 to: 3;
		             yourself.
	self assert: (precision priority: #morePrecision) rounds: #( '1234.567' '1234.57' '0.012345' '0.0123' ).
	self assert: (precision priority: #lessPrecision) rounds: #( '1234.567' '1230' '0.012345' '0.01' )
]

{ #category : 'tests' }
MFPrecisionTest >> testBothLimitsWithOneMoreDigit [
	"The rounding to three digits makes 1.00 of 0.9998. Two places are left then, and the fraction keeps three."

	| precision |
	precision := (MFPrecision fraction: 3 to: 3)
		             setSignificant: 1 to: 3;
		             yourself.
	self assert: (precision priority: #morePrecision) rounds: #( '0.9998' '1.000' '0.9984' '0.998' '9.946' '9.946' ).
	self assert: (precision priority: #lessPrecision) rounds: #( '0.9998' '1' '9.946' '9.95' )
]

{ #category : 'tests' }
MFPrecisionTest >> testCompact [

	self assert: MFPrecision compact rounds: #( '1.25' '1.3' '12.5' '13' '125.4' '125' '0.0123' '0.012' '1' '1' )
]

{ #category : 'tests' }
MFPrecisionTest >> testExactForOneNumber [
	"All digits stay, and the least numbers of digits still count."

	| precision |
	precision := (MFPrecision fraction: 1 to: 2)
		             increment: 50;
		             yourself.
	self assert: (precision exactFor: 12345 / 1000) printString equals: precision printString.
	self assert: ((precision exactFor: 12345 / 1000) round: 12345 / 1000 negative: false) printString equals: '12.345'.
	self assert: ((precision exactFor: 40) round: 40 negative: false) printString equals: '40.0'.
	self assert: (((MFPrecision significant: 1 to: 1) exactFor: 720) round: 720 negative: false) printString equals: '720'
]

{ #category : 'tests' }
MFPrecisionTest >> testFraction [

	self
		assert: (MFPrecision fraction: 1 to: 3)
		rounds: #( '1' '1.0' '1.2345' '1.235' '1.9999' '2.0' '0.0004' '0.0' '0.0005' '0.001' )
]

{ #category : 'tests' }
MFPrecisionTest >> testIncrement [

	self assert: ((MFPrecision fraction: 2 to: 2) increment: 5) rounds: #( '1.02' '1.00' '1.03' '1.05' '1.075' '1.10' )
]

{ #category : 'tests' }
MFPrecisionTest >> testModeThatRefuses [

	| precision |
	precision := (MFPrecision fraction: 0 to: 1) mode: #unnecessary.
	self assert: precision rounds: #( '1.50' '1.5' ).
	self should: [ precision round: 155 / 100 negative: false ] raise: MFError
]

{ #category : 'tests' }
MFPrecisionTest >> testModes [
	"The values for 1.5, 2.5 and 1.1, and the negative ones."

	#( #ceil #( 2 3 2 1 2 1 ) #floor #( 1 2 1 2 3 2 ) #expand #( 2 3 2 2 3 2 ) #trunc #( 1 2 1 1 2 1 ) #halfCeil #( 2 3 1 1 2 1 )
	   #halfFloor #( 1 2 1 2 3 1 ) #halfExpand #( 2 3 1 2 3 1 ) #halfTrunc #( 1 2 1 1 2 1 ) #halfEven #( 2 2 1 2 2 1 )
	   #halfOdd #( 1 3 1 1 3 1 ) ) pairsDo: [ :mode :expected |
			| precision |
			precision := (MFPrecision fraction: 0 to: 0) mode: mode.
			self
				assert: mode -> ({
						 (3 / 2).
						 (5 / 2).
						 (11 / 10).
						 (-3 / 2).
						 (-5 / 2).
						 (-11 / 10) } collect: [ :each | (precision round: each abs negative: each negative) coefficient ])
				equals: mode -> expected ]
]

{ #category : 'tests' }
MFPrecisionTest >> testSignificant [

	self
		assert: (MFPrecision significant: 2 to: 3)
		rounds: #( '1' '1.0' '1234' '1230' '0.012345' '0.0123' '9.999' '10' '999.9' '1000' '0' '0.0' )
]

{ #category : 'tests' }
MFPrecisionTest >> testStripZeros [

	self assert: ((MFPrecision fraction: 2 to: 2) stripsZeros: true) rounds: #( '1' '1' '1.5' '1.50' '1.001' '1' )
]
