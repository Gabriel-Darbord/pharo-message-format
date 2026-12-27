"
I write amounts in the units that fit the reader. MFUnitFormat uses me when it has a usage:

```
(MFUnitFormat locale: 'en-US') unit: 'kilometer'; usage: 'road'; format: 100
"""">>> '62 mi'""""
```

An amount can take several units. All but the last are whole numbers, and the ones that are zero are not written:

```
(MFUnitFormat locale: 'en-US') unit: 'meter'; usage: 'person-height'; display: 'long'; format: 1.8
"""">>> '5 feet, 11 inches'""""
```

Both ends of a range have the unit that fits the larger one.
"
Class {
	#name : 'MFUnitUsageFormat',
	#superclass : 'Object',
	#instVars : [
		'format',
		'usage'
	],
	#category : 'MessageFormat-Numbers-Units',
	#package : 'MessageFormat-Numbers',
	#tag : 'Units'
}

{ #category : 'private' }
MFUnitUsageFormat >> convert: aDecimal with: aPreference [
	"In the largest unit. Infinity stays infinity, or becomes zero in an inverse unit."

	| target number |
	target := aPreference units first.
	(aDecimal isFinite or: [ aDecimal special = #infinity and: [ self sourceUnit isInverseOf: target ] ]) ifFalse: [ ^ aDecimal ].
	number := self sourceUnit convert: aDecimal asNumber to: target.
	^ (number isZero and: [ aDecimal isZero ])
		  ifTrue: [ aDecimal ]
		  ifFalse: [ MFDecimal from: number ]
]

{ #category : 'accessing' }
MFUnitUsageFormat >> format: aUnitFormat usage: aString [

	format := aUnitFormat.
	usage := aString
]

{ #category : 'private' }
MFUnitUsageFormat >> format: aDecimal with: aPreference [
	"Infinity has one unit, and not feet and inches."

	^ (aPreference units size > 1 and: [ aDecimal isFinite ])
		  ifTrue: [ self formatMixed: aDecimal with: aPreference ]
		  ifFalse: [ (self formatFor: aPreference) formatDecimal: (self convert: aDecimal with: aPreference) ]
]

{ #category : 'formatting' }
MFUnitUsageFormat >> formatDecimal: aDecimal [

	^ self format: aDecimal with: (self preferenceFor: aDecimal)
]

{ #category : 'private' }
MFUnitUsageFormat >> formatFor: aPreference [

	^ format forUnit: aPreference units first name step: aPreference step
]

{ #category : 'private' }
MFUnitUsageFormat >> formatMixed: aDecimal with: aPreference [
	"The first unit that is written has the sign of the number. The last amount is rounded already."

	| lastFormat amounts written |
	lastFormat := format forUnit: aPreference units last name step: aPreference step.
	amounts := aPreference
		           amountsOf: aDecimal magnitude
		           of: self sourceUnit
		           round: [ :number | (lastFormat precision round: number negative: aDecimal isNegative) value ].
	lastFormat keepDigitsOf: amounts last.
	written := OrderedCollection new.
	aPreference units with: amounts do: [ :unit :amount |
			amount isZero ifFalse: [
					| unitFormat |
					unitFormat := unit = aPreference units last
						              ifTrue: [ lastFormat ]
						              ifFalse: [ format forWholeUnit: unit name ].
					written add: (written
							 ifEmpty: [
									 unitFormat formatDecimal: (MFDecimal from: amount * (aDecimal isNegative
												   ifTrue: [ -1 ]
												   ifFalse: [ 1 ])) ]
							 ifNotEmpty: [
									 unitFormat signDisplay: #never.
									 unitFormat formatDecimal: (MFDecimal from: amount) ]) ] ].
	written ifEmpty: [ ^ (format forWholeUnit: aPreference units first name) formatDecimal: aDecimal * 0 ].
	^ MFFormattedNumber parts: (self joinAll: written) number: written last number
]

{ #category : 'testing' }
MFUnitUsageFormat >> isKnown [
	"Whether the language has names for all the units that can come out."

	^ (self preferences preferencesFor: self sourceUnit usage: usage) allSatisfy: [ :each |
		  each units allSatisfy: [ :unit | (format forUnit: unit name step: nil) isKnown ] ]
]

{ #category : 'private' }
MFUnitUsageFormat >> joinAll: someFormattedNumbers [
	"The list has a text for each amount. Its parts take the place of the text."

	| parts remaining |
	parts := OrderedCollection new.
	remaining := someFormattedNumbers readStream.
	((MFListFormat locale: format locale)
		 type: 'unit';
		 width: format display asString;
		 partsFor: (someFormattedNumbers collect: [ :each | each text ])) do: [ :each |
			each key = #element
				ifTrue: [ parts addAll: remaining next parts ]
				ifFalse: [ parts add: each ] ].
	^ parts
]

{ #category : 'private' }
MFUnitUsageFormat >> largerOf: aDecimal and: anotherDecimal [
	"The one that is further from zero. An end that is not finite is larger than all others, in any order."

	aDecimal isFinite ifFalse: [ ^ aDecimal ].
	^ (anotherDecimal isFinite and: [ aDecimal magnitude >= anotherDecimal magnitude ])
		  ifTrue: [ aDecimal ]
		  ifFalse: [ anotherDecimal ]
]

{ #category : 'private' }
MFUnitUsageFormat >> mixedPartsFrom: aDecimal to: anotherDecimal with: aPreference [
	"Nothing is shared: `5 ft, 2 in - 6 ft, 1 in` would not be clear otherwise."

	| start end |
	start := self format: aDecimal with: aPreference.
	end := self format: anotherDecimal with: aPreference.
	(start text = end text and: [ aDecimal hasSameSignAs: anotherDecimal ]) ifTrue: [ ^ start parts ].
	^ (MFNumberRangeFormat on: format) join: start parts with: end parts isSpaced: true
]

{ #category : 'formatting' }
MFUnitUsageFormat >> partsFrom: aDecimal to: anotherDecimal [

	| preference |
	preference := self preferenceFor: (self largerOf: aDecimal and: anotherDecimal).
	preference units size > 1 ifTrue: [ ^ self mixedPartsFrom: aDecimal to: anotherDecimal with: preference ].
	^ (self formatFor: preference)
		  partsFrom: (self convert: aDecimal with: preference)
		  to: (self convert: anotherDecimal with: preference)
]

{ #category : 'private' }
MFUnitUsageFormat >> preferenceFor: aDecimal [

	^ self preferences preferenceFor: aDecimal asNumber of: self sourceUnit usage: usage
]

{ #category : 'private' }
MFUnitUsageFormat >> preferences [

	^ format locale at: #unitPreferences ifAbsentPut: [ MFUnitPreferences on: format locale ]
]

{ #category : 'private' }
MFUnitUsageFormat >> sourceUnit [

	^ self preferences table unitNamed: format unit
]
