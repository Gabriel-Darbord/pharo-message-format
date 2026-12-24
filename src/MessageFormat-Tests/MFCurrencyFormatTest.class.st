"
I test the class that my name starts with. The packages for conformance compare much more with ICU.
"
Class {
	#name : 'MFCurrencyFormatTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'running' }
MFCurrencyFormatTest >> format: aCurrency in: aName do: aBlock [

	| format |
	format := (MFCurrencyFormat locale: aName)
		          currency: aCurrency;
		          yourself.
	aBlock cull: format.
	^ (format format: -1234.5) copyReplaceAll: Character nbsp asString with: '_'
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testAccounting [

	self assert: (self format: 'USD' in: 'en' do: [ :format | format isAccounting: true ]) equals: '($1,234.50)'.
	self assert: (self format: 'EUR' in: 'de' do: [ :format | format isAccounting: true ]) equals: '-1.234,50_€'
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testChangeOptionsAfterUse [

	self
		assert: (self format: 'USD' in: 'en' do: [ :format |
				 format format: 1.
				 format display: #code ])
		equals: '-USD_1,234.50'
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testCompact [

	self assert: (self format: 'USD' in: 'en' do: [ :format | format compact: 'short' ]) equals: '-$1.2K'.
	self
		assert: (self format: 'USD' in: 'en' do: [ :format |
					 format
						 compact: 'short';
						 display: #name ])
		equals: '-1.2K US dollars'
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testDigitsOfTheCurrency [

	self assert: (self format: 'JPY' in: 'en' do: [ ]) equals: '-¥1,235'.
	self assert: (self format: 'KWD' in: 'en' do: [ ]) equals: '-KWD_1,234.500'.
	self assert: (self format: 'KWD' in: 'en' do: [ :format | format maximumFractionDigits: 1 ]) equals: '-KWD_1,234.5'
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testDisplays [

	| texts |
	texts := #( #symbol #narrowSymbol #code #name #never ) collect: [ :each |
		         self format: 'CAD' in: 'en' do: [ :format | format display: each ] ].
	self assert: texts equals: #( '-CA$1,234.50' '-$1,234.50' '-CAD_1,234.50' '-1,234.50 Canadian dollars'
	   '-1,234.50' )
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testSignsOfTheCurrency [
	"In the French of Switzerland an amount of money has a dot for the decimals and other numbers have a comma. The dot also counts beside the name of the currency."

	self assert: (self format: 'USD' in: 'fr-CH' do: [ :format | format display: #name ]) equals: '-1''234.50 dollars des États-Unis'
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testSignsOfTheLanguageForMoney [
	"In Austria the group sign of money is another one than in other numbers."

	self assert: (self format: 'EUR' in: 'de-AT' do: [ ]) equals: '-€_1.234,50'.
	self assert: ((MFNumberFormat locale: 'de-AT') format: 1234.5) equals: '1 234,5'
]

{ #category : 'tests' }
MFCurrencyFormatTest >> testUnknownCurrency [

	self assert: (self format: 'XQQ' in: 'fr' do: [ :format | format display: #name ]) equals: '-1 234,50 XQQ'
]
