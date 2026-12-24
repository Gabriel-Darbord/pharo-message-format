"
I am `:integer`. I round the operand to an integer, 1.5 to 2, and this integer is the value for the choice of a variant and for later functions. The standard leaves the rounding open; I round as numbers are rounded when they are written.

```
(MessageFormat locale: 'en' source: '{4.2 :integer}') format
"""""">>> '4'""""""
```
"
Class {
	#name : 'MFIntegerFunction',
	#superclass : 'MFNumberFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFIntegerFunction class >> standardName [

	^ 'integer'
]

{ #category : 'accessing' }
MFIntegerFunction >> discardedSettings [

	^ #( 'minimumFractionDigits' 'maximumFractionDigits' 'minimumSignificantDigits' )
]

{ #category : 'private' }
MFIntegerFunction >> makeAllowedValues [

	| all |
	all := super makeAllowedValues.
	#( 'minimumFractionDigits' 'maximumFractionDigits' 'minimumSignificantDigits' 'trailingZeroDisplay' 'roundingPriority'
	   'roundingIncrement' 'roundingMode' ) do: [ :each | all removeKey: each ].
	^ all
]

{ #category : 'formatting' }
MFIntegerFunction >> newFormatFor: settings locale: aLocale [

	^ (super newFormatFor: settings locale: aLocale)
		  maximumFractionDigits: 0;
		  yourself
]

{ #category : 'private' }
MFIntegerFunction >> numberFrom: operand settings: settings call: aCall [
	"A number that is rounded to zero has no sign any more."

	| number magnitude |
	number := operand number.
	(number isFinite not or: [ number isInteger ]) ifTrue: [ ^ number ].
	magnitude := ((MFPrecision fraction: 0 to: 0)
		              mode: (settings at: 'roundingMode' ifAbsent: [ #halfExpand ]);
		              roundDecimal: number) value.
	^ MFDecimal negative: (number isNegative and: [ magnitude > 0 ]) magnitude: magnitude
]
