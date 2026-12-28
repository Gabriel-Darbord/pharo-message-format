"
I test how number formats read texts: what people type, and what is wrong or has two meanings. MFReadBackTest reads what the formats write themselves.
"
Class {
	#name : 'MFReadNumberTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
MFReadNumberTest >> assert: aFormat reads: aString as: aNumber [

	self assert: (aFormat read: aString ifError: [ :error | error description ]) equals: aNumber
]

{ #category : 'tests' }
MFReadNumberTest >> assert: aFormat reads: aString asEither: unitNames [
	"An error without a unit, and 5 with each of the two."

	| error |
	error := [ aFormat readMeasure: aString ]
		         on: MFReadError
		         do: [ :signaled | signaled ].
	self assert: error reason equals: ('this can be 5 {1} or 5 {2}' format: unitNames).
	unitNames do: [ :unit |
			self
				assert: (aFormat copy
						 unit: unit;
						 yourself)
				reads: aString
				as: 5 ]
]

{ #category : 'private' }
MFReadNumberTest >> assert: aFormat refuses: aString at: anInteger kind: aSymbol [

	| error |
	error := [ aFormat read: aString ]
		         on: MFReadError
		         do: [ :signaled | signaled ].
	self
		assert: (error isNumber
				 ifTrue: [ error ]
				 ifFalse: [
						 {
							 error start.
							 error kind } ])
		equals: {
				anInteger.
				aSymbol }
]

{ #category : 'private' }
MFReadNumberTest >> currency: aCode in: aName [

	^ (MFCurrencyFormat locale: aName)
		  currency: aCode;
		  yourself
]

{ #category : 'private' }
MFReadNumberTest >> numbers: aName [

	^ MFNumberFormat locale: aName
]

{ #category : 'tests' }
MFReadNumberTest >> testAccounting [

	| format |
	format := self currency: 'EUR' in: 'en'.
	self
		assert: format
		refuses: (self unescaped: '(\u20AC5)')
		at: 1
		kind: #name.
	format isAccounting: true.
	self assert: format reads: (self unescaped: '(\u20AC1,234.50)') as: -2469 / 2.
	self assert: format reads: (self unescaped: '(5) \u20AC') as: -5.
	self assert: format reads: (self unescaped: '-\u20AC5') as: -5.
	self
		assert: format
		refuses: (self unescaped: '(\u20AC5')
		at: 4
		kind: #name
]

{ #category : 'tests' }
MFReadNumberTest >> testAmount [

	| amount |
	amount := (MFCurrencyFormat locale: 'fr') readAmount: (self unescaped: '1 234,50 \u20AC').
	self assert: amount number equals: 2469 / 2.
	self assert: amount currency equals: 'EUR'
]

{ #category : 'tests' }
MFReadNumberTest >> testAmountOfAnyCurrency [
	"Persian rials have no name in Morisyen, and English also knows the symbols of the root."

	#( #( 'mfe' '5 IRR' 'IRR' ) #( 'en' '5 irr' 'IRR' ) #( 'en' 'US$5' 'USD' ) #( 'en' '$5' 'USD' ) ) do: [ :each |
			| amount |
			amount := (MFCurrencyFormat locale: each first) readAmount: each second.
			self assert: amount number equals: 5.
			self assert: amount currency equals: each third ]
]

{ #category : 'tests' }
MFReadNumberTest >> testAmountWithOwnSigns [
	"The escudo has `$` as its decimal sign. Other amounts in the same language have a comma."

	| format amount |
	format := MFCurrencyFormat locale: 'pt-CV'.
	amount := format readAmount: (self unescaped: '5$50\u00A0\u200B').
	self assert: amount number equals: 11 / 2.
	self assert: amount currency equals: 'CVE'.
	amount := format readAmount: '5,50 EUR'.
	self assert: amount number equals: 11 / 2.
	self assert: amount currency equals: 'EUR'
]

{ #category : 'tests' }
MFReadNumberTest >> testAmountWithTwoMeanings [
	"Four countries have crowns, and English writes none of them with this symbol."

	| error |
	error := [ (MFCurrencyFormat locale: 'en') readAmount: '5 kr' ]
		         on: MFReadError
		         do: [ :signaled | signaled ].
	self assert: error kind equals: #ambiguous.
	self assert: error description equals: 'At 3: this can be 5 DKK or 5 ISK.'.
	self assert: ((MFCurrencyFormat locale: 'nb') readAmount: '5 kr') currency equals: 'NOK'.
	self assert: (self currency: 'NOK' in: 'en') reads: '5 kr' as: 5
]

{ #category : 'tests' }
MFReadNumberTest >> testAnotherCurrency [

	self
		assert: (self currency: 'CAD' in: 'en')
		refuses: '$5'
		at: 1
		kind: #other.
	self
		assert: (self currency: 'CAD' in: 'en')
		refuses: '5 EUR'
		at: 3
		kind: #other.
	self
		assert: ((self currency: 'CAD' in: 'en')
				 display: #narrowSymbol;
				 yourself)
		reads: '$5'
		as: 5
]

{ #category : 'tests' }
MFReadNumberTest >> testCapitalLetters [

	self assert: (self currency: 'EUR' in: 'en') reads: '5 eur' as: 5.
	self assert: (self currency: 'EUR' in: 'en') reads: '5 EUROS' as: 5
]

{ #category : 'tests' }
MFReadNumberTest >> testCapitalLettersOfTwoUnits [
	"With capital letters only, kilometers per hour are also kilometers per henry. A format takes the text for its unit when this unit has a name of its own."

	| format error |
	format := MFUnitFormat locale: 'en'.
	error := [ format readMeasure: '5 KM/H' ]
		         on: MFReadError
		         do: [ :signaled | signaled ].
	self assert: error reason equals: 'this can be 5 kilometer-per-henry or 5 kilometer-per-hour'.
	self assert: (format readMeasure: '5 km/H') unit equals: 'kilometer-per-henry'.
	format unit: 'kilometer-per-hour'.
	self assert: format reads: '5 KM/H' as: 5.
	self
		assert: format
		refuses: '5 km/H'
		at: 3
		kind: #other.
	format unit: 'kilometer-per-henry'.
	self
		assert: format
		refuses: '5 KM/H'
		at: 3
		kind: #ambiguous
]

{ #category : 'tests' }
MFReadNumberTest >> testCommasOfUrdu [
	"With Arabic digits CLDR has the Arabic comma for the decimal sign, and the comma for the groups. In other languages one is typed for the other."

	| format |
	format := (self numbers: 'ur')
		          numberingSystem: 'arab';
		          yourself.
	#( '\u0661,\u0662\u0663\u0664,\u0665\u0666\u0667' '\u0661,\u0662\u0663\u0664' '\u0661\u060C\u0662\u0663\u0664'
	   '\u0661,\u0662\u0663\u0664\u060C\u0665' '\u060C\u0665' '1234\u060C5' )
		with: {
				1234567.
				1234.
				(1234 / 1000).
				(2469 / 2).
				(1 / 2).
				(2469 / 2) }
		do: [ :text :number | self assert: format reads: (self unescaped: text) as: number ].
	self assert: (format format: 2469 / 2) equals: (self unescaped: '\u0661,\u0662\u0663\u0664\u060C\u0665').
	self
		assert: format
		refuses: (self unescaped: '\u0661,\u0665')
		at: 2
		kind: #group.
	self assert: (self numbers: 'de') reads: (self unescaped: '1\u060C5') as: 3 / 2
]

{ #category : 'tests' }
MFReadNumberTest >> testCompact [
	"The words of both widths count, and a number without a word."

	| format |
	format := (self numbers: 'de') compact: 'short'.
	self assert: format reads: '1,2 Mio.' as: 1200000.
	self assert: format reads: '-1,2 Millionen' as: -1200000.
	self assert: format reads: '1.234.567,5' as: 2469135 / 2.
	self
		assert: format
		refuses: '1,2 Moi.'
		at: 5
		kind: #unexpected.
	self
		assert: (self numbers: 'de')
		refuses: '1,2 Mio.'
		at: 5
		kind: #unexpected
]

{ #category : 'tests' }
MFReadNumberTest >> testCompactAmounts [

	| format |
	format := (self currency: 'EUR' in: 'en') compact: 'short'.
	#( '\u20AC1.2M' '1.2M \u20AC' '1.2 million euros' 'EUR 1.2m' '\u20AC1,200,000' ) do: [ :text |
		self assert: format reads: (self unescaped: text) as: 1200000 ]
]

{ #category : 'tests' }
MFReadNumberTest >> testCompactPercents [

	self assert: ((MFPercentFormat locale: 'en') compact: 'short') reads: '1.3K%' as: 13.
	self assert: ((MFPercentFormat locale: 'en') compact: 'short') reads: '40 %' as: 2 / 5.
	self assert: ((MFPercentFormat locale: 'sw') compact: 'short') reads: 'asilimia 40' as: 2 / 5.
	self
		assert: ((MFPercentFormat locale: 'en') compact: 'short')
		refuses: '40'
		at: 3
		kind: #sign
]

{ #category : 'tests' }
MFReadNumberTest >> testCompactWordAlone [

	| format |
	format := (self numbers: 'fr') compact: 'long'.
	self assert: format reads: 'mille' as: 1000.
	self assert: format reads: '-mille' as: -1000.
	self assert: format reads: '2 mille' as: 2000
]

{ #category : 'tests' }
MFReadNumberTest >> testCompactWordsWithTwoMeanings [
	"CLDR has the same short word of Bengali for ten million and for a hundred thousand million."

	self
		assert: ((self numbers: 'bn') compact: 'short')
		refuses: (self unescaped: '5 \u0995\u09CB')
		at: 1
		kind: #ambiguous
]

{ #category : 'tests' }
MFReadNumberTest >> testCurrencyForms [

	#( '\u20AC5' '5\u20AC' '5 EUR' 'EUR5' '5 euros' '1 euro' )
		with: #( 5 5 5 5 5 1 )
		do: [ :text :number | self assert: (self currency: 'EUR' in: 'en') reads: (self unescaped: text) as: number ]
]

{ #category : 'tests' }
MFReadNumberTest >> testCurrencyIsMissing [

	self
		assert: (self currency: 'EUR' in: 'en')
		refuses: '5'
		at: 2
		kind: #name.
	self
		assert: ((self currency: 'EUR' in: 'en')
				 display: #never;
				 yourself)
		reads: '5'
		as: 5.
	self
		should: [ (MFCurrencyFormat locale: 'en') read: '$5' ]
		raise: MFError
		whoseDescriptionIncludes: 'readAmount:'
		description: 'The currency would be lost'
]

{ #category : 'tests' }
MFReadNumberTest >> testDecimalSigns [
	"In the French of Switzerland money has a dot, and other numbers have a comma. Both are read as money."

	self assert: (self currency: 'CHF' in: 'fr-CH') reads: '1234.50 CHF' as: 2469 / 2.
	self assert: (self currency: 'CHF' in: 'fr-CH') reads: '1234,50 CHF' as: 2469 / 2.
	self
		assert: (self numbers: 'fr-CH')
		refuses: '1234.50'
		at: 5
		kind: #unexpected
]

{ #category : 'tests' }
MFReadNumberTest >> testDescription [

	[ (self numbers: 'en') read: '1,23' ]
		on: MFReadError
		do: [ :error |
				self assert: error source equals: '1,23'.
				self assert: error description equals: 'At 2: "," stands where no group of digits ends.'.
				^ self ].
	self fail
]

{ #category : 'tests' }
MFReadNumberTest >> testDigitAfterNumber [
	"Traditional Chinese writes 5 decades as `50` with the word for years."

	| format decades error |
	format := MFNumberFormat pattern: '0''2''' locale: 'en'.
	self assert: format reads: '52' as: 5.
	self assert: format reads: '522' as: 52.
	self
		assert: format
		refuses: '5'
		at: 2
		kind: #sign.
	decades := (MFUnitFormat locale: 'zh-Hant')
		           unit: 'decade';
		           yourself.
	self assert: decades reads: (decades format: 1234) as: 1234.
	error := [ (MFUnitFormat locale: 'zh-Hant') readMeasure: (decades format: 5) ]
		         on: MFReadError
		         do: [ :signaled | signaled ].
	self assert: error reason equals: 'this can be 5 decade or 50 year'.
	self
		assert: ((MFUnitFormat locale: 'zh-Hant')
				 unit: 'year';
				 yourself)
		reads: (decades format: 5)
		as: 50
]

{ #category : 'tests' }
MFReadNumberTest >> testDigits [
	"The digits of the language, the digits 0 to 9, and never both in one number."

	| format |
	format := self numbers: 'ar-EG'.
	self assert: format reads: (self unescaped: '\u0661\u066C\u0662\u0663\u0664\u066B\u0665') as: 2469 / 2.
	self assert: format reads: '1,234.5' as: 2469 / 2.
	self assert: format reads: (self unescaped: '1234\u066B5') as: 2469 / 2.
	self
		assert: format
		refuses: (self unescaped: '1\u0662')
		at: 2
		kind: #digits.
	self assert: (self numbers: 'hi') reads: (self unescaped: '\u0967\u0968') as: 12
]

{ #category : 'tests' }
MFReadNumberTest >> testDigitsInExponentSign [
	"The 10 is typed in the same digits as the number."

	| format |
	format := (self numbers: 'fa')
		          notation: MFScientificNotation new;
		          yourself.
	#( '\u06F2\u00D7\u06F1\u06F0^\u06F3' '2\u00D710^3' '2E3' ) do: [ :text |
		self assert: format reads: (self unescaped: text) as: 2000 ].
	self
		assert: format
		refuses: (self unescaped: '2\u00D7\u06F1\u06F0^3')
		at: 2
		kind: #unexpected
]

{ #category : 'tests' }
MFReadNumberTest >> testExact [

	#( '0.1' '.5' '5.' '1.10' '0.3333333333333333333333333' )
		with: {
				(1 / 10).
				(1 / 2).
				5.
				(11 / 10).
				(3333333333333333333333333 / (10 raisedTo: 25)) }
		do: [ :text :number |
				| read |
				read := (self numbers: 'en') read: text.
				self assert: read equals: number.
				self deny: read isFloat ]
]

{ #category : 'tests' }
MFReadNumberTest >> testExponent [

	self assert: (self numbers: 'en') reads: '1.5E3' as: 1500.
	self assert: (self numbers: 'en') reads: '1.5e-3' as: 3 / 2000.
	self assert: (self numbers: 'sv') reads: (self unescaped: '1,5\u00D710^3') as: 1500.
	self
		assert: (self numbers: 'en')
		refuses: '1E1001'
		at: 3
		kind: #exponent.
	self
		assert: (self numbers: 'en')
		refuses: '1E'
		at: 2
		kind: #unexpected
]

{ #category : 'tests' }
MFReadNumberTest >> testFirstWrongGroup [
	"What follows a wrong group is no news."

	#( '1,2345' '1,2345 6' '1,23 4' '1,234,56 7' '1,234 5' ) with: #( 2 2 2 6 6 ) do: [ :text :place |
			self
				assert: (self numbers: 'en')
				refuses: text
				at: place
				kind: #group ]
]

{ #category : 'tests' }
MFReadNumberTest >> testGroups [

	#( '1,234' '1234' '12,345,678' '1,234.5678' )
		with: {
				1234.
				1234.
				12345678.
				(12345678 / 10000) }
		do: [ :text :number | self assert: (self numbers: 'en') reads: text as: number ].
	#( '1,23' '1,2345' '1234,567' '1,,234' '1,234,5' '0,123' '1.5,000' '1 234' ',5' '1,' )
		with: #( 2 2 5 2 6 2 4 2 1 2 )
		do: [ :text :place |
				| error |
				error := [ (self numbers: 'en') read: text ]
					         on: MFReadError
					         do: [ :signaled | signaled start ].
				self assert: text -> error equals: text -> place ].
	self assert: (self numbers: 'hi') reads: '12,34,567' as: 1234567.
	self
		assert: (self numbers: 'hi')
		refuses: '1,234,567'
		at: 2
		kind: #group.
	self
		assert: ((self numbers: 'en')
				 minimumIntegerDigits: 4;
				 yourself)
		reads: '0,123'
		as: 123
]

{ #category : 'tests' }
MFReadNumberTest >> testInfinity [

	self
		assert: (self numbers: 'en')
		refuses: (self unescaped: '-\u221E')
		at: 2
		kind: #special.
	self
		assert: (self numbers: 'en')
		refuses: 'NaN'
		at: 1
		kind: #special
]

{ #category : 'tests' }
MFReadNumberTest >> testLongTexts [
	"The time grows with the size of the text, and not with its square."

	| digits |
	digits := String new: 20000 withAll: $2.
	self
		should: [
				self assert: (MFNumberFormat pattern: '0''2''' locale: 'en') reads: digits as: digits allButLast asNumber.
				self
					assert: ((MFUnitFormat locale: 'en')
							 unit: 'meter';
							 yourself)
					refuses: '1 ' , (String new: 100000 withAll: $x)
					at: 3
					kind: #name ]
		notTakeMoreThan: 5 seconds
]

{ #category : 'tests' }
MFReadNumberTest >> testMeasureOfTwoUnits [
	"Most pairs of units have no name. Korean writes the second unit first."

	#( #( 'en' 'liter-per-hour' '3 liters per hour' ) #( 'en' 'mile-per-day' '3 miles per day' )
	   #( 'en' 'gram-per-square-meter' '3 grams per square meter' ) #( 'en' 'kilogram-per-square-meter' '3 kg/m\u00B2' )
	   #( 'ko' 'liter-per-hour' '\uC2DC\uAC04\uB2F9 3\uB9AC\uD130' ) #( 'en' 'liter-per-hour' '-3 liters per hour'
	      -3 ) #( 'ar' 'mile-per-day' '\u0645\u064A\u0644\u0627\u0646 \u0641\u064A \u0627\u0644\u064A\u0648\u0645'
	      2 ) ) do: [ :each |
			| measure |
			measure := (MFUnitFormat locale: each first)
				           display: 'long';
				           readMeasure: (self unescaped: each third).
			self assert: measure number equals: (each at: 4 ifAbsent: [ 3 ]).
			self assert: measure unit equals: each second ]
]

{ #category : 'tests' }
MFReadNumberTest >> testMeasureWithTwoMeanings [

	#( '7 mb' 'At 3: this can be 7 megabit or 7 megabyte.' '5 c' 'At 3: this can be 5 century or 5 cup.' ) pairsDo: [
			:text
			:description |
			| error |
			error := [ (MFUnitFormat locale: 'en') readMeasure: text ]
				         on: MFReadError
				         do: [ :signaled | signaled ].
			self assert: error kind equals: #ambiguous.
			self assert: error description equals: description ]
]

{ #category : 'tests' }
MFReadNumberTest >> testMeasures [

	| data |
	data := #( #( 'en' '3 km' 3 'kilometer' ) #( 'fr' '90 km/h' 90 'kilometer-per-hour' ) #( 'ru' '5 kg' 5 'kilogram' )
	           #( 'en' '20\u00B0C' 20 'celsius' ) #( 'ar' '\u064A\u0648\u0645\u0627\u0646' 2 'day' )
	           #( 'en' '7 MB' 7 'megabyte' ) #( 'en' '7 Mb' 7 'megabit' ) #( 'en' '300 Cal' 300 'kilocalorie' ) ).
	data do: [ :each |
			| measure |
			measure := (MFUnitFormat locale: each first) readMeasure: (self unescaped: each second).
			self assert: measure number equals: each third.
			self assert: measure unit equals: each fourth ]
]

{ #category : 'tests' }
MFReadNumberTest >> testNameIsAlsoTwoUnits [
	"The format writes the same text for the unit with a name and for two other units."

	#( #( 'uk' 'narrow' #( 'mile-per-gallon' 'milliliter-per-gallon' ) )
	   #( 'da' 'narrow' #( 'kilometer-per-hour' 'kilometer-per-tonne' ) )
	   #( 'en' 'narrow' #( 'meter-per-second' 'minute-per-second' ) ) #( 'ar' 'short' #( 'kilometer-per-hour' 'kilometer-per-siemens' ) )
	   #( 'az' 'long' #( 'meter-per-arc-second' 'meter-per-second' ) ) ) do: [ :each |
			| format texts |
			format := (MFUnitFormat locale: each first)
				          display: each second;
				          yourself.
			texts := each third collect: [ :unit |
					         format copy
						         unit: unit;
						         format: 5 ].
			self assert: texts first equals: texts second.
			self assert: format reads: texts first asEither: each third ]
]

{ #category : 'tests' }
MFReadNumberTest >> testNameOfOtherWidthIsAlsoTwoUnits [
	"The narrow name of a unit can be the text that the short format writes for two other units. The program that says the unit gets it."

	#( #( 'uk' '5 \u043C\u043B/\u0433\u0430\u043B' #( 'mile-per-gallon' 'milliliter-per-gallon' ) )
	   #( 'da' '5 km/t' #( 'kilometer-per-hour' 'kilometer-per-tonne' ) ) ) do: [ :each |
		self assert: (MFUnitFormat locale: each first) reads: (self unescaped: each second) asEither: each third ]
]

{ #category : 'tests' }
MFReadNumberTest >> testNameThatSaysTwoOtherUnits [
	"The narrow name of kilowatt-hour in Azerbaijani says kilowatts per hour, which is another unit."

	| format error |
	format := (MFUnitFormat locale: 'az')
		          display: 'narrow';
		          yourself.
	error := [ format readMeasure: '5 kVt/saat' ]
		         on: MFReadError
		         do: [ :signaled | signaled ].
	self assert: error reason equals: 'this can be 5 kilowatt-hour or 5 kilowatt-per-hour'.
	format unit: 'kilowatt-hour'.
	self assert: format reads: '5 kVt/saat' as: 5
]

{ #category : 'tests' }
MFReadNumberTest >> testNameWinsOverTwoUnits [
	"The name can be put together from the names of two units. The same text then also stands for meters and minutes in the narrow form, which the format does not write, and with other capital letters for kilometers per henry: these are no second meaning. A knot is a nautical mile per hour, which is no second meaning either."

	#( #( 'en' 'short' '5 m/s' 'meter-per-second' ) #( 'en' 'long' '5 km/h' 'kilometer-per-hour' )
	   #( 'pl' 'long' '5 km/h' 'kilometer-per-hour' ) #( 'vi' 'long' '5 h\u1EA3i l\u00FD/gi\u1EDD' 'knot' ) ) do: [ :each |
			| measure |
			measure := (MFUnitFormat locale: each first)
				           display: each second;
				           readMeasure: (self unescaped: each third).
			self assert: measure number equals: 5.
			self assert: measure unit equals: each fourth ]
]

{ #category : 'tests' }
MFReadNumberTest >> testNoNumber [

	self
		assert: (self numbers: 'en')
		refuses: ''
		at: 1
		kind: #empty.
	self
		assert: (self numbers: 'en')
		refuses: '  '
		at: 3
		kind: #empty.
	self
		assert: (self numbers: 'en')
		refuses: 'abc'
		at: 1
		kind: #number.
	self
		assert: (self numbers: 'en')
		refuses: '-'
		at: 2
		kind: #number.
	self
		assert: (self numbers: 'en')
		refuses: '5x'
		at: 2
		kind: #unexpected.
	self
		assert: (self numbers: 'en')
		refuses: '5-'
		at: 2
		kind: #unexpected
]

{ #category : 'tests' }
MFReadNumberTest >> testPattern [
	"A pattern of the program has its own text, and no group signs when it shows none."

	self assert: (MFNumberFormat pattern: '#,##0.0 ''kWh'';(#)' locale: 'en') reads: '1,234.5 kWh' as: 2469 / 2.
	self assert: (MFNumberFormat pattern: '0.0;(0.0)' locale: 'en') reads: '(5)' as: -5.
	self
		assert: (MFNumberFormat pattern: '0.0' locale: 'en')
		refuses: '1,234'
		at: 2
		kind: #group.
	self assert: (MFNumberFormat pattern: '#,##0+;#-' locale: 'en') refuses: '34' at: 3 kind: #sign
]

{ #category : 'tests' }
MFReadNumberTest >> testPercents [

	| format |
	format := MFPercentFormat locale: 'fr'.
	#( '25 %' '25%' '%25' '25\u00A0%' '25\u066A' ) do: [ :text | self assert: format reads: (self unescaped: text) as: 1 / 4 ].
	self assert: format reads: '-12,5 %' as: -1 / 8.
	self
		assert: format
		refuses: '25'
		at: 3
		kind: #sign.
	self
		assert: format
		refuses: '%25%'
		at: 4
		kind: #unexpected
]

{ #category : 'tests' }
MFReadNumberTest >> testReadError [

	self should: [ (self numbers: 'en') read: 'x' ] raise: MFReadError.
	self assert: ((self numbers: 'en') read: 'x' ifError: [ 0 ]) equals: 0
]

{ #category : 'tests' }
MFReadNumberTest >> testScale [
	"A scale can be a float, and the answer is still exact."

	| format read |
	format := (self numbers: 'en')
		          scale: 1.0;
		          yourself.
	self assert: format reads: '9,007,199,254,740,993' as: 9007199254740993.
	read := format read: '0.1'.
	self assert: read equals: 1 / 10.
	self deny: read isFloat.
	self
		assert: ((self numbers: 'en')
				 scale: 0.1;
				 yourself)
		reads: '0.3'
		as: 3.
	#( 0 -1 ) do: [ :scale |
			self
				should: [
						(self numbers: 'en')
							scale: scale;
							read: '5' ]
				raise: MFError
				whoseDescriptionIncludes: 'scale greater than zero'
				description: 'Every number would be zero, or have the wrong sign' ]
]

{ #category : 'tests' }
MFReadNumberTest >> testScientific [
	"The part before the exponent has no groups, so the comma is a mistake."

	| format |
	format := (self numbers: 'en')
		          notation: MFScientificNotation new;
		          yourself.
	self assert: format reads: '4.394E7' as: 43940000.
	self
		assert: format
		refuses: '4,394E7'
		at: 2
		kind: #group
]

{ #category : 'tests' }
MFReadNumberTest >> testSecondUnitOfTwoParts [
	"In CLDR `gram-per-part-per-1e6` are grams per part and per million, which is not what `g/ppm` says. No name of CLDR says it with one `per`, so the text is an error and not another amount."

	#( '3 g/ppm' '3 m/ppb' '3 kg/mpg' '3 grams per part per million' ) do: [ :text |
		self should: [ (MFUnitFormat locale: 'en') readMeasure: text ] raise: MFReadError ].
	self assert: ((MFUnitFormat locale: 'en') readMeasure: '3 ppm') unit equals: 'part-per-1e6'
]

{ #category : 'tests' }
MFReadNumberTest >> testSignBeforeName [
	"Swahili and Turkish write the unit and the percent sign first."

	| percents liters |
	percents := (MFPercentFormat locale: 'tr') compact: 'short'.
	#( '-%40' '%-40' '- % 40' ) do: [ :text | self assert: percents reads: text as: -2 / 5 ].
	self assert: ((MFPercentFormat locale: 'sw') compact: 'short') reads: '-asilimia 40' as: -2 / 5.
	liters := (MFUnitFormat locale: 'sw')
		          unit: 'liter';
		          display: 'long';
		          yourself.
	self assert: liters reads: '-lita 3' as: -3.
	self assert: liters reads: '+lita 3' as: 3.
	self
		assert: liters
		refuses: '-lita -3'
		at: 7
		kind: #number
]

{ #category : 'tests' }
MFReadNumberTest >> testSignBeforeWordOfUnit [
	"The word says the number, and people can write a sign before it: `minus two days`."

	| days miles |
	days := (MFUnitFormat locale: 'ar')
		        unit: 'day';
		        display: 'long';
		        yourself.
	#( '-' -2 '\u2212' -2 '- ' -2 '+' 2 ) pairsDo: [ :sign :number |
		self assert: days reads: (self unescaped: sign , '\u064A\u0648\u0645\u0627\u0646') as: number ].
	miles := (MFUnitFormat locale: 'ar')
		         unit: 'mile-per-day';
		         display: 'long';
		         yourself.
	self assert: miles reads: (self unescaped: '-\u0645\u064A\u0644\u0627\u0646 \u0641\u064A \u0627\u0644\u064A\u0648\u0645') as: -2
]

{ #category : 'tests' }
MFReadNumberTest >> testSignInPattern [
	"The pattern has a sign for each number, so there is no place for another one."

	| format |
	format := MFNumberFormat pattern: '+0;-0' locale: 'en'.
	self assert: format reads: '+5' as: 5.
	self assert: format reads: '-5' as: -5.
	#( '++5' '+-5' '-+5' ) do: [ :text |
			self
				assert: format
				refuses: text
				at: 2
				kind: #number ]
]

{ #category : 'tests' }
MFReadNumberTest >> testSigns [

	#( '-5' '- 5' '\u22125' '\u200E-5' ' -5 ' ) do: [ :text | self assert: (self numbers: 'en') reads: (self unescaped: text) as: -5 ].
	self assert: (self numbers: 'en') reads: '+5' as: 5.
	self assert: (self numbers: 'sv') reads: '-5' as: -5.
	self assert: ((self numbers: 'en') readDecimal: '-0') isNegative
]

{ #category : 'tests' }
MFReadNumberTest >> testSpaces [
	"French writes a narrow space that no key has."

	#( '1234567,5' '1 234 567,5' '1\u00A0234\u00A0567,5' '1\u202F234\u202F567,5' ) do: [ :text |
		self assert: (self numbers: 'fr') reads: (self unescaped: text) as: 2469135 / 2 ].
	self
		assert: (self numbers: 'fr')
		refuses: '1  234'
		at: 2
		kind: #group.
	self assert: (self numbers: 'de-CH') reads: '1''234' as: 1234
]

{ #category : 'tests' }
MFReadNumberTest >> testSpacesBesideSlash [
	"People type spaces around the slash. They do not change the unit, and the capital letters still do."

	| format error |
	format := MFUnitFormat locale: 'en'.
	#( #( '5 km / h' 'kilometer-per-hour' ) #( '5 km/ h' 'kilometer-per-hour' ) #( '5 km /h' 'kilometer-per-hour' )
	   #( '5km  /\u00A0h' 'kilometer-per-hour' ) #( '5 kg / s' 'kilogram-per-second' ) #( '5 km / H' 'kilometer-per-henry' )
	   #( '5 kg / S' 'kilogram-per-siemens' ) ) do: [ :each |
			| measure |
			measure := format readMeasure: (self unescaped: each first).
			self assert: measure number equals: 5.
			self assert: measure unit equals: each second ].
	error := [ format readMeasure: '5 KM / H' ]
		         on: MFReadError
		         do: [ :signaled | signaled ].
	self assert: error reason equals: 'this can be 5 kilometer-per-henry or 5 kilometer-per-hour'
]

{ #category : 'tests' }
MFReadNumberTest >> testSpacesBetweenTwoUnits [
	"Between two names stands the space of the language, as within one name. In Hebrew the long name of dots per inch, put together from two names, says points per inch. A second space must not change the one into the other."

	| format text |
	format := (MFUnitFormat locale: 'en')
		          display: 'long';
		          yourself.
	self assert: (format readMeasure: '5 liters per hour') unit equals: 'liter-per-hour'.
	#( '5 liters  per hour' '5 litersper hour' '5 miles  per hour' ) do: [ :each |
		self should: [ format readMeasure: each ] raise: MFReadError ].
	format := (MFUnitFormat locale: 'he')
		          display: 'long';
		          yourself.
	text := (format copy
		         unit: 'dot-per-inch';
		         yourself) format: 5.
	self assert: (format readMeasure: text) unit equals: 'pixel-per-inch'.
	self should: [ format readMeasure: (text copyReplaceAll: ' ' with: '  ') ] raise: MFReadError
]

{ #category : 'tests' }
MFReadNumberTest >> testUnitIsMissing [

	self
		should: [ (MFUnitFormat locale: 'en') read: '3 km' ]
		raise: MFError
		whoseDescriptionIncludes: 'readMeasure:'
		description: 'The unit would be lost'.
	self
		should: [
				(MFUnitFormat locale: 'en')
					unit: 'kilometer';
					usage: 'road';
					read: '3 mi' ]
		raise: MFError
		whoseDescriptionIncludes: 'usage'
		description: 'The text has another unit than the format'
]

{ #category : 'tests' }
MFReadNumberTest >> testUnitOfTwoParts [
	"No language has a name for this unit, but for both of its parts."

	self
		assert: ((MFUnitFormat locale: 'en')
				 unit: 'liter-per-hour';
				 yourself)
		reads: '3 L/h'
		as: 3
]

{ #category : 'tests' }
MFReadNumberTest >> testUnits [

	| format |
	format := (MFUnitFormat locale: 'en')
		          unit: 'kilometer';
		          yourself.
	#( '3 km' '3km' '3 kilometers' '3 KM' '3 kilometer' ) do: [ :text | self assert: format reads: text as: 3 ].
	self assert: format reads: '-1,234.5 km' as: -2469 / 2.
	self
		assert: format
		refuses: '3 m'
		at: 3
		kind: #other.
	self
		assert: format
		refuses: '3'
		at: 2
		kind: #name.
	self
		assert: format
		refuses: '3 kmm'
		at: 3
		kind: #name.
	self assert: (format copy compact: 'short') reads: '1.2K km' as: 1200
]

{ #category : 'tests' }
MFReadNumberTest >> testWordOfUnitWithTwoMeanings [
	"In Hebrew `one degree` is also written for half a degree. In Arabic the word for two days is for 2 only."

	| format |
	format := (MFUnitFormat locale: 'he')
		          unit: 'degree';
		          display: 'long';
		          yourself.
	{
		1.
		(1 / 2) } do: [ :each |
			self
				assert: format
				refuses: (format format: each)
				at: 1
				kind: #ambiguous ].
	self assert: format reads: (format format: 2) as: 2.
	format := (MFUnitFormat locale: 'ar')
		          unit: 'day';
		          yourself.
	self assert: format reads: (format format: 2) as: 2
]

{ #category : 'tests' }
MFReadNumberTest >> testWrongGroupBeforeSuffix [
	"The group is the mistake, and not what follows it."

	| euros |
	euros := self currency: 'EUR' in: 'fr'.
	#( '1 23,50 \u20AC' '1 2345,50 \u20AC' '1 23' ) do: [ :text |
			self
				assert: euros
				refuses: (self unescaped: text)
				at: 2
				kind: #group ].
	self
		assert: euros
		refuses: '1 234,50 x'
		at: 10
		kind: #name.
	self
		assert: (MFPercentFormat locale: 'fr')
		refuses: '1 23 %'
		at: 2
		kind: #group.
	self
		assert: (MFPercentFormat locale: 'fr')
		refuses: '12 x %'
		at: 4
		kind: #sign
]
