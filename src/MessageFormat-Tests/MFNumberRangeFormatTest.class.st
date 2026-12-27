"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFNumberRangeFormatTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
MFNumberRangeFormatTest >> testParts [

	self assert: ((MFNumberFormat locale: 'en') partsFrom: (MFDecimal from: 3) to: (MFDecimal from: 5)) asArray equals: {
			(#integer -> '3').
			(#literal -> (self unescaped: '\u2013')).
			(#integer -> '5') }
]

{ #category : 'tests' }
MFNumberRangeFormatTest >> testPluralOfARange [
	"In Slovenian 101 is `one`, and a range from 1 to 101 is `few`."

	| format |
	format := (MFUnitFormat locale: 'sl')
		          unit: 'day';
		          display: 'long'.
	self assert: (format formatFrom: 1 to: 101) equals: (self unescaped: '1\u2013101 dni').
	self assert: (format categoryFrom: (MFDecimal from: 1) to: (MFDecimal from: 101)) equals: 'few'.
	self assert: (format format: 101) equals: '101 dan'
]

{ #category : 'tests' }
MFNumberRangeFormatTest >> testPluralWithoutARule [
	"CLDR has no entry for one and one in Afrikaans. LDML takes the category of the second number then."

	self assert: ((self locale: 'af') rangeCategoryFrom: 'one' to: 'one') equals: 'one'.
	self assert: ((self locale: 'af') rangeCategoryFrom: 'other' to: 'one') equals: 'other'
]

{ #category : 'tests' }
MFNumberRangeFormatTest >> testSameNumberAfterRounding [

	| format |
	format := (MFNumberFormat locale: 'en') maximumFractionDigits: 0.
	self assert: (format formatFrom: 2.9 to: 3) equals: '~3'.
	self assert: (format formatFrom: -3 to: 3) equals: (self unescaped: '-3 \u2013 3')
]

{ #category : 'tests' }
MFNumberRangeFormatTest >> testSharedParts [
	"A symbol of one character stands at both numbers, a longer one is written once."

	| format |
	format := (MFCurrencyFormat locale: 'en') currency: 'EUR'.
	self assert: (format formatFrom: 3 to: 5) equals: (self unescaped: '\u20AC3.00 \u2013 \u20AC5.00').
	format := (MFCurrencyFormat locale: 'de') currency: 'EUR'.
	self assert: (format formatFrom: 3 to: 5) equals: (self unescaped: '3,00\u20135,00\u00A0\u20AC').
	self
		assert: ((MFNumberFormat locale: 'fr')
				 compact: 'short';
				 formatFrom: 1000 to: 2000)
		equals: (self unescaped: '1\u20132\u00A0k')
]
