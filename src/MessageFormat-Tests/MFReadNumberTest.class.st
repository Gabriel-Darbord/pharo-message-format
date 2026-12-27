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
