"
I compare the numbers with `numberpermutationtest.txt` of ICU 78. It puts all settings of ICU together, three at a time, and writes three numbers in Mexican Spanish, Chinese of Taiwan and Bengali. ICU names a setting with a stem, such as `scale/0.5`. I know the stems of this file and turn them into the settings of a format.
"
Class {
	#name : 'MFNumberSkeletonConformanceTest',
	#superclass : 'MFConformanceTest',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFNumberSkeletonConformanceTest >> formatFor: stems locale: aName [
	"The stem `percent` alone does not multiply by 100."

	| format |
	format := (self unitFormatFor: stems) locale: (self locale: aName).
	self setUnitOf: format from: stems.
	format
		scale: 1;
		roundingMode: #halfEven.
	self setPrecisionOf: format from: stems.
	stems do: [ :each | (self settings at: each ifAbsent: [ [ :any |  ] ]) value: format ].
	^ format
]

{ #category : 'private' }
MFNumberSkeletonConformanceTest >> setPrecisionOf: aFormat from: stems [
	"Six fraction digits when no stem says it, except for a currency and a compact number."

	(stems includes: 'precision-integer') ifTrue: [ ^ aFormat maximumFractionDigits: 0 ].
	(stems includes: '@@') ifTrue: [
			^ aFormat
				  minimumSignificantDigits: 2;
				  maximumSignificantDigits: 2 ].
	(stems includes: '.000') ifTrue: [
			^ aFormat
				  minimumFractionDigits: 3;
				  maximumFractionDigits: 3 ].
	(stems includes: '.##/@@@+') ifTrue: [
			^ aFormat
				  minimumFractionDigits: 0;
				  maximumFractionDigits: 2;
				  maximumSignificantDigits: 3;
				  roundingPriority: #morePrecision ].
	(stems includesAny: #( 'compact-short' 'currency/EUR' )) ifFalse: [ aFormat maximumFractionDigits: 6 ]
]

{ #category : 'private' }
MFNumberSkeletonConformanceTest >> setUnitOf: aFormat from: stems [

	| isLong isNarrow |
	isLong := stems includes: 'unit-width-full-name'.
	isNarrow := stems includes: 'unit-width-narrow'.
	(stems includes: 'currency/EUR') ifTrue: [
			^ aFormat
				  currency: 'EUR';
				  isAccounting: (stems includes: 'sign-accounting-except-zero');
				  display: (isLong
						   ifTrue: [ #name ]
						   ifFalse: [
								   isNarrow
									   ifTrue: [ #narrowSymbol ]
									   ifFalse: [ #symbol ] ]) ].
	(self unitOf: stems) ifNotNil: [ :unit |
			aFormat
				unit: unit;
				display: (isLong
						 ifTrue: [ 'long' ]
						 ifFalse: [
								 isNarrow
									 ifTrue: [ 'narrow' ]
									 ifFalse: [ 'short' ] ]) ]
]

{ #category : 'private' }
MFNumberSkeletonConformanceTest >> settings [
	"The stems that change one setting."

	^ Dictionary newFromPairs: {
			  'compact-short'.
			  [ :format | format compact: 'short' ].
			  'scientific/+ee/sign-always'.
			  [ :format |
				  format notation: (MFScientificNotation new
						   minimumExponentDigits: 2;
						   exponentSign: #always;
						   yourself) ].
			  'rounding-mode-floor'.
			  [ :format | format roundingMode: #floor ].
			  'integer-width/##00'.
			  [ :format |
				  format
					  minimumIntegerDigits: 2;
					  maximumIntegerDigits: 4 ].
			  'scale/0.5'.
			  [ :format | format scale: 1 / 2 ].
			  'group-on-aligned'.
			  [ :format | format grouping: #always ].
			  'latin'.
			  [ :format | format numberingSystem: 'latn' ].
			  'sign-accounting-except-zero'.
			  [ :format | format signDisplay: #exceptZero ].
			  'decimal-always'.
			  [ :format | format alwaysShowsDecimal: true ] }
]

{ #category : 'private' }
MFNumberSkeletonConformanceTest >> subjectOf: stems locale: aName [

	^ ((stems includes: 'percent') and: [ (stems includes: 'compact-short') and: [ (stems includesAny: #( 'unit-width-narrow' 'unit-width-full-name' )) not ] ])
		  ifTrue: [ aName , ' short percent' ]
		  ifFalse: [ aName ]
]

{ #category : 'tests' }
MFNumberSkeletonConformanceTest >> testPermutations [
	"A line without a space names the stems, one with two spaces the language, and one with four has a result."

	| stems format numbers index locale |
	self
		explain: 'es-MX short percent'
		because: 'CLDR 48 has the pattern `{0} %` for the short form of the unit `percent` in Spanish of Mexico. CLDR 49 has no space there.'.
	numbers := #( '0' '91827.3645' '-0.22222' ) collect: [ :each | MFDecimal readFrom: each ].
	(self testData / 'conformance' / 'icu78' / 'numberpermutationtest.txt') contents linesDo: [ :line |
			(line isEmpty or: [ line beginsWith: '#' ]) ifFalse: [
					(line beginsWith: '  ')
						ifFalse: [ stems := line substrings: ' ' ]
						ifTrue: [
								(line beginsWith: '    ')
									ifFalse: [
											locale := line trim.
											format := self formatFor: stems locale: locale.
											index := 0 ]
									ifTrue: [
											index := index + 1.
											self
												compare: (format formatDecimal: (numbers at: index)) text
												with: (line allButFirst: 4)
												for: (self subjectOf: stems locale: locale)
												in: [ ' ' join: stems , { index printString } ] ] ] ] ].
	self assertNoDifferences
]

{ #category : 'private' }
MFNumberSkeletonConformanceTest >> unitFormatFor: stems [

	(stems includes: 'currency/EUR') ifTrue: [ ^ MFCurrencyFormat ].
	(self unitOf: stems) ifNotNil: [ ^ MFUnitFormat ].
	^ (stems includes: 'percent')
		  ifTrue: [ MFPercentFormat ]
		  ifFalse: [ MFNumberFormat ]
]

{ #category : 'private' }
MFNumberSkeletonConformanceTest >> unitOf: stems [
	"ICU writes a percentage with the unit `percent` when the number is compact or the name is long."

	(stems includes: 'measure-unit/length-furlong') ifTrue: [ ^ 'furlong' ].
	^ ((stems includes: 'percent') and: [ stems includesAny: #( 'compact-short' 'unit-width-full-name' ) ]) ifTrue: [ 'percent' ]
]
