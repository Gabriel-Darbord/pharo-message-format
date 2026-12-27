"
I am one line of the preferences of a region: the units that it uses for amounts from `least` on. Most often it is one unit. A person is 5 feet and 11 inches tall, and that takes two. The amounts are rounded to a multiple of `step` when CLDR has one.

MFUnitPreferences makes me.
"
Class {
	#name : 'MFUnitPreference',
	#superclass : 'Object',
	#instVars : [
		'units',
		'least',
		'step'
	],
	#category : 'MessageFormat-Numbers-Units',
	#package : 'MessageFormat-Numbers',
	#tag : 'Units'
}

{ #category : 'converting' }
MFUnitPreference >> amountsOf: aNumber of: aUnit [
	"A positive amount in each of my units. All but the last are integers."

	| rest result |
	result := OrderedCollection new.
	rest := aUnit convert: aNumber to: units first.
	units overlappingPairsDo: [ :unit :next |
			result add: rest truncated.
			rest := unit convert: rest fractionPart to: next ].
	result add: rest.
	^ result asArray
]

{ #category : 'converting' }
MFUnitPreference >> amountsOf: aNumber of: aUnit round: aBlock [
	"The amounts with the last one rounded by aBlock. A rounding up can fill the next larger unit: 5 feet and 11.99 inches are 6 feet."

	| amounts total |
	amounts := self amountsOf: aNumber of: aUnit.
	total := aBlock value: amounts last.
	units allButLast with: amounts allButLast do: [ :unit :amount | total := total + (unit convert: amount to: units last) ].
	^ self amountsOf: total of: units last
]

{ #category : 'testing' }
MFUnitPreference >> belongsTo: aSystem [

	^ units allSatisfy: [ :each | each systems includes: aSystem ]
]

{ #category : 'testing' }
MFUnitPreference >> fits: aNumber of: aUnit [
	"Whether the amount is large enough, with or without a minus."

	^ (aUnit convert: aNumber to: units first) abs >= least
]

{ #category : 'initialization' }
MFUnitPreference >> initialize [

	super initialize.
	least := 0
]

{ #category : 'accessing' }
MFUnitPreference >> least: aNumber [

	least := aNumber
]

{ #category : 'printing' }
MFUnitPreference >> printOn: aStream [

	super printOn: aStream.
	units ifNotNil: [
			aStream
				nextPut: $(;
				nextPutAll: ('-and-' join: (units collect: [ :each | each name ]));
				nextPut: $) ]
]

{ #category : 'accessing' }
MFUnitPreference >> step [
	"The amounts are rounded to a multiple of it. When it is nil, they are rounded to an integer, or to two digits when the integer has one."

	^ step
]

{ #category : 'accessing' }
MFUnitPreference >> step: anIntegerOrNil [

	step := anIntegerOrNil
]

{ #category : 'accessing' }
MFUnitPreference >> units [

	^ units
]

{ #category : 'accessing' }
MFUnitPreference >> units: aCollection [
	"Units of the same kind, the largest first."

	units := aCollection
]
