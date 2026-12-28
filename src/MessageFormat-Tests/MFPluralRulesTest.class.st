"
I test the plural rules. MFPluralConformanceTest compares them with the tests of the Unicode project.
"
Class {
	#name : 'MFPluralRulesTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'running' }
MFPluralRulesTest >> assert: rules categories: aCollection [

	aCollection pairsDo: [ :number :expected |
		self assert: number -> (rules categoryOf: (MFPluralOperands from: number)) equals: number -> expected ]
]

{ #category : 'tests' }
MFPluralRulesTest >> testArabicHasSixForms [

	| rules |
	rules := (self locale: 'ar') cardinalRules.
	self assert: rules categories equals: #( 'zero' 'one' 'two' 'few' 'many' 'other' ).
	self assert: rules categories: #( '0' 'zero' '1' 'one' '2' 'two' '3' 'few' '11' 'many' '100' 'other' '103' 'few' '1.5' 'other' )
]

{ #category : 'tests' }
MFPluralRulesTest >> testEnglish [

	self
		assert: (self locale: 'en') cardinalRules
		categories: #( '0' 'other' '1' 'one' '1.0' 'other' '2' 'other' '21' 'other' '-1' 'one' )
]

{ #category : 'tests' }
MFPluralRulesTest >> testEnglishOrdinals [

	self
		assert: (self locale: 'en') ordinalRules
		categories: #( '1' 'one' '2' 'two' '3' 'few' '4' 'other' '11' 'other' '12' 'other' '13' 'other' '21' 'one' '102' 'two' )
]

{ #category : 'tests' }
MFPluralRulesTest >> testExponent [
	"French says 1 million, 2 millions de choses: the category looks at the compact form."

	self
		assert: (self locale: 'fr') cardinalRules
		categories: #( '1.5' 'one' '2' 'other' '1000000' 'many' '1c6' 'many' '1.5c6' 'many' '1c3' 'other' )
]

{ #category : 'tests' }
MFPluralRulesTest >> testJapaneseHasOneForm [

	self assert: (self locale: 'ja') cardinalRules categories equals: #( 'other' )
]

{ #category : 'tests' }
MFPluralRulesTest >> testLanguageWithRulesOnly [
	"CLDR has plural rules for Najdi Arabic, and no other data."

	self assert: (self locale: 'ars') cardinalRules categories: #( '2' 'two' )
]

{ #category : 'tests' }
MFPluralRulesTest >> testNumbersOfCategory [

	{
		('ar' -> 'two' -> #( 2 )).
		('en' -> 'one' -> #( 1 )).
		('en' -> 'other' -> #( 0 2 )).
		('fr' -> 'one' -> #( 0 1 )).
		('he' -> 'one' -> {
			 1.
			 (1 / 10) }).
		('en' -> 'few' -> #(  )) } do: [ :each |
		self assert: ((self locale: each key key) cardinalRules numbersIn: each key value) asArray equals: each value ]
]

{ #category : 'tests' }
MFPluralRulesTest >> testOperands [

	| operands |
	operands := MFPluralOperands from: '12.340'.
	self assert: operands n equals: 1234 / 100.
	self assert: operands i equals: 12.
	self assert: operands v equals: 3.
	self assert: operands w equals: 2.
	self assert: operands f equals: 340.
	self assert: operands t equals: 34.
	self assert: (MFPluralOperands from: '1.2345c3') i equals: 1234.
	self assert: (MFPluralOperands from: '1.2345c3') f equals: 5.
	self assert: (MFPluralOperands from: '1.2c3') n equals: 1200
]

{ #category : 'tests' }
MFPluralRulesTest >> testOperandsOfNegativeExponent [
	"A negative exponent moves the digits behind the point: 1.20e-3 is 0.00120."

	| operands |
	operands := MFPluralOperands from: '1.20e-3'.
	self assert: operands n equals: 12 / 10000.
	self assert: operands i equals: 0.
	self assert: operands v equals: 5.
	self assert: operands w equals: 4.
	self assert: operands f equals: 120.
	self assert: operands t equals: 12.
	self assert: operands e equals: -3.
	self assert: (MFPluralOperands from: '123.4e-1') i equals: 12
]

{ #category : 'tests' }
MFPluralRulesTest >> testPolish [

	self
		assert: (self locale: 'pl') cardinalRules
		categories: #( '1' 'one' '2' 'few' '5' 'many' '12' 'many' '22' 'few' '1.5' 'other' )
]

{ #category : 'tests' }
MFPluralRulesTest >> testRegionWithItsOwnRules [

	self assert: (self locale: 'pt') cardinalRules categories: #( '0' 'one' ).
	self assert: (self locale: 'pt-PT') cardinalRules categories: #( '0' 'other' ).
	self assert: (self locale: 'pt-AO') cardinalRules categories: #( '0' 'other' )
]
