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
MFUnitUsageFormatTest >> testIsKnown [
	"The unit of the program needs no name when it is converted."

	self assert: (self format: 'megameter' for: 'road' in: 'en') isKnown.
	self deny: ((MFUnitFormat locale: 'en') unit: 'megameter') isKnown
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
