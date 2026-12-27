"
I test the class that my name starts with. MFUnitConformanceTest compares much more with the tests of CLDR.
"
Class {
	#name : 'MFUnitTableTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
MFUnitTableTest >> convert: aNumber from: aName to: anotherName [

	^ (self unit: aName) convert: aNumber to: (self unit: anotherName)
]

{ #category : 'tests' }
MFUnitTableTest >> testBaseUnits [

	| table |
	table := MFUnitTable current.
	self assert: (table baseUnitOf: (self unit: 'mile')) name equals: 'meter'.
	self
		assert: (table baseUnitOf: (self unit: 'ampere-pound-per-foot-square-minute')) name
		equals: 'kilogram-ampere-per-meter-square-second'.
	self assert: (table baseUnitOf: (self unit: 'per-hour')) name equals: 'per-second'.
	self assert: (table baseUnitOf: (self unit: 'pow5-foot')) name equals: 'pow5-meter'.
	self assert: (table baseUnitOf: (self unit: 'meter-per-kilometer')) name equals: 'meter-per-kilometer'
]

{ #category : 'tests' }
MFUnitTableTest >> testFactorsAreExact [

	self assert: (self convert: 1 from: 'mile' to: 'kilometer') equals: 1609344 / 1000000.
	self assert: (self convert: 12 from: 'inch' to: 'foot') equals: 1.
	self assert: (self convert: 1 from: 'gibibyte' to: 'bit') equals: 8 * (2 raisedTo: 30)
]

{ #category : 'tests' }
MFUnitTableTest >> testInverse [
	"The more miles per gallon, the fewer liters for 100 kilometers."

	self
		assert: (self
				 convert: (self convert: 5 from: 'liter-per-100-kilometer' to: 'mile-per-gallon')
				 from: 'mile-per-gallon'
				 to: 'liter-per-100-kilometer')
		equals: 5.
	self assert: (self convert: 0 from: 'liter-per-100-kilometer' to: 'mile-per-gallon') isInfinite.
	self assert: (self convert: Float infinity from: 'liter-per-100-kilometer' to: 'mile-per-gallon') equals: 0
]

{ #category : 'tests' }
MFUnitTableTest >> testMeasure [

	self assert: ((MFMeasure number: 2.5 unit: 'kilometer') asUnit: 'meter') number equals: 2500
]

{ #category : 'tests' }
MFUnitTableTest >> testNamesOfSeveralParts [

	self assert: (self convert: 36 from: 'kilometer-per-hour' to: 'meter-per-second') equals: 10.
	self assert: (self convert: 1 from: 'kilowatt-hour' to: 'megajoule') equals: 18 / 5.
	self assert: (self convert: 1 from: 'pow4-foot' to: 'square-inch-square-foot') equals: 144.
	self assert: (self convert: 500 from: 'part-per-1e6' to: 'percent') equals: 1 / 20
]

{ #category : 'tests' }
MFUnitTableTest >> testOldNames [

	self assert: (self convert: 1 from: 'metric-ton' to: 'kilogram') equals: 1000
]

{ #category : 'tests' }
MFUnitTableTest >> testQuantities [

	self assert: (MFUnitTable current quantityOf: (self unit: 'liter-per-100-kilometer')) equals: 'consumption'.
	self assert: (MFUnitTable current quantityOf: (self unit: 'pound-force-foot')) equals: 'energy'.
	self assert: (MFUnitTable current quantityOf: (self unit: 'candela-per-byte')) isNil
]

{ #category : 'tests' }
MFUnitTableTest >> testRefusals [

	self
		should: [ self convert: 1 from: 'meter' to: 'liter' ]
		raise: MFError
		whoseDescriptionIncludes: 'The unit meter cannot be converted to liter'
		description: 'Units of two quantities'.
	#( 'parrot' 'meter-per' 'square' 'meter--second' '' 'beaufort-per-hour' '0-meter' ) do: [ :each |
			self
				should: [ self unit: each ]
				raise: MFError
				whoseDescriptionIncludes: 'is not known'
				description: each ]
]

{ #category : 'tests' }
MFUnitTableTest >> testTemperatures [
	"The zero of a scale counts for a temperature, and not for a part of a longer name."

	self assert: (self convert: 212 from: 'fahrenheit' to: 'celsius') equals: 100.
	self assert: (self convert: -40 from: 'celsius' to: 'fahrenheit') equals: -40.
	self assert: (self convert: 9 from: 'watt-per-fahrenheit' to: 'watt-per-celsius') equals: 81 / 5
]

{ #category : 'tests' }
MFUnitTableTest >> testUnitsOfOtherQuantities [
	"The base units of a consumption can be reduced to the ones of an area, and becquerel counts per second. They still measure something else."

	#( #( 'liter-per-100-kilometer' 'square-meter' ) #( 'mile-per-gallon' 'square-meter' ) #( 'second' 'becquerel' )
	   #( 'becquerel' 'second' ) #( 'hertz' 'becquerel' ) ) do: [ :each |
			self
				should: [ self convert: 2 from: each first to: each last ]
				raise: MFError
				whoseDescriptionIncludes: 'cannot be converted'
				description: each first ].
	self assert: (self convert: 1 from: 'kilowatt-hour-per-kilometer' to: 'joule-per-meter') equals: 3600
]

{ #category : 'private' }
MFUnitTableTest >> unit: aName [

	^ MFUnitTable current unitNamed: aName
]
