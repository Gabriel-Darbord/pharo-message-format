"
I compare the numbers with what ICU writes. The files of ICU 78 are for number patterns (`dcfmtest.txt`) and for number skeletons (`numberpermutationtest.txt`), the tables of ICU 79 for decimals and currencies in many languages.

ICU rounds half to even and shows six fraction digits when nothing else is said, so the formats here say it too.
"
Class {
	#name : 'MFNumberConformanceTest',
	#superclass : 'MFConformanceTest',
	#instVars : [
		'formats'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFNumberConformanceTest >> checkCurrencies: aName [
	"`noCurrency` is an amount without its currency. CLDR has a pattern for it, and ICU takes the pattern with a sign and leaves the sign out, so a space or a direction mark can stay behind: `1,20 `. We use the pattern of CLDR, and compare without these characters."

	self rowsOf: 'currency/' , aName do: [ :row |
			| text expected |
			text := ((formats at: (row first: 5) ifAbsentPut: [ self currencyFormatFor: row ]) formatDecimal:
				         (MFDecimal readFrom: row sixth)) text.
			expected := row at: 7.
			row fifth = 'noCurrency' ifTrue: [
					text := self visible: text.
					expected := self visible: expected ].
			self
				compare: text
				with: expected
				for: ('{1} {2}' format: {
							 row first.
							 row fifth })
				in: [ ' ' join: (row first: 6) ] ].
	self assertNoDifferences
]

{ #category : 'private' }
MFNumberConformanceTest >> checkDecimals: aName [

	self rowsOf: 'decimal/' , aName do: [ :row |
			self
				compare:
				((formats at: (row first: 3) ifAbsentPut: [ self decimalFormatFor: row ]) formatDecimal: (MFDecimal readFrom: row fourth))
					text
				with: row fifth
				for: row first
				in: [ ' ' join: (row first: 4) ] ].
	self assertNoDifferences
]

{ #category : 'private' }
MFNumberConformanceTest >> currencyFormatFor: row [

	| format |
	format := MFCurrencyFormat locale: (self locale: (row first copyReplaceAll: '_' with: '-')).
	row third ifNotEmpty: [ :width | format compact: width ].
	^ format
		  currency: row second;
		  isAccounting: row fourth = 'accounting';
		  display: (row fifth = 'noCurrency'
				   ifTrue: [ #never ]
				   ifFalse: [
						   row fifth = 'symbolNarrow'
							   ifTrue: [ #narrowSymbol ]
							   ifFalse: [ row fifth asSymbol ] ]);
		  roundingMode: #halfEven;
		  yourself
]

{ #category : 'private' }
MFNumberConformanceTest >> decimalFormatFor: row [

	| format |
	format := (row second = 'percent'
		           ifTrue: [ MFPercentFormat ]
		           ifFalse: [ MFNumberFormat ]) locale: (self locale: (row first copyReplaceAll: '_' with: '-')).
	row second = 'scientific' ifTrue: [ format notation: MFScientificNotation new ].
	row third ifEmpty: [ format maximumFractionDigits: 6 ] ifNotEmpty: [ :width | format compact: width ].
	^ format
		  roundingMode: #halfEven;
		  yourself
]

{ #category : 'private' }
MFNumberConformanceTest >> explainBurmeseNames [

	self
		explain: 'my name'
		because:
		'CLDR 48 and 49 have the pattern `{1} {0}` in my.xml: first the name. The data files of ICU, curr/my.txt, do not have it, and ICU writes the one of the root, `{0} {1}`.'
]

{ #category : 'private' }
MFNumberConformanceTest >> roundingModes [

	^ Dictionary newFromPairs:
		  #( 'default' #halfEven 'ceiling' #ceil 'floor' #floor 'down' #trunc 'up' #expand 'halfeven' #halfEven 'halfodd' #halfOdd
		     'halfdown' #halfTrunc 'halfup' #halfExpand 'halfceiling' #halfCeil 'halffloor' #halfFloor 'unnecessary' #unnecessary )
]

{ #category : 'private' }
MFNumberConformanceTest >> rowsOf: aName do: aBlock [
	"Each line of a table after its head, as a list of cells."

	| isHead |
	isHead := true.
	(self testData / 'conformance' / 'icu79' / aName) contents linesDo: [ :line |
			(isHead or: [ line isEmpty ]) ifFalse: [ aBlock value: (line splitOn: Character tab) ].
			isHead := false ]
]

{ #category : 'running' }
MFNumberConformanceTest >> setUp [

	super setUp.
	formats := Dictionary new
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencies [

	self
		explain: 'fy noCurrency'
		because:
			'The pattern of CLDR for accountants without a currency is `#,##0.00;#,##0.00-`. ICU uses the one with a currency, which has parentheses.';
		checkCurrencies: 'currencies.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrenciesModernLocales [

	self
		explainBurmeseNames;
		checkCurrencies: 'currencies_modern_locales.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencyCodes [

	self checkCurrencies: 'currencies_code_modern_currencies.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencyCodesExtended [

	self checkCurrencies: 'currencies_code_extended_numbers.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencyNames [

	self
		explainBurmeseNames;
		checkCurrencies: 'currencies_name_modern_currencies.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencyNamesExtended [

	self checkCurrencies: 'currencies_name_extended_numbers.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencyNarrowSymbols [

	self checkCurrencies: 'currencies_narrow_modern_currencies.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencyNarrowSymbolsExtended [

	self checkCurrencies: 'currencies_narrow_extended_numbers.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencySymbols [

	self checkCurrencies: 'currencies_symbol_modern_currencies.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testCurrencySymbolsExtended [

	self checkCurrencies: 'currencies_symbol_extended_numbers.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testDecimals [

	self checkDecimals: 'decimals.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testDecimalsExtended [

	self checkDecimals: 'decimals_extended_numbers.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testDecimalsModern [

	self checkDecimals: 'decimals_modern_locales.tsv'
]

{ #category : 'tests' }
MFNumberConformanceTest >> testPatterns [
	"The input `.01` is no number of MessageFormat, so it gets its zero here."

	| modes |
	modes := self roundingModes.
	(self testData / 'conformance' / 'icu78' / 'dcfmtest.txt') contents linesDo: [ :line |
			(line beginsWith: 'format') ifTrue: [
					| cells quoted |
					cells := line substrings.
					quoted := line substrings: '"'.
					self
						compare: ([
								 ((MFNumberFormat pattern: cells second locale: (self locale: 'en'))
									  roundingMode: (modes at: cells third);
									  formatDecimal: (MFDecimal readFrom: ((quoted second beginsWith: '.')
													    ifTrue: [ '0' , quoted second ]
													    ifFalse: [ quoted second ]))) text ]
								 on: MFError
								 do: [ 'Inexact' ])
						with: (quoted at: 4)
						for: cells second
						in: [ line ] ] ].
	self assertNoDifferences
]

{ #category : 'private' }
MFNumberConformanceTest >> visible: aString [

	^ aString reject: [ :each | #( 16rA0 16r200E 16r200F 16r61C ) includes: each codePoint ]
]
