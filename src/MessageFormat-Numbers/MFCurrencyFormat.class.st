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
		'currencyText',
		'formatsWithSigns'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'private - reading' }
MFCurrencyFormat >> addSignsTo: aNumberSigns [
	"Also the signs of the other numbers of the language, because most people know only them."

	super addSignsTo: aNumberSigns.
	aNumberSigns addDecimal: super decimalSign group: super groupSign
]

{ #category : 'reading' }
MFCurrencyFormat >> amountIn: aString [

	| meaning |
	meaning := self reader meaningOf: aString.
	^ MFAmount number: meaning decimal asNumber / scale currency: (meaning name ifNil: [ currency ])
]

{ #category : 'reading' }
MFCurrencyFormat >> amountWithSignsIn: aString ifNone: aBlock [
	"The only amount that a currency with its own signs reads."

	| amounts |
	amounts := self formatsWithSigns asArray
		           collect: [ :each |
				           [ each amountIn: aString ]
					           on: MFReadError
					           do: [ nil ] ]
		           thenSelect: [ :each | each isNotNil ].
	^ amounts size = 1
		  ifTrue: [ amounts first ]
		  ifFalse: aBlock
]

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

{ #category : 'private - reading' }
MFCurrencyFormat >> expectedName [

	^ self readsNames ifTrue: [ currency ]
]

{ #category : 'private - reading' }
MFCurrencyFormat >> fillLayout: aLayout [
	"A text of mine can have any form of the currency, and my own pattern says where it stands. With the display #never it has none."

	display = #never ifFalse: [
			aLayout addCurrencyNames: (MFReadingNames currenciesOf: locale display: display foldsCase: aLayout foldsCase).
			currency ifNotNil: [
					aLayout addCurrencyNames: ((MFReadingNames foldsCase: aLayout foldsCase)
							 addText: currency name: currency rank: 1;
							 yourself) ] ].
	super fillLayout: aLayout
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
	currencyText := nil.
	formatsWithSigns := nil
]

{ #category : 'reading' }
MFCurrencyFormat >> formatsWithSigns [
	"By its code, a format for each currency that has its own decimal or group sign in the language, as the escudo in Portuguese: `5$00`."

	^ formatsWithSigns ifNil: [
			  formatsWithSigns := Dictionary new.
			  (locale sectionAt: 'currencies') keysAndValuesDo: [ :code :data |
					  ((data includesKey: 'decimal') or: [ data includesKey: 'group' ]) ifTrue: [
							  formatsWithSigns at: code put: (self copy
									   currency: code;
									   yourself) ] ].
			  formatsWithSigns ]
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

{ #category : 'private - reading' }
MFCurrencyFormat >> nameKind [

	^ 'currency'
]

{ #category : 'private' }
MFCurrencyFormat >> needsSpaceBetween: aCharacter and: aDigit [
	"Not when the character of the currency is a symbol or a space. The block 20A0 to 20CF has only signs of currencies; Unicode still adds some that Pharo does not know, such as the one of the som."

	(self symbols isDigit: aDigit) ifFalse: [ ^ false ].
	(aCharacter codePoint between: 16r20A0 and: 16r20CF) ifTrue: [ ^ false ].
	^ (#( #isCurrencySymbol: #isMathSymbol: #isModifierSymbol: #isOtherSymbol: #isSpaceSeparator: ) anySatisfy: [ :each |
		   Unicode perform: each with: aCharacter ]) not
]

{ #category : 'accessing' }
MFCurrencyFormat >> pattern [

	^ pattern ifNil: [ pattern := self findPattern ]
]

{ #category : 'copying' }
MFCurrencyFormat >> postCopy [

	super postCopy.
	formatsWithSigns := nil
]

{ #category : 'reading' }
MFCurrencyFormat >> readAmount: aString [
	"The number and its currency. Without a currency of my own I take each one that the language knows, as long as the text can mean one only."

	currency ifNotNil: [ ^ self amountIn: aString ].
	self readsNames ifFalse: [ self signalNoCurrency ].
	^ [
		  | amount |
		  amount := self amountIn: aString.
		  self formatsWithSigns at: amount currency ifPresent: [ :format | format amountIn: aString ] ifAbsent: [ amount ] ]
		  on: MFReadError
		  do: [ :error |
				  error kind = #ambiguous ifTrue: [ error pass ].
				  error return: (self amountWithSignsIn: aString ifNone: [ error pass ]) ]
]

{ #category : 'reading' }
MFCurrencyFormat >> readDecimal: aString [
	"A number without its currency says too little when nobody knows which currency it is."

	currency ifNil: [ self readsNames ifTrue: [ self signalNoCurrency ] ].
	^ super readDecimal: aString
]

{ #category : 'private - reading' }
MFCurrencyFormat >> readsNames [

	^ display ~= #never
]

{ #category : 'reading' }
MFCurrencyFormat >> signalNoCurrency [

	MFError signal:
		'Say which currency the text must have with currency:, or read it with readAmount: and a display other than #never'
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
