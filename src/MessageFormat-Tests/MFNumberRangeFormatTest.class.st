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

{ #category : 'tests' }
MFNumberRangeFormatTest >> testWordThatSaysTheNumber [
	"Arabic and Hebrew have a word for one day and for two days, without a place for the number. Both ends of a range must still be seen."

	| arabic hebrew |
	arabic := (MFUnitFormat locale: 'ar')
		          unit: 'day';
		          display: 'long'.
	hebrew := (MFUnitFormat locale: 'he')
		          unit: 'day';
		          display: 'long'.
	self assert: (arabic formatFrom: -1 to: 1) equals: (self unescaped: '\u200E-1 \u2013 1 \u064A\u0648\u0645').
	self assert: (hebrew formatFrom: -2 to: 2) equals: (self unescaped: '\u200E-2 \u2013 2 \u05D9\u05DE\u05D9\u05DD').
	self assert: (hebrew formatFrom: 2 to: 2) equals: (hebrew format: 2)
]

{ #category : 'tests' }
MFNumberRangeFormatTest >> testZeroWithSign [

	| format |
	format := (MFNumberFormat locale: 'en') maximumFractionDigits: 0.
	self assert: (format formatFrom: -0.4 to: 0.4) equals: (self unescaped: '-0 \u2013 0').
	self assert: (format formatFrom: -0.4 to: -0.3) equals: '~-0'
]

{ #category : 'tests' }
MFNumberRangeFormatTest >> testZeroWithoutSign [
	"A sign that is not written still makes a range of two numbers, as in ICU. Only -0 and 0 are the same number."

	| zeros |
	zeros := self unescaped: '0\u20130'.
	#( #never #exceptZero #negative ) do: [ :each |
			| format |
			format := (MFNumberFormat locale: 'en')
				          maximumFractionDigits: 0;
				          signDisplay: each.
			self assert: (format formatFrom: -0.4 to: 0.4) equals: zeros.
			self assert: (format formatFrom: -0.4 to: 0) equals: zeros.
			self assert: (format formatFrom: -0.0 to: 0.4) equals: zeros.
			self assert: (format formatFrom: -0.0 to: 0) equals: '~0'.
			self assert: (format formatFrom: -0.4 to: -0.3) equals: '~0'.
			self assert: (format formatFrom: 0 to: 0.4) equals: '~0' ]
]
