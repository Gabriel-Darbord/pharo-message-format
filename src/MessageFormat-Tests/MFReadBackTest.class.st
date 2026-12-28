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
MFReadBackTest >> anyUnit [
	"With a name of its own, or put together from two units. Such a pair often has no name."

	| units single |
	units := self unitNames.
	self perhaps ifTrue: [ ^ self one: units ].
	single := units reject: [ :each | each includesSubstring: '-per-' ].
	^ '-per-' join: {
			  (self one: single).
			  (self one: single) }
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

	^ aFormat isCompact and: [ aFormat locale id language = 'bn' ]
]

{ #category : 'private' }
MFReadBackTest >> is: aFormattedNumber hiddenBy: aFormat [
	"Whether the word of the unit says the number. A number with a sign keeps its digits."

	^ (aFormat wrapperHidesNumber: (aFormat categoryOf: aFormattedNumber number)) and: [
		  aFormattedNumber parts noneSatisfy: [ :each | #( #minusSign #plusSign ) includes: each key ] ]
]

{ #category : 'private' }
MFReadBackTest >> is: aUnit sameAs: anotherUnit in: aTable [
	"Some units have two names, and each of the two units of a pair can have them."

	| index name |
	index := anotherUnit findString: '-per-'.
	name := index = 0
		        ifTrue: [ aTable writtenNameFor: anotherUnit ]
		        ifFalse: [
				        '-per-' join: {
						        (aTable writtenNameFor: (anotherUnit first: index - 1)).
						        (aTable writtenNameFor: (anotherUnit allButFirst: index + 4)) } ].
	^ {
		  anotherUnit.
		  name } anySatisfy: [ :each | (aTable writtenNameFor: each) = (aTable writtenNameFor: aUnit) ]
]

{ #category : 'private' }
MFReadBackTest >> is: aString writtenFor: aMeasure with: aFormat [
	"In any width, in the language of the format or in a parent of it. The spaces do not count here, because the ones after a number are free."

	| withoutSpaces |
	withoutSpaces := [ :text | text reject: [ :each | Unicode isSpaceSeparator: each ] ].
	^ aFormat locale parentNames anySatisfy: [ :name |
			  #( 'narrow' 'short' 'long' ) anySatisfy: [ :width |
					  | format |
					  format := (MFUnitFormat locale: (self locale: name))
						            display: width;
						            yourself.
					  (withoutSpaces value: (self write: aMeasure number of: aMeasure unit with: format)) = (withoutSpaces value: aString) ] ]
]

{ #category : 'private' }
MFReadBackTest >> meaningOfWordFor: aNumber in: aFormattedNumber by: aFormat [
	"The word of a unit can hide the number. In Hebrew the word for `one degree` is also written for half a degree, and in Welsh one word stands for 0, 1, 2, 3 and 6 times the speed of light. Such a text has several meanings."

	| rules word numbers |
	rules := aFormat locale cardinalRules.
	word := aFormat wrapperFor: (aFormat categoryOf: aFormattedNumber number).
	numbers := Set new.
	#( 'zero' 'one' 'two' 'few' 'many' 'other' ) do: [ :each |
		(aFormat wrapperFor: each) = word ifTrue: [ numbers addAll: (rules numbersIn: each) ] ].
	^ numbers size = 1
		  ifTrue: [ aNumber ]
		  ifFalse: [ #ambiguous ]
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
MFReadBackTest >> pairsWrittenAs: aString with: aFormat [
	"All units of two names with this text for 5."

	| single |
	single := self unitNames reject: [ :each | each includesSubstring: '-per-' ].
	^ (single select: [ :top | aString beginsWith: (self write: 5 of: top with: aFormat) trim ]) flatCollect: [ :top |
			  (single collect: [ :bottom |
					   '-per-' join: {
							   top.
							   bottom } ]) select: [ :pair | (self write: 5 of: pair with: aFormat) = aString ] ]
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
MFReadBackTest >> readBack: aNumber of: aFormat scale: aScale [
	"Write a number and read it."

	| written expected actual |
	written := aFormat formatDecimal: (MFDecimal from: aNumber).
	expected := self numberIn: written scale: aScale.
	(self is: written hiddenBy: aFormat) ifTrue: [ expected := self meaningOfWordFor: expected in: written by: aFormat ].
	actual := aFormat read: written text ifError: [ :error |
			          (error kind = #ambiguous and: [ self hasTwoMeanings: aFormat ])
				          ifTrue: [ expected ]
				          ifFalse: [ error kind ] ].
	actual = expected ifFalse: [
			failures add: ('{1} {2}: {3} instead of {4}' format: {
						 aFormat.
						 written text printString.
						 actual.
						 expected }) ]
]

{ #category : 'private' }
MFReadBackTest >> readBack: aFormat scale: aScale [

	self readBack: self anyNumber of: aFormat scale: aScale
]

{ #category : 'private' }
MFReadBackTest >> readBackWord: aNumber of: aFormat [

	self readBack: aNumber of: aFormat scale: 1.
	self readBack: aNumber negated of: aFormat scale: 1.
	self
		readBack: aNumber
		of: (aFormat copy
				 signDisplay: #always;
				 yourself)
		scale: 1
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
	"Without a unit given before. A text can have two meanings, and is then an error, but never another number. It is read as another unit only when that one has a name in the language and is written the same."

	| table |
	table := MFUnitTable on: self data.
	3000 timesRepeat: [
			| format unit text failure |
			format := self format: MFUnitFormat.
			format display: (self one: #( 'narrow' 'short' 'long' )).
			unit := self anyUnit.
			text := self write: 5 of: unit with: format.
			failure := [
				           | measure |
				           measure := format readMeasure: text.
				           (measure number = 5 and: [
						            (self is: measure unit sameAs: unit in: table) or: [
							            (self unitNames includes: measure unit) and: [ (self write: 5 of: measure unit with: format) = text ] ] ])
					           ifFalse: [ measure printString ] ]
				           on: MFReadError
				           do: [ :error | error kind = #ambiguous ifFalse: [ error description ] ].
			failure ifNotNil: [
					failures add: ('{1} {2}: {3} instead of {4}' format: {
								 format.
								 text printString.
								 failure.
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
MFReadBackTest >> testSigns [
	"Groups and a fraction, with all the digits that a language has signs for."

	| systems |
	systems := self data supplementalAt: 'digits'.
	names do: [ :name |
			| locale |
			locale := self locale: name.
			((locale sectionAt: 'numbers') keys select: [ :each | systems includesKey: each ]) do: [ :system |
					self
						readBack: 2469135 / 2
						of: ((MFNumberFormat locale: locale)
								 numberingSystem: system;
								 yourself)
						scale: 1 ] ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testSpacesInMeasures [
	"A space too many or too few is accepted or refused. It makes another measure only when the language or a parent of it writes that one so: British English has `dessertspoons`, and English has `dessert spoons` for the smaller spoon of the United States."

	| table |
	table := MFUnitTable on: self data.
	3000 timesRepeat: [
			| format unit text measure |
			format := (MFUnitFormat locale: (self locale: (self one: names)))
				          display: (self one: #( 'narrow' 'short' 'long' ));
				          yourself.
			unit := self anyUnit.
			text := self withOtherSpaces: (self write: 5 of: unit with: format).
			measure := [ format readMeasure: text ]
				           on: MFReadError
				           do: [ nil ].
			(measure isNil or: [
				 (measure number = 5 and: [ self is: measure unit sameAs: unit in: table ]) or: [
					 self is: text writtenFor: measure with: format ] ]) ifFalse: [
					failures add: ('{1} {2}: {3} instead of {4}' format: {
								 format.
								 text printString.
								 measure.
								 unit }) ] ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testUnits [
	"With the unit known."

	3000 timesRepeat: [ self readBack: self unitFormat ].
	self assertNoFailures
]

{ #category : 'tests' }
MFReadBackTest >> testUnitsWithOneText [
	"When a unit with a name and two other units together are written the same, the text has no meaning without a unit."

	| count pairs |
	count := 0.
	pairs := self unitNames select: [ :each | (each includesSubstring: '-per-') and: [ (each beginsWith: 'part-') not ] ].
	40 timesRepeat: [
			| format |
			format := (MFUnitFormat locale: (self locale: (self one: names)))
				          display: (self one: #( 'narrow' 'short' 'long' ));
				          yourself.
			pairs do: [ :named |
					| text |
					text := self write: 5 of: named with: format.
					(self pairsWrittenAs: text with: format) do: [ :other |
							(format isUnit: other equalTo: named) ifFalse: [
									count := count + 1.
									[
										failures add: ('{1} {2}: {3}' format: {
													 format.
													 text printString.
													 (format readMeasure: text) }) ]
										on: MFReadError
										do: [ :error | self assert: error kind equals: #ambiguous ] ] ] ] ].
	self assertNoFailures.
	self assert: count > 10
]

{ #category : 'tests' }
MFReadBackTest >> testWordsOfUnits [
	"Each word that says the number itself, in all languages, also with a sign."

	| count |
	count := 0.
	names do: [ :name |
			| locale |
			locale := self locale: name.
			(locale sectionAt: 'units') keysAndValuesDo: [ :width :units |
					units keysAndValuesDo: [ :unit :forms |
							forms isDictionary ifTrue: [
									forms keysAndValuesDo: [ :category :text |
											(category = 'per' or: [ text includesSubstring: '{0}' ]) ifFalse: [
													(locale cardinalRules numbersIn: category) do: [ :number |
															count := count + 1.
															self readBackWord: number of: ((MFUnitFormat locale: locale)
																	 unit: unit;
																	 display: width;
																	 yourself) ] ] ] ] ] ] ].
	self assertNoFailures.
	self assert: count > 100
]

{ #category : 'private' }
MFReadBackTest >> unitFormat [

	| format |
	format := self format: MFUnitFormat.
	self perhaps ifTrue: [ self compact: format ].
	^ format
		  display: (self one: #( 'narrow' 'short' 'long' ));
		  unit: self anyUnit;
		  yourself
]

{ #category : 'private' }
MFReadBackTest >> unitNames [
	"The ones that English has a name for."

	^ ((((self locale: 'en') sectionAt: 'units') at: 'long') associations
		   select: [ :each | each value isDictionary ]
		   thenCollect: [ :each | each key ]) sorted
]

{ #category : 'private' }
MFReadBackTest >> withOtherSpaces: aString [
	"The text with one more space, or with one space less."

	| spaces index |
	spaces := (1 to: aString size) select: [ :each | Unicode isSpaceSeparator: (aString at: each) ].
	(spaces isEmpty or: [ self perhaps ]) ifTrue: [
			index := random nextInteger: aString size.
			^ aString copyReplaceFrom: index + 1 to: index with: ' ' ].
	index := self one: spaces.
	^ aString copyReplaceFrom: index to: index with: ''
]

{ #category : 'private' }
MFReadBackTest >> write: aNumber of: aUnit with: aFormat [

	^ aFormat copy
		  unit: aUnit;
		  format: aNumber
]
