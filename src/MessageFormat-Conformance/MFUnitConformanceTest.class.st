"
I read the tests that CLDR ships for units: the conversion of each unit to its base unit, and the units that fit a region or a locale. All their numbers are exact, and so are the ones of the library. The files belong to the release that the data come from.
"
Class {
	#name : 'MFUnitConformanceTest',
	#superclass : 'MFConformanceTest',
	#instVars : [
		'table'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'running' }
MFUnitConformanceTest >> checkConversions [

	self linesOf: 'unitsTest.txt' do: [ :fields |
			| unit base expected |
			unit := table unitNamed: fields second.
			base := table unitNamed: fields third.
			fields second = 'beaufort' ifFalse: [
					expected := self valueOf: fields fourth for: 1000.
					self
						compare: (unit convert: 1000 to: base)
						with: expected
						for: fields second
						in: [ fields third ];
						compare: (base convert: expected to: unit)
						with: 1000
						for: fields second
						in: [ 'from ' , fields third ] ] ]
]

{ #category : 'running' }
MFUnitConformanceTest >> compareAmount: aNumber of: aUnitName usage: aUsage locale: aLocaleName with: fields [
	"The fields are the amounts and names of all units that come out. The last amount is there twice in the file of the regions, and the caller removed one."

	| preferences unit preference amounts expected |
	preferences := MFUnitPreferences on: (MFLocale named: aLocaleName).
	unit := table unitNamed: aUnitName.
	preference := preferences preferenceFor: aNumber of: unit usage: aUsage.
	amounts := preference amountsOf: aNumber of: unit.
	expected := OrderedCollection new.
	fields pairsDo: [ :amount :name |
			expected add: {
					(self numberFrom: amount).
					name } ].
	self
		compare: (amounts with: preference units collect: [ :amount :each |
					 {
						 amount.
						 each name } ])
		with: expected asArray
		for: aUsage
		in: [
				'{1} {2} {3}' format: {
						aNumber.
						aUnitName.
						aLocaleName } ]
]

{ #category : 'reading' }
MFUnitConformanceTest >> decimalFrom: aString [

	^ (MFDecimal readFrom: aString trimBoth) asNumber
]

{ #category : 'reading' }
MFUnitConformanceTest >> linesOf: aFileName do: aBlock [
	"Evaluate aBlock with the fields of each line that is not a comment."

	(self testData / 'cldr' / 'units' / aFileName) contents linesDo: [ :line |
			| fields |
			fields := ((line copyUpTo: $#) splitOn: $;) collect: [ :each | each trimBoth ].
			fields size > 1 ifTrue: [ aBlock value: fields ] ]
]

{ #category : 'reading' }
MFUnitConformanceTest >> numberFrom: aString [
	"A number such as `1,000.5` or `1,953,125,000/55306341`."

	| parts |
	parts := (aString copyWithout: $,) splitOn: $/.
	^ parts allButFirst inject: (self decimalFrom: parts first) into: [ :result :each | result / (self decimalFrom: each) ]
]

{ #category : 'running' }
MFUnitConformanceTest >> setUp [

	super setUp.
	table := MFUnitTable current
]

{ #category : 'tests' }
MFUnitConformanceTest >> testBeaufort [
	"The file has one line for it: 1000 is the highest degree."

	| beaufort speed |
	beaufort := table unitNamed: 'beaufort'.
	speed := table unitNamed: 'meter-per-second'.
	self linesOf: 'unitsTest.txt' do: [ :fields |
		fields second = 'beaufort' ifTrue: [ self assert: (beaufort convert: 1000 to: speed) equals: (self numberFrom: fields fifth) ] ].
	0 to: 17 do: [ :each | self assert: (speed convert: (beaufort convert: each to: speed) to: beaufort) equals: each ]
]

{ #category : 'tests' }
MFUnitConformanceTest >> testConversions [

	self checkConversions.
	self assertNoDifferences
]

{ #category : 'tests' }
MFUnitConformanceTest >> testFindsAWrongFactor [
	"A foot of another length is found, with all units that are made from it."

	| data |
	data := (MFLocaleData current supplementalAt: 'unitConversions') veryDeepCopy.
	((data at: 'units') at: 'foot') at: 'factor' put: '3/10'.
	table := MFUnitTable new
		         data: data;
		         yourself.
	self checkConversions.
	self assertCollection: (differences collect: [ :each | each copyUpTo: Character space ]) includesAll: #( 'foot' )
]

{ #category : 'tests' }
MFUnitConformanceTest >> testPreferencesOfLocales [

	self linesOf: 'unitLocalePreferencesTest.txt' do: [ :fields |
			self
				compareAmount: (self numberFrom: fields second)
				of: fields first
				usage: fields third
				locale: fields fourth
				with: {
						(fields at: 6).
						fields fifth } ].
	self assertNoDifferences
]

{ #category : 'tests' }
MFUnitConformanceTest >> testPreferencesOfRegions [

	self linesOf: 'unitPreferencesTest.txt' do: [ :fields |
			| result |
			result := fields allButFirst: 6.
			self
				compareAmount: (self numberFrom: fields fourth)
				of: (fields at: 6)
				usage: fields second
				locale: 'en-' , fields third
				with: (result allButLast: 2) , { result last } ].
	self assertNoDifferences
]

{ #category : 'tests' }
MFUnitConformanceTest >> testQuantities [

	self linesOf: 'unitsTest.txt' do: [ :fields |
			| quantity |
			quantity := fields first.
			(quantity endsWith: '-inverse') ifTrue: [ quantity := quantity allButLast: '-inverse' size ].
			self
				compare: (table quantityOf: (table unitNamed: fields second))
				with: quantity
				for: fields second
				in: [ 'quantity' ] ].
	self assertNoDifferences
]

{ #category : 'reading' }
MFUnitConformanceTest >> valueOf: aString for: aNumber [
	"The formula of a conversion: `5/9 * x + 2,298.35/9`. The one of the Beaufort scale is not given."

	| sum |
	sum := aString splitOn: ' + '.
	^ (self numberFrom: (sum first copyUpTo: $*)) * aNumber + (sum size > 1
		   ifTrue: [ self numberFrom: sum second ]
		   ifFalse: [ 0 ])
]
