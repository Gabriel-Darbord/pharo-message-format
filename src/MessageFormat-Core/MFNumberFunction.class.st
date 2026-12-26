"
I am `:number`, and the parent of the other functions for numbers. `allowedValues` lists the options that I know and their values. An option with another value is reported and has no effect; an option that I do not know has no effect.

The options of the standard do not have all that the language data can do. These are mine, with a namespace as the standard asks:

- `pharo:notation`: `standard`, `compact`, `scientific`, `engineering`
- `pharo:compactDisplay`: `short` (1.2M), `long` (1.2 million)
- `pharo:numberingSystem`: a name of CLDR, such as `arab`

```
(MessageFormat locale: 'en' source: '{1234567 :number pharo:notation=compact}') format
"">>> '1.2M'""
```
"
Class {
	#name : 'MFNumberFunction',
	#superclass : 'MFFunction',
	#instVars : [
		'allowedValues'
	],
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFNumberFunction class >> standardName [

	^ 'number'
]

{ #category : 'accessing' }
MFNumberFunction >> allowedValues [

	^ allowedValues
]

{ #category : 'private' }
MFNumberFunction >> checkLimits: settings for: aCall [
	"A minimum above its maximum. The option on this function is stronger than the one that came with the operand; when both stand here, one of them is wrong."

	#( 'FractionDigits' 'SignificantDigits' ) do: [ :each |
			| minimum maximum |
			minimum := 'minimum' , each.
			maximum := 'maximum' , each.
			(settings at: minimum ifAbsent: [ 0 ]) > (settings at: maximum ifAbsent: [ 100 ]) ifTrue: [
					((aCall hasOption: minimum) and: [ aCall hasOption: maximum ]) ifTrue: [
						aCall badOption: maximum reason: ('the value is less than the one of {1}' format: { minimum }) ].
					settings removeKey: ((aCall hasOption: minimum)
							 ifTrue: [ maximum ]
							 ifFalse: [ minimum ]) ] ]
]

{ #category : 'private' }
MFNumberFunction >> checkSelection: aCall settings: settings [
	"Whether the value can choose a variant. The standard wants the option `select` to stand in the message, at the function of the selector itself: the keys that a translator writes depend on it."

	(settings includesKey: 'select') ifTrue: [
			settings removeKey: 'select'.
			aCall badOption: 'select' reason: 'it is already set by the operand'.
			^ false ].
	((aCall hasOption: 'select') and: [ (aCall isLiteral: 'select') not ]) ifTrue: [
			aCall badOption: 'select' reason: 'the value must stand in the message, not in a variable'.
			^ false ].
	^ true
]

{ #category : 'private' }
MFNumberFunction >> checkSettings: settings for: aCall [
	"Report and remove what does not go together. My subclasses have more to check."

	self checkLimits: settings for: aCall
]

{ #category : 'private' }
MFNumberFunction >> comparableNumberFor: aDecimal [
	"The number that the keys of variants are compared with."

	^ aDecimal
]

{ #category : 'accessing' }
MFNumberFunction >> discardedSettings [
	"The options of the operand that I do not take over."

	^ #(  )
]

{ #category : 'private' }
MFNumberFunction >> endFrom: operand settings: settings call: aCall [
	"The last number of a range, or nil. It comes from the option `pharo:to`, or from an operand that is a range."

	| value |
	value := aCall options at: 'pharo:to' ifAbsent: [ ^ operand end ].
	[ value := value asNumberValue ]
		on: MFBadOperand
		do: [ :error |
				aCall badOption: 'pharo:to' reason: 'the value is not a number'.
				^ nil ].
	#( 'currency' 'unit' ) do: [ :each |
			value settings at: each ifPresent: [ :own |
					(settings at: each ifAbsent: [ own ]) = own ifFalse: [
							aCall badOption: 'pharo:to' reason: ('the number has another {1}' format: { each }).
							^ nil ] ] ].
	^ value
]

{ #category : 'accessing' }
MFNumberFunction >> formatClass [

	^ MFNumberFormat
]

{ #category : 'formatting' }
MFNumberFunction >> formatFor: settings in: aContext [

	^ aContext
		  formatFor: {
				  self.
				  settings }
		  ifAbsentPut: [ self newFormatFor: settings locale: aContext locale ]
]

{ #category : 'initialization' }
MFNumberFunction >> initialize [

	super initialize.
	allowedValues := self makeAllowedValues
]

{ #category : 'private' }
MFNumberFunction >> makeAllowedValues [
	"The values of each option that I know. The names and values come from the standard."

	| digits |
	digits := 0 to: 99.
	^ {
		  ('select' -> #( #plural #ordinal #exact )).
		  ('signDisplay' -> #( #auto #always #exceptZero #negative #never )).
		  ('useGrouping' -> #( #auto #always #never #min2 )).
		  ('minimumIntegerDigits' -> digits).
		  ('minimumFractionDigits' -> digits).
		  ('maximumFractionDigits' -> digits).
		  ('minimumSignificantDigits' -> (1 to: 99)).
		  ('maximumSignificantDigits' -> (1 to: 99)).
		  ('trailingZeroDisplay' -> #( #auto #stripIfInteger )).
		  ('roundingPriority' -> #( #auto #morePrecision #lessPrecision )).
		  ('roundingIncrement' -> #( 1 2 5 10 20 25 50 100 200 250 500 1000 2000 2500 5000 )).
		  ('roundingMode' -> #( #ceil #floor #expand #trunc #halfCeil #halfFloor #halfExpand #halfTrunc #halfEven )).
		  ('pharo:notation' -> #( #standard #compact #scientific #engineering )).
		  ('pharo:compactDisplay' -> #( #short #long )) } asDictionary
]

{ #category : 'formatting' }
MFNumberFunction >> newFormatFor: settings locale: aLocale [

	| format |
	format := self formatClass locale: aLocale.
	self setters keysAndValuesDo: [ :name :setter | settings at: name ifPresent: [ :value | format perform: setter with: value ] ].
	(settings at: 'trailingZeroDisplay' ifAbsent: [ #auto ]) = #stripIfInteger ifTrue: [ format stripsZeros: true ].
	self setNotationOf: format from: settings.
	^ format
]

{ #category : 'private' }
MFNumberFunction >> numberFrom: operand settings: settings call: aCall [

	^ operand number
]

{ #category : 'private' }
MFNumberFunction >> read: aName value: aValue into: settings for: aCall [
	"Keep the value of an option when it is one of the allowed ones."

	| allowed text |
	aName = 'pharo:numberingSystem' ifTrue: [ ^ self readNumberingSystem: aValue into: settings for: aCall ].
	allowed := allowedValues at: aName ifAbsent: [ ^ self ].
	(aName = 'select' and: [ (aCall isLiteral: aName) not ]) ifTrue: [ ^ self ].
	text := aValue optionText.
	allowed
		detect: [ :each | each asString = text ]
		ifFound: [ :value | settings at: aName put: value ]
		ifNone: [ aCall badOption: aName reason: ('`{1}` is not allowed' format: { text }) ]
]

{ #category : 'private' }
MFNumberFunction >> readNumberingSystem: aValue into: settings for: aCall [

	| system |
	system := aValue optionText.
	(aCall locale data digitsOf: system)
		ifNil: [ aCall badOption: 'pharo:numberingSystem' reason: ('`{1}` is not known' format: { system }) ]
		ifNotNil: [ settings at: 'pharo:numberingSystem' put: system ]
]

{ #category : 'resolving' }
MFNumberFunction >> resolve: aCall [

	| operand settings isSelectable end value |
	operand := aCall numberOperand.
	settings := self settingsFrom: operand.
	isSelectable := self checkSelection: aCall settings: settings.
	aCall options keysAndValuesDo: [ :name :value2 |
			self
				read: name
				value: value2
				into: settings
				for: aCall ].
	self checkSettings: settings for: aCall.
	end := (self endFrom: operand settings: settings call: aCall) ifNotNil: [ :last |
		       MFNumberValue number: (self numberFrom: last settings: settings copy call: aCall) ].
	value := self
		         valueOf: (self numberFrom: operand settings: settings call: aCall)
		         settings: settings
		         from: operand
		         for: aCall.
	end ifNotNil: [ value := value rangeTo: end ].
	^ value
		  isSelectable: isSelectable;
		  yourself
]

{ #category : 'formatting' }
MFNumberFunction >> setNotationOf: aFormat from: settings [

	| notation |
	notation := settings at: 'pharo:notation' ifAbsent: [ ^ self ].
	notation = #compact ifTrue: [ ^ aFormat compact: (settings at: 'pharo:compactDisplay' ifAbsent: [ #short ]) asString ].
	notation = #standard ifTrue: [ ^ self ].
	aFormat notation: (MFScientificNotation new
			 interval: (notation = #engineering
					  ifTrue: [ 3 ]
					  ifFalse: [ 1 ]);
			 yourself)
]

{ #category : 'formatting' }
MFNumberFunction >> setters [

	^ {
		  ('signDisplay' -> #signDisplay:).
		  ('useGrouping' -> #grouping:).
		  ('minimumIntegerDigits' -> #minimumIntegerDigits:).
		  ('minimumFractionDigits' -> #minimumFractionDigits:).
		  ('maximumFractionDigits' -> #maximumFractionDigits:).
		  ('minimumSignificantDigits' -> #minimumSignificantDigits:).
		  ('maximumSignificantDigits' -> #maximumSignificantDigits:).
		  ('roundingPriority' -> #roundingPriority:).
		  ('roundingIncrement' -> #roundingIncrement:).
		  ('roundingMode' -> #roundingMode:).
		  ('pharo:numberingSystem' -> #numberingSystem:) } asDictionary
]

{ #category : 'private' }
MFNumberFunction >> settingsFrom: operand [

	| settings |
	settings := operand settings copy.
	self discardedSettings do: [ :each | settings removeKey: each ifAbsent: [ ] ].
	^ settings
]

{ #category : 'private' }
MFNumberFunction >> valueOf: aDecimal settings: settings from: operand for: aCall [
	"The object of the program goes on when its number is still the same."

	| value |
	value := MFNumberValue
		         number: aDecimal
		         settings: settings
		         function: self
		         context: aCall context.
	aDecimal == operand number ifTrue: [ value original: operand unwrap ].
	^ value
]
