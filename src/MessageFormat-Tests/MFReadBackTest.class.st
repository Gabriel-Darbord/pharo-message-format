"
I write random numbers in random languages with random settings, and read each text back. The answer must be the number after its rounding, exactly.

The cases are the same in each run. Change the seed in `setUp` to get other ones.
"
Class {
	#name : 'MFReadBackTest',
	#superclass : 'MFTestCase',
	#instVars : [
		'random',
		'names',
		'failures'
	],
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
MFReadBackTest >> anyNumber [
	"From very small to very large, with up to six fraction digits."

	| magnitude |
	magnitude := (random nextInteger: (10 raisedTo: (random nextInteger: 18))) - 1 / (10 raisedTo: (random nextInteger: 7) - 1).
	^ self perhaps
		  ifTrue: [ magnitude negated ]
		  ifFalse: [ magnitude ]
]

{ #category : 'private' }
MFReadBackTest >> assertNoFailures [

	self assert: failures isEmpty description: [ String lf join: (failures first: (30 min: failures size)) ]
]

{ #category : 'private' }
MFReadBackTest >> compact: aFormat [

	^ aFormat
		  compact: (self one: #( 'short' 'long' ));
		  yourself
]

{ #category : 'accessing' }
MFReadBackTest >> defaultTimeLimit [
	"The first number in a language reads the names of its currencies or units."

	^ 2 minutes
]

{ #category : 'private' }
MFReadBackTest >> format: aClass [
	"In a random language, with random settings."

	| format |
	format := aClass locale: (self locale: (self one: names)).
	self perhaps ifTrue: [ format numberingSystem: (self one: (self data supplementalAt: 'digits') keys sorted) ].
	self perhaps ifTrue: [ format signDisplay: (self one: #( #always #exceptZero #negative )) ].
	self perhaps ifTrue: [ format grouping: (self one: #( #always #min2 #never )) ].
	self perhaps ifTrue: [ format minimumIntegerDigits: (random nextInteger: 7) ].
	self perhaps ifTrue: [ format maximumFractionDigits: (random nextInteger: 7) - 1 ].
	^ format
]

{ #category : 'private' }
MFReadBackTest >> hasTwoMeanings: aFormat [
	"The short words of Bengali in CLDR are the same for ten million and for a hundred thousand million."

	^ aFormat compactPatterns isNotNil and: [ aFormat locale id language = 'bn' ]
]

{ #category : 'private' }
MFReadBackTest >> isLost: aNumber in: aFormattedNumber by: aFormat [
	"Whether the word of a unit hides the number and stands for another one. In Hebrew the category of `one kilometer` has also 0.5, and no word says that a number is negative."

	| category |
	category := aFormat categoryOf: aFormattedNumber number.
	^ (aFormat wrapperHidesNumber: category) and: [ (aFormat locale cardinalRules onlyIntegerIn: category) ~= aNumber ]
]

{ #category : 'private' }
MFReadBackTest >> numberIn: aFormattedNumber scale: aScale [
	"What the text says: the digits that were kept, the power of ten and the sign."

	| number |
	number := aFormattedNumber number value * (10 raisedTo: aFormattedNumber number exponent) / aScale.
	^ aFormattedNumber number isNegative
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'private' }
MFReadBackTest >> one: aCollection [

	^ aCollection atRandom: random
]

{ #category : 'private' }
MFReadBackTest >> perhaps [

	^ (random nextInteger: 2) = 1
]

{ #category : 'private' }
MFReadBackTest >> readBack: aFormat [

	self readBack: aFormat scale: 1
]

{ #category : 'private' }
MFReadBackTest >> readBack: aFormat scale: aScale [
	"Write a number and read it."

	| written expected actual |
	written := aFormat formatDecimal: (MFDecimal from: self anyNumber).
	expected := self numberIn: written scale: aScale.
	(self isLost: expected in: written by: aFormat) ifTrue: [ ^ self ].
	actual := aFormat read: written text ifError: [ :error |
			          (error kind = #ambiguous and: [ self hasTwoMeanings: aFormat ])
				          ifTrue: [ expected ]
				          ifFalse: [ error description ] ].
	actual = expected ifFalse: [
			failures add: ('{1} {2}: {3} instead of {4}' format: {
						 aFormat.
						 written text printString.
						 actual.
						 expected }) ]
]

{ #category : 'running' }
MFReadBackTest >> setUp [

	super setUp.
	random := Random seed: 142.
	names := self data availableNames.
	failures := OrderedCollection new
]

{ #category : 'tests' }
MFReadBackTest >> testAmounts [
	"Without a currency given before. A code has one meaning. A symbol or a name can have several, and is then an error, but never another currency."

	3000 timesRepeat: [
			| format display code text amount |
			format := self format: MFCurrencyFormat.
			display := self one: #( #symbol #narrowSymbol #code #name ).
			format display: display.
			code := self one: (format locale sectionAt: 'currencies') keys sorted.
			text := format copy
				        currency: code;
				        format: 5.
			amount := [ (format readAmount: text) currency ]
				          on: MFReadError
				          do: [ :error |
						          (error kind = #ambiguous and: [ display ~= #code ])
							          ifTrue: [ code ]
							          ifFalse: [ error description ] ].
			amount = code ifFalse: [
					failures add: ('{1} {2}: {3} instead of {4}' format: {
								 format.
								 text printString.
								 amount.
								 code }) ] ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testCompactCurrencies [

	3000 timesRepeat: [
			| format |
			format := self compact: (self format: MFCurrencyFormat).
			format
				currency: (self one: (format locale sectionAt: 'currencies') keys sorted);
				display: (self one: #( #symbol #narrowSymbol #code #name #never )).
			self readBack: format ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testCompactNumbers [

	3000 timesRepeat: [ self readBack: (self compact: (self format: MFNumberFormat)) ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testCompactPercents [

	2000 timesRepeat: [ self readBack: (self compact: (self format: MFPercentFormat)) scale: 100 ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testCurrencies [
	"With the currency known."

	3000 timesRepeat: [
			| format |
			format := self format: MFCurrencyFormat.
			format
				currency: (self one: (format locale sectionAt: 'currencies') keys sorted);
				display: (self one: #( #symbol #narrowSymbol #code #name #never ));
				isAccounting: self perhaps.
			self readBack: format ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testMeasures [
	"Without a unit given before. A text can have two meanings, and is then an error, but never another unit."

	| table |
	table := MFUnitTable on: self data.
	3000 timesRepeat: [
			| format unit text read |
			format := self format: MFUnitFormat.
			format display: (self one: #( 'narrow' 'short' 'long' )).
			unit := self one: self unitNames.
			text := format copy
				        unit: unit;
				        format: 5.
			read := [ (format readMeasure: text) unit ]
				        on: MFReadError
				        do: [ :error |
						        error kind = #ambiguous
							        ifTrue: [ unit ]
							        ifFalse: [ error description ] ].
			(table writtenNameFor: read) = (table writtenNameFor: unit) ifFalse: [
					failures add: ('{1} {2}: {3} instead of {4}' format: {
								 format.
								 text printString.
								 read.
								 unit }) ] ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testNumbers [

	3000 timesRepeat: [ self readBack: (self format: MFNumberFormat) ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testPercents [

	2000 timesRepeat: [ self readBack: (self format: MFPercentFormat) scale: 100 ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testScientific [

	2000 timesRepeat: [
			| format |
			format := self format: MFNumberFormat.
			format notation: (MFScientificNotation new
					 interval: (self one: #( 1 3 ));
					 exponentSign: (self one: #( #auto #always ));
					 yourself).
			self readBack: format ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testUnits [
	"With the unit known."

	3000 timesRepeat: [ self readBack: self unitFormat ].
	self assertNoFailures
]

{ #category : 'private' }
MFReadBackTest >> unitFormat [
	"For any unit that has a name, and some that have none of their own."

	| format |
	format := self format: MFUnitFormat.
	self perhaps ifTrue: [ self compact: format ].
	^ format
		  display: (self one: #( 'narrow' 'short' 'long' ));
		  unit: (self one: self unitNames , #( 'liter-per-hour' 'gram-per-square-meter' 'mile-per-day' ));
		  yourself
]

{ #category : 'private' }
MFReadBackTest >> unitNames [
	"The ones that English has a name for. Not the decade: traditional Chinese writes five of them as `50` with the sign for years, and this is read as 50 years."

	^ ((((self locale: 'en') sectionAt: 'units') at: 'long') associations
		   select: [ :each | each value isDictionary and: [ each key ~= 'decade' ] ]
		   thenCollect: [ :each | each key ]) sorted
]
