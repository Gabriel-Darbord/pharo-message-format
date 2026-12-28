"
I choose the plural category of a number: `zero`, `one`, `two`, `few`, `many` or `other`. My rules come from CLDR. English has two categories for cardinals (1 file, 2 files) and four for ordinals (1st, 2nd, 3rd, 4th).

```
(MFLocale named: 'en') cardinalRules categoryOf: (MFPluralOperands from: '1').
"">>> 'one'""

(MFLocale named: 'en') cardinalRules categoryOf: (MFPluralOperands from: '1.0').
"">>> 'other'""

(MFLocale named: 'en') ordinalRules categoryOf: (MFPluralOperands from: '22').
"">>> 'two'""
```
"
Class {
	#name : 'MFPluralRules',
	#superclass : 'Object',
	#instVars : [
		'categories',
		'samples'
	],
	#category : 'MessageFormat-Locales-Plurals',
	#package : 'MessageFormat-Locales',
	#tag : 'Plurals'
}

{ #category : 'instance creation' }
MFPluralRules class >> from: aDictionary [
	"aDictionary has a rule of CLDR for each category but `other`."

	^ self new
		  readRules: aDictionary;
		  yourself
]

{ #category : 'accessing' }
MFPluralRules >> categories [
	"The names of the categories that the language has."

	^ (categories collect: [ :each | each key ]) , #( 'other' )
]

{ #category : 'accessing' }
MFPluralRules >> categoryOf: someOperands [

	categories do: [ :each |
			(each value anySatisfy: [ :relations | relations allSatisfy: [ :relation | relation matches: someOperands ] ]) ifTrue: [
				^ each key ] ].
	^ 'other'
]

{ #category : 'private' }
MFPluralRules >> findNumbersIn: aCategory [
	"No rule needs an integer over 111 or a second fraction digit to show that its category has two numbers."

	| found |
	found := OrderedCollection new.
	0 to: 9 do: [ :digit |
			0 to: 111 do: [ :integer |
					| fraction |
					fraction := digit = 0
						            ifTrue: [ '' ]
						            ifFalse: [ digit printString ].
					(self categoryOf: (MFPluralOperands integer: integer fraction: fraction exponent: 0)) = aCategory ifTrue: [
							found add: integer + (digit / 10).
							found size = 2 ifTrue: [ ^ found ] ] ] ].
	^ found
]

{ #category : 'initialization' }
MFPluralRules >> initialize [

	super initialize.
	samples := Dictionary new
]

{ #category : 'accessing' }
MFPluralRules >> numbersIn: aCategory [
	"The first numbers that have this category, two at most. When there is only one, a word of this category says the number itself: `two` in Arabic is always 2. In Hebrew `one` is 1 and also 0.1, and in French 0 and 1."

	^ samples at: aCategory ifAbsentPut: [ self findNumbersIn: aCategory ]
]

{ #category : 'initialization' }
MFPluralRules >> readRules: aDictionary [
	"Each category has alternatives, and each alternative relations that must all be true."

	categories := #( 'zero' 'one' 'two' 'few' 'many' ) select: [ :each | aDictionary includesKey: each ] thenCollect: [ :each |
			              each -> (((aDictionary at: each) splitOn: ' or ') collect: [ :alternative |
				               (alternative splitOn: ' and ') collect: [ :relation | MFPluralRelation from: relation ] ]) ]
]
