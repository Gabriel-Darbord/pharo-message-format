"
I choose a plural category as ICU does with two of the habits of MFIntlLocale. With `many` I try the rule of `many` before all others, so a number with a negative exponent, which fits `one` and `many`, is `many`. With `large` I see a number over 2^53 as a Float, which has lost its last digits.

```smalltalk
((MFLocale named: 'en') cardinalRules categoryOf: (MFPluralOperands from: '1'))
"">>> 'one'""
```
"
Class {
	#name : 'MFIntlPluralRules',
	#superclass : 'MFPluralRules',
	#instVars : [
		'habits'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIntlPluralRules >> categoryOf: someOperands [

	^ super categoryOf: (((habits includes: #large) and: [ someOperands i > (2 raisedTo: 53) ])
			   ifTrue: [ self roundedOperands: someOperands ]
			   ifFalse: [ someOperands ])
]

{ #category : 'accessing' }
MFIntlPluralRules >> habits: symbols [

	habits := symbols
]

{ #category : 'initialization' }
MFIntlPluralRules >> readRules: aDictionary [

	super readRules: aDictionary.
	(habits includes: #many) ifTrue: [
		categories := (categories select: [ :each | each key = 'many' ]) , (categories reject: [ :each | each key = 'many' ]) ]
]

{ #category : 'private' }
MFIntlPluralRules >> roundedOperands: someOperands [
	"The nearest Float, with the same exponent of a compact form."

	| power |
	power := 10 raisedTo: (someOperands e max: 0).
	^ MFPluralOperands integer: someOperands i asFloat truncated // power fraction: '' exponent: someOperands e
]
