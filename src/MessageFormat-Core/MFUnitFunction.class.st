"
I am `:unit`, a draft of the standard. The unit comes from the option `unit` or from a MFMeasure. The option `usage`, which converts to the units of a country, is not supported: I report it and keep the unit.

```
(MessageFormat locale: 'en' source: '{3 :unit unit=kilometer unitDisplay=long}') format
"""""">>> '3 kilometers'""""""
```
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

	aName = 'usage' ifTrue: [ ^ aCall report: (MFUnsupportedOperation reason: 'usage: the conversion of units is not supported') ].
	aName = 'unit' ifFalse: [
			^ super
				  read: aName
				  value: aValue
				  into: settings
				  for: aCall ].
	self readUnit: aValue optionText into: settings for: aCall
]

{ #category : 'private' }
MFUnitFunction >> readUnit: aString into: settings for: aCall [

	(self isUnit: aString) ifFalse: [ ^ aCall badOption: 'unit' reason: ('`{1}` is not the name of a unit' format: { aString }) ].
	(settings at: 'unit' ifAbsent: [ aString ]) = aString ifFalse: [
		^ aCall badOption: 'unit' reason: 'the number already has another unit' ].
	settings at: 'unit' put: aString
]
