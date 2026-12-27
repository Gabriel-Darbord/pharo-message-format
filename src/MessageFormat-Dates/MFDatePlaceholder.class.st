"
I am `{0}`, `{1}` or `{2}` in a pattern that joins two other ones, such as `{1} 'at' {0}`.
"
Class {
	#name : 'MFDatePlaceholder',
	#superclass : 'MFDatePatternItem',
	#instVars : [
		'number'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFDatePlaceholder class >> number: anInteger [

	^ self new
		  setNumber: anInteger;
		  yourself
]

{ #category : 'testing' }
MFDatePlaceholder >> isPlaceholder: anInteger [

	^ number = anInteger
]

{ #category : 'accessing' }
MFDatePlaceholder >> patternText [

	^ self printString
]

{ #category : 'printing' }
MFDatePlaceholder >> printOn: aStream [

	aStream
		nextPut: ${;
		print: number;
		nextPut: $}
]

{ #category : 'adapting' }
MFDatePlaceholder >> replacedIn: patterns [

	^ (patterns at: number + 1) items
]

{ #category : 'initialization' }
MFDatePlaceholder >> setNumber: anInteger [

	number := anInteger
]

{ #category : 'writing' }
MFDatePlaceholder >> textFor: aMoment in: aFormat [
	"I am replaced before a date is written."

	^ ''
]
