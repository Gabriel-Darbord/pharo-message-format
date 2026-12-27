"
I am a number pattern of CLDR, such as `#,##0.00 ¤` or `¤#,##0.00;(¤#,##0.00)`. What stands before and after the digits is a list of parts: an association of the kind and the text. The kinds are #literal, #minusSign, #plusSign, #percentSign, #perMilleSign and #currency; the text of a sign comes from the language.

```
(MFNumberPattern from: '#,##,##0.###') secondaryGroup
"""">>> 2""""
```
"
Class {
	#name : 'MFNumberPattern',
	#superclass : 'Object',
	#instVars : [
		'prefix',
		'suffix',
		'negativePrefix',
		'negativeSuffix',
		'primaryGroup',
		'secondaryGroup',
		'minimumInteger',
		'maximumInteger',
		'minimumFraction',
		'maximumFraction',
		'minimumSignificant',
		'maximumSignificant',
		'increment',
		'exponentDigits',
		'exponentPlus',
		'hasDigits'
	],
	#category : 'MessageFormat-Numbers-Patterns',
	#package : 'MessageFormat-Numbers',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFNumberPattern class >> from: aString [

	^ MFNumberPatternReader new read: aString
]

{ #category : 'accessing' }
MFNumberPattern >> approximatePrefixFor: aSign [
	"As `prefixFor:`, with the sign for a number that is not exact before the other sign: `~-3`."

	^ (self usesNegativeFor: aSign)
		  ifTrue: [ self signed: negativePrefix with: (self approximateSignsFor: aSign) ]
		  ifFalse: [ (self approximateSignsFor: aSign) , prefix ]
]

{ #category : 'private' }
MFNumberPattern >> approximateSignsFor: aSign [

	| sign |
	sign := #approximatelySign -> '~'.
	^ aSign = 0
		  ifTrue: [ { sign } ]
		  ifFalse: [
				  {
					  sign.
					  (self signFor: aSign) } ]
]

{ #category : 'accessing' }
MFNumberPattern >> approximateSuffixFor: aSign [

	^ (self usesNegativeFor: aSign)
		  ifTrue: [ self signed: negativeSuffix with: (self approximateSignsFor: aSign) ]
		  ifFalse: [ suffix ]
]

{ #category : 'initialization' }
MFNumberPattern >> beWithoutDigits [

	hasDigits := false
]

{ #category : 'initialization' }
MFNumberPattern >> exponent: digits plus: aBoolean [

	exponentDigits := digits.
	exponentPlus := aBoolean
]

{ #category : 'initialization' }
MFNumberPattern >> fraction: aMinimum to: aMaximum [

	minimumFraction := aMinimum.
	maximumFraction := aMaximum
]

{ #category : 'initialization' }
MFNumberPattern >> groups: aCollection [
	"The digits after each comma. The last group is the one next to the decimal sign."

	aCollection ifEmpty: [ ^ self ].
	primaryGroup := aCollection last.
	secondaryGroup := aCollection size > 1
		                  ifTrue: [ aCollection at: aCollection size - 1 ]
		                  ifFalse: [ primaryGroup ]
]

{ #category : 'testing' }
MFNumberPattern >> hasCurrency [

	^ prefix , suffix anySatisfy: [ :each | each key = #currency ]
]

{ #category : 'testing' }
MFNumberPattern >> hasDigits [
	"A compact pattern can be a word alone: French writes `mille` for 1000."

	^ hasDigits
]

{ #category : 'testing' }
MFNumberPattern >> hasNegative [

	^ negativePrefix isNotNil
]

{ #category : 'private' }
MFNumberPattern >> hasPlusSign [

	^ prefix , suffix anySatisfy: [ :each | each key = #plusSign ]
]

{ #category : 'initialization' }
MFNumberPattern >> increment: anInteger [

	increment := anInteger
]

{ #category : 'initialization' }
MFNumberPattern >> initialize [

	super initialize.
	prefix := suffix := #(  ).
	primaryGroup := secondaryGroup := 0.
	minimumInteger := maximumInteger := 1.
	minimumFraction := maximumFraction := 0.
	increment := 1.
	hasDigits := true
]

{ #category : 'initialization' }
MFNumberPattern >> integer: aMinimum to: aMaximum [

	minimumInteger := aMinimum.
	maximumInteger := aMaximum
]

{ #category : 'accessing' }
MFNumberPattern >> maximumFraction [

	^ maximumFraction
]

{ #category : 'accessing' }
MFNumberPattern >> minimumFraction [

	^ minimumFraction
]

{ #category : 'accessing' }
MFNumberPattern >> minimumInteger [

	^ minimumInteger
]

{ #category : 'initialization' }
MFNumberPattern >> negativePrefix: somePrefixParts negativeSuffix: someSuffixParts [

	negativePrefix := somePrefixParts.
	negativeSuffix := someSuffixParts
]

{ #category : 'converting' }
MFNumberPattern >> notation [

	exponentDigits ifNil: [ ^ MFNotation new ].
	^ MFScientificNotation new
		  interval: maximumInteger;
		  integerDigits: (minimumInteger = maximumInteger ifTrue: [ minimumInteger ]);
		  minimumExponentDigits: exponentDigits;
		  exponentSign: (exponentPlus
				   ifTrue: [ #always ]
				   ifFalse: [ #auto ]);
		  yourself
]

{ #category : 'converting' }
MFNumberPattern >> precision [
	"The digits that the pattern asks for."

	minimumSignificant ifNotNil: [ ^ MFPrecision significant: minimumSignificant to: maximumSignificant ].
	exponentDigits ifNil: [ ^ (MFPrecision fraction: minimumFraction to: maximumFraction) increment: increment ].
	(minimumInteger = 0 and: [ minimumFraction = 0 ]) ifTrue: [ ^ MFPrecision significant: 1 to: maximumFraction + 1 ].
	^ MFPrecision
		  significant: (maximumInteger > minimumInteger
				   ifTrue: [ 1 ]
				   ifFalse: [ minimumInteger ]) + minimumFraction
		  to: minimumInteger + maximumFraction
]

{ #category : 'initialization' }
MFNumberPattern >> prefix: somePrefixParts suffix: someSuffixParts [

	prefix := somePrefixParts.
	suffix := someSuffixParts
]

{ #category : 'accessing' }
MFNumberPattern >> prefixFor: aSign [
	"The parts before the digits. aSign is -1 to show a minus, 1 to show a plus and 0 to show none."

	aSign = 0 ifTrue: [ ^ prefix ].
	(self usesNegativeFor: aSign) ifTrue: [ ^ self signed: negativePrefix with: { (self signFor: aSign) } ].
	(self hasPlusSign and: [ aSign = 1 ]) ifTrue: [ ^ prefix ].
	^ { (self signFor: aSign) } , prefix
]

{ #category : 'accessing' }
MFNumberPattern >> primaryGroup [
	"How many digits stand between the decimal sign and the first group sign, or 0."

	^ primaryGroup
]

{ #category : 'accessing' }
MFNumberPattern >> secondaryGroup [
	"How many digits the other groups have."

	^ secondaryGroup
]

{ #category : 'private' }
MFNumberPattern >> signFor: aSign [

	^ aSign = 1
		  ifTrue: [ #plusSign -> '+' ]
		  ifFalse: [ #minusSign -> '-' ]
]

{ #category : 'private' }
MFNumberPattern >> signed: someParts with: signs [
	"The signs take the place of the minus of the negative pattern."

	^ someParts flatCollect: [ :each |
			  each key = #minusSign
				  ifTrue: [ signs ]
				  ifFalse: [ { each } ] ]
]

{ #category : 'initialization' }
MFNumberPattern >> significant: aMinimum to: aMaximum [

	minimumSignificant := aMinimum.
	maximumSignificant := aMaximum
]

{ #category : 'accessing' }
MFNumberPattern >> suffixFor: aSign [

	^ (aSign ~= 0 and: [ self usesNegativeFor: aSign ])
		  ifTrue: [ self signed: negativeSuffix with: { (self signFor: aSign) } ]
		  ifFalse: [ suffix ]
]

{ #category : 'private' }
MFNumberPattern >> usesNegativeFor: aSign [
	"The negative pattern can write a plus only when it has a minus in its place. `(1.00)` has none."

	^ self hasNegative and: [
		  aSign = -1 or: [ self hasPlusSign not and: [ negativePrefix , negativeSuffix anySatisfy: [ :each | each key = #minusSign ] ] ] ]
]
