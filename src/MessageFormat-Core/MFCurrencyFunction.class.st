"
I am `:currency`. The currency comes from the option `currency` or from a MFAmount; the message cannot change the one of a MFAmount.

```
(MessageFormat locale: 'en' source: '{1234.5 :currency currency=EUR}') format
"""""">>> '€1,234.50'""""""
```
"
Class {
	#name : 'MFCurrencyFunction',
	#superclass : 'MFNumberFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFCurrencyFunction class >> standardName [

	^ 'currency'
]

{ #category : 'private' }
MFCurrencyFunction >> checkSelection: aCall settings: settings [

	^ false
]

{ #category : 'accessing' }
MFCurrencyFunction >> discardedSettings [

	^ #( 'select' )
]

{ #category : 'accessing' }
MFCurrencyFunction >> formatClass [

	^ MFCurrencyFormat
]

{ #category : 'private' }
MFCurrencyFunction >> isCurrency: aString [
	"Three letters. Whether there is such a currency is not checked: new ones appear before the data knows them."

	^ aString isNotNil and: [ aString size = 3 and: [ aString allSatisfy: [ :each | each isLetter and: [ each asInteger < 128 ] ] ] ]
]

{ #category : 'private' }
MFCurrencyFunction >> makeAllowedValues [

	| all |
	all := super makeAllowedValues.
	#( 'select' 'signDisplay' 'minimumFractionDigits' 'maximumFractionDigits' ) do: [ :each | all removeKey: each ].
	^ all
		  at: 'currencySign' put: #( #standard #accounting );
		  at: 'currencyDisplay' put: #( #symbol #narrowSymbol #name #code #never );
		  at: 'fractionDigits' put: #( #auto ) , (0 to: 99);
		  yourself
]

{ #category : 'formatting' }
MFCurrencyFunction >> newFormatFor: settings locale: aLocale [

	| format |
	format := super newFormatFor: settings locale: aLocale.
	format
		currency: (settings at: 'currency');
		display: (settings at: 'currencyDisplay' ifAbsent: [ #symbol ]);
		isAccounting: (settings at: 'currencySign' ifAbsent: [ #standard ]) = #accounting.
	settings at: 'fractionDigits' ifPresent: [ :digits |
			digits = #auto
				ifTrue: [ self setFraction: nil of: format ]
				ifFalse: [ self setFraction: digits of: format ] ].
	^ format
]

{ #category : 'private' }
MFCurrencyFunction >> numberFrom: operand settings: settings call: aCall [

	settings at: 'currency' ifAbsent: [ MFBadOperand signal: 'The function needs an amount with a currency, or the option currency' ].
	^ operand number
]

{ #category : 'private' }
MFCurrencyFunction >> read: aName value: aValue into: settings for: aCall [

	| currency |
	aName = 'currency' ifFalse: [
			^ super
				  read: aName
				  value: aValue
				  into: settings
				  for: aCall ].
	currency := aValue optionText.
	(self isCurrency: currency) ifFalse: [
		^ aCall badOption: aName reason: ('`{1}` is not a code of three letters' format: { currency }) ].
	currency := currency asUppercase.
	(settings at: aName ifAbsent: [ currency ]) = currency ifFalse: [
		^ aCall badOption: aName reason: 'the amount already has another currency' ].
	settings at: aName put: currency
]

{ #category : 'private' }
MFCurrencyFunction >> setFraction: anIntegerOrNil of: aFormat [

	aFormat
		minimumFractionDigits: anIntegerOrNil;
		maximumFractionDigits: anIntegerOrNil
]
