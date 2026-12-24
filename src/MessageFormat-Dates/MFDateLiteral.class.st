"
I am the text between two fields of a date pattern.
"
Class {
	#name : 'MFDateLiteral',
	#superclass : 'MFDatePatternItem',
	#instVars : [
		'text'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFDateLiteral class >> text: aString [

	^ self new
		  setText: aString;
		  yourself
]

{ #category : 'accessing' }
MFDateLiteral >> patternText [
	"Letters stand between quotes, because they would be fields. A quote is written twice."

	^ (text anySatisfy: [ :each | MFDatePattern isLetter: each ])
		  ifTrue: [ text printString ]
		  ifFalse: [ text printString allButFirst allButLast ]
]

{ #category : 'printing' }
MFDateLiteral >> printOn: aStream [

	aStream print: text
]

{ #category : 'initialization' }
MFDateLiteral >> setText: aString [

	text := aString
]

{ #category : 'accessing' }
MFDateLiteral >> text [

	^ text
]

{ #category : 'writing' }
MFDateLiteral >> textFor: aMoment in: aFormat [

	^ text
]
