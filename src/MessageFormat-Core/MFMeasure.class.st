"
I am a number with a unit of CLDR, such as `kilometer` or `liter-per-hour`. Give me to a message that uses `:unit`.

```
(MessageFormat locale: 'en' source: '{$way :unit unitDisplay=long} to go')
	format: { 'way' -> (MFMeasure number: 3 unit: 'kilometer') } asDictionary
"">>> '3 kilometers to go'""
```

I can also be converted:

```
((MFMeasure number: 1 unit: 'mile') asUnit: 'meter') number
"""">>> (201168/125)""""
```
"
Class {
	#name : 'MFMeasure',
	#superclass : 'Object',
	#instVars : [
		'number',
		'unit'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFMeasure class >> number: aNumber unit: aString [

	^ self new
		  setNumber: aNumber unit: aString;
		  yourself
]

{ #category : 'converting' }
MFMeasure >> asMessageValueIn: aContext [

	^ MFNumberValue
		  number: (MFDecimal from: number)
		  settings: (Dictionary with: 'unit' -> unit)
		  function: (MFFunctionRegistry standard at: 'unit')
		  context: aContext
]

{ #category : 'converting' }
MFMeasure >> asUnit: aString [
	"The same amount in another unit. The number is exact: an integer or a fraction."

	| table |
	table := MFUnitTable current.
	^ self class
		  number: ((table unitNamed: unit) convert: (MFDecimal from: number) asNumber to: (table unitNamed: aString))
		  unit: aString
]

{ #category : 'accessing' }
MFMeasure >> number [

	^ number
]

{ #category : 'printing' }
MFMeasure >> printOn: aStream [

	aStream
		print: number;
		space;
		nextPutAll: unit
]

{ #category : 'initialization' }
MFMeasure >> setNumber: aNumber unit: aString [

	number := aNumber.
	unit := aString
]

{ #category : 'accessing' }
MFMeasure >> unit [

	^ unit
]
