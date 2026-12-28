"
I know which characters a reader takes for the digits of one numbering system, and which decimal signs, group signs and signs of an exponent can stand between them.

A language can have several signs: in Switzerland, French has a dot in amounts of money and a comma in other numbers. The first signs that I get win. Another one is added only when it has no other role yet, so a text never gets a second meaning from it.
"
Class {
	#name : 'MFNumberSigns',
	#superclass : 'Object',
	#instVars : [
		'digits',
		'decimalSigns',
		'groupSigns',
		'exponentSigns'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'initialization' }
MFNumberSigns >> addDecimal: aString group: anotherString [
	"Signs that already have a role keep it."

	decimalSigns := decimalSigns , (self withoutKnown: aString).
	groupSigns := groupSigns , (self withoutKnown: anotherString)
]

{ #category : 'initialization' }
MFNumberSigns >> addExponent: aString [

	(aString isEmpty or: [ exponentSigns includes: aString ]) ifFalse: [ exponentSigns add: aString ]
]

{ #category : 'initialization' }
MFNumberSigns >> digits: aString [
	"The ten digits, from zero."

	digits := Dictionary new.
	aString withIndexDo: [ :each :index | digits at: each put: index - 1 ]
]

{ #category : 'accessing' }
MFNumberSigns >> exponentSigns [

	^ exponentSigns
]

{ #category : 'converting' }
MFNumberSigns >> inOwnDigits: aString [
	"The text with my digits in the place of all others."

	^ aString collect: [ :each |
			  (Unicode isDecimalDigit: each)
				  ifTrue: [ digits keyAtValue: each digitValue ]
				  ifFalse: [ each ] ]
]

{ #category : 'initialization' }
MFNumberSigns >> initialize [

	super initialize.
	decimalSigns := ''.
	groupSigns := ''.
	exponentSigns := OrderedCollection new
]

{ #category : 'testing' }
MFNumberSigns >> isDecimal: aCharacterOrNil [

	^ decimalSigns includes: aCharacterOrNil
]

{ #category : 'testing' }
MFNumberSigns >> isDigit: aCharacterOrNil [

	^ digits includesKey: aCharacterOrNil
]

{ #category : 'testing' }
MFNumberSigns >> isGroup: aCharacterOrNil [

	^ groupSigns includes: aCharacterOrNil
]

{ #category : 'accessing' }
MFNumberSigns >> valueOf: aCharacterOrNil [
	"The value of a digit, or nil."

	^ digits at: aCharacterOrNil ifAbsent: [ nil ]
]

{ #category : 'private' }
MFNumberSigns >> withoutKnown: aString [
	"After the folding a sign is one character."

	^ (MFFoldedText from: aString) characters reject: [ :each | (decimalSigns includes: each) or: [ groupSigns includes: each ] ]
]
