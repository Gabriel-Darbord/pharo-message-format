"
I write an amount of money. The currency is a code of three letters. The display is #symbol, #narrowSymbol, #code, #name, or #never for the number alone, with the digits that the currency has.

```
(MFCurrencyFormat locale: 'en') currency: 'EUR'; format: 1234.5
"""">>> '€1,234.50'""""

(MFCurrencyFormat locale: 'en') currency: 'JPY'; display: #name; format: 1234.5
"""">>> '1,235 Japanese yen'""""
```
"
Class {
	#name : 'MFCurrencyFormat',
	#superclass : 'MFNumberFormat',
	#instVars : [
		'currency',
		'display',
		'isAccounting',
		'currencyText'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'accessing' }
MFCurrencyFormat >> compactPatterns [
	"There are no long patterns with a currency: `1.2 million dollars` has the name of the currency around the number."

	^ self writesSign
		  ifTrue: [ self symbols compactPatternsAt: #( 'currency' 'short' ) ]
		  ifFalse: [ super compactPatterns ]
]

{ #category : 'settings' }
MFCurrencyFormat >> currency: aString [

	currency := aString asUppercase.
	self forgetPattern
]

{ #category : 'private' }
MFCurrencyFormat >> data [
	"What the language says about the currency."

	^ (locale sectionAt: 'currencies') at: currency ifAbsent: [ Dictionary new ]
]

{ #category : 'private' }
MFCurrencyFormat >> decimalSign [

	^ self data at: 'decimal' ifAbsent: [ self symbols symbolAt: 'currencyDecimal' ifAbsent: [ super decimalSign ] ]
]

{ #category : 'private' }
MFCurrencyFormat >> defaultMaximumFraction [

	^ self fractionDigits
]

{ #category : 'private' }
MFCurrencyFormat >> defaultMinimumFraction [

	^ self fractionDigits
]

{ #category : 'settings' }
MFCurrencyFormat >> display: aSymbol [

	display := aSymbol.
	self forgetPattern
]

{ #category : 'private' }
MFCurrencyFormat >> findCurrencyText [

	| symbol |
	display = #code ifTrue: [ ^ currency ].
	symbol := self data at: 'symbol' ifAbsent: [ currency ].
	^ display = #narrowSymbol
		  ifTrue: [ self data at: 'narrow' ifAbsent: [ symbol ] ]
		  ifFalse: [ symbol ]
]

{ #category : 'private' }
MFCurrencyFormat >> findPattern [

	| kind |
	display = #name ifTrue: [ ^ self symbols patternAt: #( 'decimal' ) ].
	self data at: 'pattern' ifPresent: [ :text | self writesSign ifTrue: [ ^ MFNumberPattern from: text ] ].
	kind := isAccounting
		        ifTrue: [ 'accounting' ]
		        ifFalse: [ 'standard' ].
	display = #never ifTrue: [ kind := kind , '-none' ].
	^ self symbols
		  patternAt: {
				  'currency'.
				  kind }
		  ifAbsent: [ self symbols patternAt: #( 'currency' 'standard' ) ]
]

{ #category : 'private' }
MFCurrencyFormat >> forgetPattern [

	super forgetPattern.
	currencyText := nil
]

{ #category : 'accessing' }
MFCurrencyFormat >> fractionDigits [
	"2 for the euro, 0 for the yen."

	| all |
	all := locale data supplementalAt: 'currencies'.
	^ (all at: currency ifAbsent: [ all at: 'DEFAULT' ]) first
]

{ #category : 'private' }
MFCurrencyFormat >> groupSign [

	^ self data at: 'group' ifAbsent: [ self symbols symbolAt: 'currencyGroup' ifAbsent: [ super groupSign ] ]
]

{ #category : 'initialization' }
MFCurrencyFormat >> initialize [

	super initialize.
	display := #symbol.
	isAccounting := false
]

{ #category : 'settings' }
MFCurrencyFormat >> isAccounting: aBoolean [
	"Whether negative amounts are written as accountants do, in many languages between parentheses."

	isAccounting := aBoolean.
	self forgetPattern
]

{ #category : 'private' }
MFCurrencyFormat >> join: aPrefix with: digits with: aSuffix [
	"A code next to a digit gets a space, as in `USD 1`. A sign such as `$` gets none. All languages of CLDR have this same rule."

	| result |
	digits ifEmpty: [ ^ aPrefix , aSuffix ].
	result := OrderedCollection withAll: aPrefix.
	(aPrefix isNotEmpty and: [
		 aPrefix last key = #currency and: [ self needsSpaceBetween: aPrefix last value last and: digits first value first ] ]) ifTrue: [
		result add: self space ].
	result addAll: digits.
	(aSuffix isNotEmpty and: [
		 aSuffix first key = #currency and: [ self needsSpaceBetween: aSuffix first value first and: digits last value last ] ])
		ifTrue: [ result add: self space ].
	result addAll: aSuffix.
	^ result
]

{ #category : 'private' }
MFCurrencyFormat >> nameFor: aCategory [

	^ self data at: aCategory ifAbsent: [ self data at: 'other' ifAbsent: [ self data at: 'name' ifAbsent: [ currency ] ] ]
]

{ #category : 'private' }
MFCurrencyFormat >> needsSpaceBetween: aCharacter and: aDigit [
	"Not when the character of the currency is a symbol or a space. The block 20A0 to 20CF has only signs of currencies; Unicode still adds some that Pharo does not know, such as the one of the som."

	(Unicode isDecimalDigit: aDigit) ifFalse: [ ^ false ].
	(aCharacter codePoint between: 16r20A0 and: 16r20CF) ifTrue: [ ^ false ].
	^ (#( #isCurrencySymbol: #isMathSymbol: #isModifierSymbol: #isOtherSymbol: #isSpaceSeparator: ) anySatisfy: [ :each |
		   Unicode perform: each with: aCharacter ]) not
]

{ #category : 'accessing' }
MFCurrencyFormat >> pattern [

	^ pattern ifNil: [ pattern := self findPattern ]
]

{ #category : 'private' }
MFCurrencyFormat >> space [

	^ #literal -> Character nbsp asString
]

{ #category : 'private' }
MFCurrencyFormat >> textFor: aKind [

	^ aKind = #currency
		  ifTrue: [ currencyText ifNil: [ currencyText := self findCurrencyText ] ]
		  ifFalse: [ super textFor: aKind ]
]

{ #category : 'private' }
MFCurrencyFormat >> wrapperFor: aCategory [

	| forms text |
	display = #name ifFalse: [ ^ nil ].
	forms := self symbols at: #( 'currency' 'names' ) ifAbsent: [ Dictionary new ].
	text := forms at: aCategory ifAbsent: [ forms at: 'other' ifAbsent: [ '{0} {1}' ] ].
	^ text copyReplaceAll: '{1}' with: (self nameFor: aCategory)
]

{ #category : 'private' }
MFCurrencyFormat >> wrapperKind [

	^ #currency
]

{ #category : 'private' }
MFCurrencyFormat >> writesSign [
	"Whether a sign or code of the currency stands at the number, and not its name."

	^ display ~= #name and: [ display ~= #never ]
]
