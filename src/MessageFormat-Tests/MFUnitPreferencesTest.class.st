"
I test the class that my name starts with. MFUnitConformanceTest compares much more with the tests of CLDR.
"
Class {
	#name : 'MFUnitPreferencesTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
MFUnitPreferencesTest >> testAmounts [
	"A minus does not matter for the choice, and an amount that is not finite has the largest unit."

	self
		assert: (self
				 unitsFor: -300
				 of: 'meter'
				 usage: 'road'
				 in: 'fr')
		equals: #( 'meter' ).
	self
		assert: (self
				 unitsFor: -3000
				 of: 'meter'
				 usage: 'road'
				 in: 'fr')
		equals: #( 'kilometer' ).
	self
		assert: (self
				 unitsFor: 0
				 of: 'meter'
				 usage: 'road'
				 in: 'fr')
		equals: #( 'meter' ).
	self
		assert: (self
				 unitsFor: Float infinity
				 of: 'meter'
				 usage: 'road'
				 in: 'fr')
		equals: #( 'kilometer' ).
	self
		assert: (self
				 unitsFor: Float nan
				 of: 'meter'
				 usage: 'road'
				 in: 'fr')
		equals: #( 'kilometer' )
]

{ #category : 'tests' }
MFUnitPreferencesTest >> testChoicesOfTheReader [

	self
		assert: (self
				 unitsFor: 20
				 of: 'celsius'
				 usage: 'weather'
				 in: 'en-US-u-mu-celsius')
		equals: #( 'celsius' ).
	self
		assert: (self
				 unitsFor: 20
				 of: 'celsius'
				 usage: 'weather'
				 in: 'en-US-u-mu-newton')
		equals: #( 'fahrenheit' ).
	self
		assert: (self
				 unitsFor: 5000
				 of: 'meter'
				 usage: 'road'
				 in: 'en-US-u-ms-metric')
		equals: #( 'kilometer' ).
	self
		assert: (self
				 unitsFor: 5000
				 of: 'meter'
				 usage: 'road'
				 in: 'en-US-u-rg-frzzzz')
		equals: #( 'kilometer' ).
	self
		assert: (self
				 unitsFor: 5000
				 of: 'meter'
				 usage: 'road'
				 in: 'en-US-u-rg-abzzzz')
		equals: #( 'mile' )
]

{ #category : 'tests' }
MFUnitPreferencesTest >> testKnownUsages [

	| preferences road |
	preferences := MFUnitPreferences on: (MFLocale named: 'en').
	road := preferences table unitNamed: 'meter'.
	self assert: (preferences knowsUsage: 'fluid').
	self deny: (preferences knowsUsage: 'parrot').
	self assert: (preferences knowsUsage: 'road' for: road).
	self assert: (preferences knowsUsage: 'road-sign' for: road).
	self deny: (preferences knowsUsage: 'fluid' for: road)
]

{ #category : 'tests' }
MFUnitPreferencesTest >> testRegions [

	self
		assert: (self
				 unitsFor: 5000
				 of: 'meter'
				 usage: 'road'
				 in: 'en')
		equals: #( 'mile' ).
	self
		assert: (self
				 unitsFor: 5000
				 of: 'meter'
				 usage: 'road'
				 in: 'en-IN')
		equals: #( 'kilometer' ).
	self
		assert: (self
				 unitsFor: 50000
				 of: 'meter'
				 usage: 'road'
				 in: 'sv')
		equals: #( 'mile-scandinavian' ).
	self
		assert: (self
				 unitsFor: 5000
				 of: 'meter'
				 usage: 'road'
				 in: 'en-001')
		equals: #( 'kilometer' )
]

{ #category : 'tests' }
MFUnitPreferencesTest >> testSystemThatTheRegionHas [
	"The Scandinavian mile is a metric unit, so asking for them changes nothing."

	self
		assert: (self
				 unitsFor: 50000
				 of: 'meter'
				 usage: 'road'
				 in: 'sv-u-ms-metric')
		equals: #( 'mile-scandinavian' )
]

{ #category : 'tests' }
MFUnitPreferencesTest >> testUsages [
	"An unknown one is part of a wider one, and all are part of `default`."

	self
		assert: (self
				 unitsFor: 1.8
				 of: 'meter'
				 usage: 'person-height'
				 in: 'en')
		equals: #( 'foot' 'inch' ).
	self
		assert: (self
				 unitsFor: 1.8
				 of: 'meter'
				 usage: 'person-height-child'
				 in: 'en')
		equals: #( 'foot' 'inch' ).
	self
		assert: (self
				 unitsFor: 1.8
				 of: 'meter'
				 usage: 'person-width'
				 in: 'en')
		equals: #( 'inch' ).
	self
		assert: (self
				 unitsFor: 180
				 of: 'second'
				 usage: 'tv-program'
				 in: 'en')
		equals: (self
				 unitsFor: 180
				 of: 'second'
				 usage: 'media'
				 in: 'en')
]

{ #category : 'private' }
MFUnitPreferencesTest >> unitsFor: aNumber of: aUnit usage: aUsage in: aName [

	| preferences |
	preferences := MFUnitPreferences on: (MFLocale named: aName).
	^ (preferences preferenceFor: aNumber of: (preferences table unitNamed: aUnit) usage: aUsage) units collect: [ :each | each name ]
]
