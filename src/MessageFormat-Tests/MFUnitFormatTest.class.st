"
I test the class that my name starts with. The packages for conformance compare much more with ICU.
"
Class {
	#name : 'MFUnitFormatTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'running' }
MFUnitFormatTest >> format: aNumber unit: aUnit display: aDisplay in: aName [

	^ (MFUnitFormat locale: aName)
		  unit: aUnit;
		  display: aDisplay;
		  format: aNumber
]

{ #category : 'tests' }
MFUnitFormatTest >> testDisplays [

	| texts |
	texts := #( 'long' 'short' 'narrow' ) collect: [ :each |
			         self
				         format: 3
				         unit: 'kilometer'
				         display: each
				         in: 'en' ].
	self assert: texts equals: #( '3 kilometers' '3 km' '3km' )
]

{ #category : 'tests' }
MFUnitFormatTest >> testPlural [

	| texts |
	texts := #( 1 2 5 1.5 ) collect: [ :each |
			         self
				         format: each
				         unit: 'day'
				         display: 'long'
				         in: 'pl' ].
	self assert: texts equals: #( '1 dzień' '2 dni' '5 dni' '1,5 dnia' )
]

{ #category : 'tests' }
MFUnitFormatTest >> testSecondUnitWithNarrowSpace [
	"The narrow name of a henry in English has a narrow space before it, which is no part of the name."

	| texts |
	texts := #( 'kilometer-per-henry' 'kilogram-per-siemens' 'kilometer-per-hour' ) collect: [ :each |
			         self
				         format: 5
				         unit: each
				         display: 'narrow'
				         in: 'en' ].
	self assert: texts equals: #( '5km/H' '5kg/S' '5km/h' )
]

{ #category : 'tests' }
MFUnitFormatTest >> testSignWithWordThatSaysTheNumber [
	"The Arabic word for two days has no place for a sign, so minus two days has its digits."

	| texts |
	texts := #( auto 2 auto -2 always 2 ) pairsCollect: [ :sign :number |
			         (MFUnitFormat locale: 'ar')
				         unit: 'day';
				         display: 'long';
				         signDisplay: sign;
				         format: number ].
	self
		assert: texts asArray
		equals: ({ '\u064A\u0648\u0645\u0627\u0646'. '\u200E-2 \u064A\u0648\u0645'. '\u200E+2 \u064A\u0648\u0645' } collect: [ :each |
				 self unescaped: each ])
]

{ #category : 'tests' }
MFUnitFormatTest >> testUnitOfTwoParts [

	self
		assert: (self
				 format: 3
				 unit: 'liter-per-hour'
				 display: 'long'
				 in: 'en')
		equals: '3 liters per hour'.
	self
		assert: (self
				 format: 1
				 unit: 'kilometer-per-hour'
				 display: 'short'
				 in: 'de')
		equals: '1 km/h'.
	self
		assert: (self
				 format: 2
				 unit: 'gigabyte-per-acre'
				 display: 'long'
				 in: 'en')
		equals: '2 gigabytes per acre'
]

{ #category : 'tests' }
MFUnitFormatTest >> testUnitPerPair [
	"In CLDR these are kilograms per mile and per gallon, and `3 kg/mpg` would say something else."

	#( 'kilogram-per-mile-per-gallon' 'gram-per-part-per-1e6' 'gram-per-permillion' 'kilogram-per-meter-per-second' ) do: [ :each |
			| format |
			format := (MFUnitFormat locale: 'en')
				          unit: each;
				          yourself.
			self deny: format isKnown.
			self should: [ format format: 3 ] raise: MFError ].
	self
		assert: ((MFUnitFormat locale: 'en')
				 unit: 'part-per-1e6';
				 format: 3)
		equals: '3 ppm'
]

{ #category : 'tests' }
MFUnitFormatTest >> testUnknownUnit [

	self deny: ((MFUnitFormat locale: 'en') unit: 'parrot') isKnown.
	self assert: ((MFUnitFormat locale: 'en') unit: 'meter-per-day') isKnown.
	self
		should: [
				self
					format: 1
					unit: 'parrot'
					display: 'long'
					in: 'en' ]
		raise: MFError
]
