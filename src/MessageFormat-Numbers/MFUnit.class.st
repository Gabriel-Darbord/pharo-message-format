"
I am a unit that MFUnitTable understood: what a program needs to convert it. An amount of me is `factor` times as many base units, and `offset` is added for a temperature.

```
| units |
units := MFUnitTable current.
(units unitNamed: 'mile') convert: 5 to: (units unitNamed: 'kilometer')
"""">>> (25146/3125)""""
```

My base units stand above and below the line of a fraction: `meter` with 1 above and `second` with 1 below for a speed. They are not reduced, because a consumption in cubic meters per meter is not an area. The numbers are exact. Only pi, in the angles, is a fraction that CLDR chose.
"
Class {
	#name : 'MFUnit',
	#superclass : 'Object',
	#instVars : [
		'name',
		'factor',
		'offset',
		'scale',
		'numerator',
		'denominator',
		'systems',
		'quantity'
	],
	#category : 'MessageFormat-Numbers-Units',
	#package : 'MessageFormat-Numbers',
	#tag : 'Units'
}

{ #category : 'private' }
MFUnit >> add: powers times: anInteger to: aDictionary [

	powers keysAndValuesDo: [ :base :power | aDictionary at: base put: (aDictionary at: base ifAbsent: [ 0 ]) + (power * anInteger) ]
]

{ #category : 'private' }
MFUnit >> amountOf: aNumber [
	"My amount for one in base units."

	scale ifNil: [ ^ aNumber - offset / factor ].
	^ (scale findLast: [ :each | each <= aNumber abs ]) - 1 min: self highestDegree
]

{ #category : 'private' }
MFUnit >> baseAmountOf: aNumber [

	| degree |
	scale ifNil: [ ^ aNumber * factor + offset ].
	"The middle of the degree, as in ICU."
	degree := (aNumber abs + (1 / 2)) truncated min: self highestDegree.
	^ (scale at: degree + 1) + (scale at: degree + 2) / 2
]

{ #category : 'converting' }
MFUnit >> convert: aNumber to: aUnit [
	"The exact amount in another unit. Signal an error when the units do not measure the same."

	| amount |
	(self isConvertibleTo: aUnit) ifFalse: [
			MFError signal: ('The unit {1} cannot be converted to {2}' format: {
						 name.
						 aUnit name }) ].
	amount := self baseAmountOf: aNumber.
	(self isInverseOf: aUnit) ifFalse: [ ^ aUnit amountOf: amount ].
	^ amount isZero
		  ifTrue: [ Float infinity ]
		  ifFalse: [ aUnit amountOf: 1 / amount ]
]

{ #category : 'accessing' }
MFUnit >> denominator [
	"The base units below the line of the fraction, with their powers."

	^ denominator
]

{ #category : 'accessing' }
MFUnit >> factor [

	^ factor
]

{ #category : 'accessing' }
MFUnit >> factor: aNumber [

	factor := aNumber
]

{ #category : 'accessing' }
MFUnit >> form [
	"The base units above and below the line."

	^ {
		  numerator.
		  denominator }
]

{ #category : 'private' }
MFUnit >> highestDegree [

	^ scale size - 2
]

{ #category : 'initialization' }
MFUnit >> initialize [

	super initialize.
	factor := 1.
	offset := 0.
	numerator := Dictionary new.
	denominator := Dictionary new
]

{ #category : 'testing' }
MFUnit >> isConvertibleTo: aUnit [
	"The base units alone do not tell: a consumption in cubic meters per meter has the ones of an area."

	^ quantity = aUnit quantity and: [ self reducedForm = aUnit reducedForm or: [ self isInverseOf: aUnit ] ]
]

{ #category : 'testing' }
MFUnit >> isInverseOf: aUnit [
	"Miles per gallon and liters per kilometer say the same, one upside down. Only a fraction can do so: becquerel counts events per second, and is no other name for a duration."

	^ quantity = aUnit quantity and: [
		  (self form noneSatisfy: [ :each | each isEmpty ]) and: [ self reducedForm = aUnit reducedForm reversed ] ]
]

{ #category : 'building' }
MFUnit >> multiplyBy: aUnit power: anInteger [
	"A negative power stands after `per`."

	factor := factor * (aUnit factor raisedTo: anInteger).
	anInteger > 0
		ifTrue: [
				self add: aUnit numerator times: anInteger to: numerator.
				self add: aUnit denominator times: anInteger to: denominator ]
		ifFalse: [
				self add: aUnit numerator times: anInteger negated to: denominator.
				self add: aUnit denominator times: anInteger negated to: numerator ].
	systems := systems ifNil: [ aUnit systems ] ifNotNil: [ :own | own intersection: aUnit systems ]
]

{ #category : 'accessing' }
MFUnit >> name [

	^ name
]

{ #category : 'accessing' }
MFUnit >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MFUnit >> numerator [
	"The base units above the line of the fraction, with their powers."

	^ numerator
]

{ #category : 'accessing' }
MFUnit >> offset: aNumber [

	offset := aNumber
]

{ #category : 'printing' }
MFUnit >> printOn: aStream [

	super printOn: aStream.
	name ifNotNil: [
			aStream
				nextPut: $(;
				nextPutAll: name;
				nextPut: $) ]
]

{ #category : 'accessing' }
MFUnit >> quantity [
	"What I measure, such as `length`, or nil when CLDR has no name for it."

	^ quantity
]

{ #category : 'accessing' }
MFUnit >> quantity: aStringOrNil [

	quantity := aStringOrNil
]

{ #category : 'accessing' }
MFUnit >> reducedForm [
	"The base units, each on one side of the line only."

	| powers above below |
	powers := Dictionary new.
	self add: numerator times: 1 to: powers.
	self add: denominator times: -1 to: powers.
	above := Dictionary new.
	below := Dictionary new.
	powers keysAndValuesDo: [ :base :power |
			power > 0 ifTrue: [ above at: base put: power ].
			power < 0 ifTrue: [ below at: base put: power negated ] ].
	^ {
		  above.
		  below }
]

{ #category : 'accessing' }
MFUnit >> scale [

	^ scale
]

{ #category : 'accessing' }
MFUnit >> scale: aCollection [
	"For a unit without a factor, such as `beaufort`: the least amount of each degree in the base unit, and the end of the last degree."

	scale := aCollection
]

{ #category : 'accessing' }
MFUnit >> systems [
	"The systems of measurement that I belong to: `metric`, `uksystem`, `ussystem`."

	^ systems
]

{ #category : 'accessing' }
MFUnit >> systems: aCollection [

	systems := aCollection
]
