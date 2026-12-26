"
I am `:unit`, a draft of the standard. The unit comes from the option `unit` or from a MFMeasure.

```
(MessageFormat locale: 'en' source: '{3 :unit unit=kilometer unitDisplay=long}') format
"""">>> '3 kilometers'""""
```

The option `usage` converts to the unit that fits the reader. Its values are the ones of CLDR, such as `road`, `person-height` or `weather`:

```
(MessageFormat locale: 'en-US' source: '{3 :unit unit=kilometer usage=road}') format
"""">>> '1.9 mi'""""
```

When a usage has no meaning for the unit, I report it and keep the unit.
"
Class {
	#name : 'MFUnitFunction',
	#superclass : 'MFNumberFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFUnitFunction class >> standardName [

	^ 'unit'
]

{ #category : 'private' }
MFUnitFunction >> checkSelection: aCall settings: settings [

	^ false
]

{ #category : 'private' }
MFUnitFunction >> checkSettings: settings for: aCall [

	super checkSettings: settings for: aCall.
	(settings includesKey: 'usage') ifTrue: [ self checkUsage: settings for: aCall ]
]

{ #category : 'private' }
MFUnitFunction >> checkUsage: settings for: aCall [
	"Without a conversion the unit stays, as the standard says."

	| preferences |
	settings at: 'unit' ifAbsent: [ ^ self ].
	preferences := MFUnitPreferences on: aCall locale.
	[
		| unit |
		unit := preferences table unitNamed: (settings at: 'unit').
		(preferences knowsUsage: (settings at: 'usage') for: unit) ifFalse: [
				MFError signal: ('The usage `{1}` is not one of the unit `{2}`' format: {
							 (settings at: 'usage').
							 unit name }) ].
		(self formatFor: settings in: aCall context) isKnown ifFalse: [
			MFError signal: ('The data has no name for what `{1}` is converted to' format: { unit name }) ] ]
		on: MFError
		do: [ :error |
				settings removeKey: 'usage'.
				aCall report: (MFUnsupportedOperation reason: error messageText) ]
]

{ #category : 'accessing' }
MFUnitFunction >> discardedSettings [

	^ #( 'select' )
]

{ #category : 'accessing' }
MFUnitFunction >> formatClass [

	^ MFUnitFormat
]

{ #category : 'private' }
MFUnitFunction >> isUnit: aString [
	"The form of a name of CLDR, such as `liter-per-100-kilometer`."

	^ aString isNotNil and: [
			  aString isNotEmpty and: [
				  aString allSatisfy: [ :each | (each between: $a and: $z) or: [ (each between: $0 and: $9) or: [ each = $- ] ] ] ] ]
]

{ #category : 'private' }
MFUnitFunction >> makeAllowedValues [

	| all |
	all := super makeAllowedValues.
	#( 'select' 'trailingZeroDisplay' ) do: [ :each | all removeKey: each ].
	^ all
		  at: 'unitDisplay' put: #( #short #narrow #long );
		  yourself
]

{ #category : 'formatting' }
MFUnitFunction >> newFormatFor: settings locale: aLocale [

	^ (super newFormatFor: settings locale: aLocale)
		  unit: (settings at: 'unit');
		  usage: (settings at: 'usage' ifAbsent: [ nil ]);
		  display: (settings at: 'unitDisplay' ifAbsent: [ #short ]) asString;
		  yourself
]

{ #category : 'private' }
MFUnitFunction >> numberFrom: operand settings: settings call: aCall [

	settings at: 'unit' ifAbsent: [ MFBadOperand signal: 'The function needs a number with a unit, or the option unit' ].
	(self formatFor: settings in: aCall context) isKnown ifFalse: [
		MFUnsupportedOperation signal: ('The data has no name for the unit `{1}`' format: { (settings at: 'unit') }) ].
	^ operand number
]

{ #category : 'private' }
MFUnitFunction >> read: aName value: aValue into: settings for: aCall [

	aName = 'unit' ifTrue: [ ^ self readUnit: aValue optionText into: settings for: aCall ].
	aName = 'usage' ifTrue: [ ^ self readUsage: aValue optionText into: settings for: aCall ].
	super
		read: aName
		value: aValue
		into: settings
		for: aCall
]

{ #category : 'private' }
MFUnitFunction >> readUnit: aString into: settings for: aCall [

	(self isUnit: aString) ifFalse: [ ^ aCall badOption: 'unit' reason: ('`{1}` is not the name of a unit' format: { aString }) ].
	(settings at: 'unit' ifAbsent: [ aString ]) = aString ifFalse: [
		^ aCall badOption: 'unit' reason: 'the number already has another unit' ].
	settings at: 'unit' put: aString
]

{ #category : 'private' }
MFUnitFunction >> readUsage: aString into: settings for: aCall [

	((MFUnitPreferences on: aCall locale) knowsUsage: aString) ifFalse: [
		^ aCall badOption: 'usage' reason: ('`{1}` is not known' format: { aString }) ].
	settings at: 'usage' put: aString
]
