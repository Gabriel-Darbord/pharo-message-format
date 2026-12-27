"
I am a range of two numbers in a message, such as `3–5`. My number is the first one. I choose a variant by the plural category that the language gives to a range, and no exact key such as `1` fits me.
"
Class {
	#name : 'MFNumberRangeValue',
	#superclass : 'MFNumberValue',
	#instVars : [
		'end'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'selecting' }
MFNumberRangeValue >> category [
	"CLDR has no rules for ranges of ordinals: the end decides then."

	self isOrdinal ifFalse: [ ^ self numberFormat categoryFrom: number to: end number ].
	^ (self numberFormat formatDecimal: end number) number
		  ifNil: [ 'other' ]
		  ifNotNil: [ :digits | self numberFormat ordinalCategoryOf: digits ]
]

{ #category : 'accessing' }
MFNumberRangeValue >> end [

	^ end
]

{ #category : 'accessing' }
MFNumberRangeValue >> end: aNumberValue [

	end := aNumberValue
]

{ #category : 'selecting' }
MFNumberRangeValue >> exactKey [

	^ nil
]

{ #category : 'accessing' }
MFNumberRangeValue >> formatted [

	^ formatted ifNil: [ formatted := MFFormattedNumber parts: (self numberFormat partsFrom: number to: end number) number: nil ]
]

{ #category : 'accessing' }
MFNumberRangeValue >> optionText [
	"No option takes two numbers."

	^ nil
]

{ #category : 'accessing' }
MFNumberRangeValue >> unwrap [

	^ original ifNil: [ MFRange from: number asNumber to: end unwrap ]
]
