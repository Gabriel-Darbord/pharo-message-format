"
I test the class that my name starts with. MFUnitConformanceTest compares much more with the tests of CLDR.
"
Class {
	#name : 'MFUnitUsageFormatTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
MFUnitUsageFormatTest >> format: aUnit for: aUsage in: aName [

	^ (MFUnitFormat locale: aName)
		  unit: aUnit;
		  usage: aUsage;
		  yourself
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testDefaultRounding [
	"An integer, or two digits when the integer has one."

	self assert: ((self format: 'meter' for: 'road' in: 'en') format: 123456) equals: '77 mi'.
	self assert: ((self format: 'meter' for: 'road' in: 'en') format: 5000) equals: '3.1 mi'.
	self assert: ((self format: 'meter' for: 'road' in: 'en') format: 1234567) equals: '767 mi'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testDigitsOfTheLanguage [

	self
		assert: ((self format: 'centimeter' for: 'person-height' in: 'fa')
				 display: 'long';
				 format: 170)
		equals: (self unescaped: '\u06F1\u06F7\u06F0 \u0633\u0627\u0646\u062A\u06CC\u200C\u0645\u062A\u0631')
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testDigitsOfTheProgram [

	self
		assert: ((self format: 'meter' for: 'road' in: 'en')
				 maximumFractionDigits: 3;
				 format: 5000)
		equals: '3.107 mi'.
	self
		assert: ((self format: 'meter' for: 'person-height' in: 'en')
				 minimumFractionDigits: 2;
				 format: 1.7)
		equals: '5 ft, 6.929 in'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testInfinity [

	self assert: ((self format: 'inch' for: 'person-height' in: 'en') format: Float infinity) equals: (self unescaped: '\u221E ft').
	self assert: ((self format: 'meter' for: 'road' in: 'en') format: Float nan) equals: 'NaN mi'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testInfinityInAnInverseUnit [
	"Who needs endless liters comes no mile far, and who needs none drives on for ever."

	| fuel |
	fuel := self format: 'liter-per-100-kilometer' for: 'vehicle-fuel' in: 'en'.
	self assert: (fuel format: Float infinity) equals: '0 mpg'.
	self assert: (fuel format: 0) equals: (self unescaped: '\u221E mpg').
	self assert: (fuel format: Float nan) equals: 'NaN mpg'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testInfinityInRanges [
	"The infinite end chooses the unit, first or last."

	| road |
	road := self format: 'kilometer' for: 'road' in: 'en'.
	self assert: (road formatFrom: Float infinity to: 0.001) equals: (self unescaped: '\u221E\u20130.00062 mi').
	self assert: (road formatFrom: 0.001 to: Float infinity) equals: (self unescaped: '0.00062\u2013\u221E mi')
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testIsKnown [
	"The unit of the program needs no name when it is converted."

	self assert: (self format: 'megameter' for: 'road' in: 'en') isKnown.
	self deny: ((MFUnitFormat locale: 'en') unit: 'megameter') isKnown
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testLastUnitIsRoundedOnce [
	"119 seconds in steps of 50 are 160 seconds. The 40 that are left after 2 minutes are no multiple of 50, and stay."

	| seconds inches |
	seconds := (self format: 'second' for: 'media' in: 'en')
		           maximumFractionDigits: 0;
		           roundingIncrement: 50;
		           roundingMode: #ceil.
	inches := (self format: 'inch' for: 'person-height' in: 'en')
		          maximumFractionDigits: 0;
		          roundingIncrement: 5.
	self assert: (seconds format: 119) equals: '2 min, 40 sec'.
	inches roundingMode: #ceil.
	self assert: (inches format: 71) equals: '6 ft, 3 in'.
	inches := (self format: 'inch' for: 'person-height' in: 'en')
		          maximumFractionDigits: 0;
		          roundingIncrement: 5;
		          roundingMode: #floor.
	self assert: (inches format: -71) equals: '-6 ft, 3 in'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testRangeWithoutSign [
	"Both ends look the same, and they are not the same amount."

	| format |
	format := (self format: 'meter' for: 'person-height' in: 'en') signDisplay: #never.
	self assert: (format formatFrom: -1.8 to: 1.8) equals: (self unescaped: '5 ft, 11 in \u2013 5 ft, 11 in').
	self assert: (format formatFrom: 1.8 to: 1.8) equals: '5 ft, 11 in'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testRanges [
	"The larger end chooses the unit."

	self assert: ((self format: 'meter' for: 'road' in: 'en') formatFrom: 500 to: 5000) equals: (self unescaped: '0.31\u20133.1 mi').
	self assert: ((self format: 'meter' for: 'road' in: 'en') formatFrom: 5000 to: 5001) equals: '~3.1 mi'.
	self
		assert: ((self format: 'inch' for: 'person-height' in: 'en') formatFrom: 60 to: 70)
		equals: (self unescaped: '5 ft \u2013 5 ft, 10 in').
	self assert: ((self format: 'inch' for: 'person-height' in: 'en') formatFrom: 60 to: 60) equals: '5 ft'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testRoundingFillsTheLargerUnit [

	self assert: ((self format: 'inch' for: 'person-height' in: 'en') format: 71.99) equals: '6 ft'.
	self
		assert: ((self format: 'inch' for: 'person-height' in: 'en')
				 roundingMode: #floor;
				 format: 71.99)
		equals: '5 ft, 11 in'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testSeveralUnits [

	self
		assert: ((self format: 'centimeter' for: 'person-height' in: 'en-CA')
				 display: 'long';
				 format: 170)
		equals: '5 feet, 6.9 inches'.
	self
		assert: ((self format: 'centimeter' for: 'person-height' in: 'es')
				 display: 'long';
				 format: 170)
		equals: (self unescaped: '1 metro y 70 cent\u00EDmetros')
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testSigns [
	"The first unit has the sign for the whole amount."

	self assert: ((self format: 'inch' for: 'person-height' in: 'en') format: -70) equals: '-5 ft, 10 in'.
	self
		assert: ((self format: 'inch' for: 'person-height' in: 'en')
				 signDisplay: #always;
				 format: 70)
		equals: '+5 ft, 10 in'
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testStepOfRounding [

	self assert: ((self format: 'meter' for: 'road' in: 'fr') format: 777) equals: (self unescaped: '800\u202Fm').
	self assert: ((self format: 'meter' for: 'road' in: 'fr') format: 77) equals: (self unescaped: '80\u202Fm')
]

{ #category : 'tests' }
MFUnitUsageFormatTest >> testZeroIsNotWritten [

	self assert: ((self format: 'foot' for: 'person-height' in: 'en') format: 6) equals: '6 ft'.
	self assert: ((self format: 'month' for: 'person-age' in: 'en') format: 24) equals: '2 yrs'.
	self assert: ((self format: 'meter' for: 'person-height' in: 'en') format: 0) equals: '0 in'
]
