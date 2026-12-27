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
		'categories'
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

{ #category : 'accessing' }
MFPluralRules >> onlyIntegerIn: aCategory [
	"The integer that has this category when no other one has it, or nil. In English this is 1 for `one`; in French 0 and 1 share the category."

	| found |
	found := (0 to: 111) select: [ :each | (self categoryOf: (MFPluralOperands integer: each fraction: '' exponent: 0)) = aCategory ].
	^ found size = 1 ifTrue: [ found first ]
]

{ #category : 'initialization' }
MFPluralRules >> readRules: aDictionary [
	"Each category has alternatives, and each alternative relations that must all be true."

	categories := #( 'zero' 'one' 'two' 'few' 'many' ) select: [ :each | aDictionary includesKey: each ] thenCollect: [ :each |
			              each -> (((aDictionary at: each) splitOn: ' or ') collect: [ :alternative |
				               (alternative splitOn: ' and ') collect: [ :relation | MFPluralRelation from: relation ] ]) ]
]
