"
I am the usual way to write a number, with all its digits. My subclasses write a part of the digits in another way: `1.2M`, `1.2E6`.
"
Class {
	#name : 'MFNotation',
	#superclass : 'Object',
	#category : 'MessageFormat-Numbers-Notations',
	#package : 'MessageFormat-Numbers',
	#tag : 'Notations'
}

{ #category : 'reading' }
MFNotation >> addPatternsOf: aFormat to: aLayout [
	"What can stand around the digits in a text of the format."

	aLayout addPattern: aFormat pattern
]

{ #category : 'accessing' }
MFNotation >> defaultGrouping [

	^ #auto
]

{ #category : 'testing' }
MFNotation >> isCompact [

	^ false
]

{ #category : 'accessing' }
MFNotation >> mostIntegerDigits [
	"How many digits can stand before the decimal sign."

	^ SmallInteger maxVal
]

{ #category : 'accessing' }
MFNotation >> patternFor: aRoundedNumber in: aFormat [
	"What stands around the digits."

	^ aFormat pattern
]

{ #category : 'rounding' }
MFNotation >> round: aDecimal for: aFormat [

	^ aFormat precision roundDecimal: aDecimal
]

{ #category : 'writing' }
MFNotation >> writeExponentOf: aRoundedNumber on: parts in: aFormat [
	"Nothing: all digits are there."

	
]
