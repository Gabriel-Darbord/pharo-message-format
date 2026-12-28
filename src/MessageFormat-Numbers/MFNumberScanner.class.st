"
I read the digits that start at one place of a text, with the group signs, the decimal sign and the exponent between them. I answer all places where the number can end, each with the exact number up to there: in `5.` the dot can be the decimal sign, or the first character of what follows.

A group sign must be where the language writes it. Without this rule `1,23` would be 123 in English, and the user means perhaps 1.23.
"
Class {
	#name : 'MFNumberScanner',
	#superclass : 'Object',
	#instVars : [
		'reading',
		'text',
		'signs',
		'layout',
		'position',
		'results'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFNumberScanner class >> for: aReading signs: aNumberSigns in: aFoldedText at: anInteger [
	"The text is the one of the reading, or its beginning."

	^ self new
		  setReading: aReading
		  signs: aNumberSigns
		  text: aFoldedText
		  position: anInteger;
		  yourself
]

{ #category : 'private' }
MFNumberScanner >> addExponentAt: anInteger for: aNumber [

	| before sign digits exponent |
	before := position.
	position := anInteger.
	sign := text at: position.
	('+-' includes: sign) ifTrue: [ position := position + 1 ].
	digits := self scanDigits.
	digits ifNotEmpty: [
			exponent := Integer readFrom: digits.
			exponent > MFDecimal maximumExponent
				ifTrue: [ reading note: #exponent at: anInteger ]
				ifFalse: [
						results add: position -> (aNumber * (10 raisedTo: (sign = $-
									   ifTrue: [ exponent negated ]
									   ifFalse: [ exponent ]))) ] ].
	position := before
]

{ #category : 'private' }
MFNumberScanner >> addInteger: integerDigits fraction: fractionDigits [

	| digits number |
	digits := integerDigits , fractionDigits.
	number := (Integer readFrom: digits) / (10 raisedTo: fractionDigits size).
	results add: position -> number.
	signs exponentSigns do: [ :each | (text has: each at: position) ifTrue: [ self addExponentAt: position + each size for: number ] ]
]

{ #category : 'private' }
MFNumberScanner >> noteSeparator [
	"What stands here between digits, and is not where a group sign can be."

	| character |
	character := signs signAt: position in: text.
	((character = Character space or: [ signs isGroup: character ]) and: [
		 signs isDigit: (text at: (text skipSpacesFrom: position + 1)) ]) ifTrue: [ reading note: #group at: position ]
]

{ #category : 'scanning' }
MFNumberScanner >> numbers [
	"Associations from the position after the number to the number."

	| integer fraction |
	integer := self scanInteger.
	integer ifNotEmpty: [ self addInteger: integer fraction: '' ].
	(signs isDecimal: (signs signAt: position in: text)) ifTrue: [
			position := position + 1.
			fraction := self scanDigits.
			fraction ifNotEmpty: [ self noteSeparator ].
			(integer isEmpty and: [ fraction isEmpty ]) ifFalse: [ self addInteger: integer fraction: fraction ] ].
	(layout isDigit: (text at: position)) ifTrue: [ reading note: #digits at: position ].
	^ results
]

{ #category : 'scanning' }
MFNumberScanner >> scanDigits [
	"The digits from here on, as the ones of ASCII."

	^ String streamContents: [ :stream |
			  | value |
			  [ (value := signs valueOf: (text at: position)) isNotNil ] whileTrue: [
					  stream nextPut: (Character digitValue: value).
					  position := position + 1 ] ]
]

{ #category : 'scanning' }
MFNumberScanner >> scanInteger [
	"The integer digits without their group signs. When the groups are wrong, only the first digits count, and the sign after them can still be part of a name. What follows the last group is then no mistake of its own."

	| runs places sign wrong |
	runs := OrderedCollection with: self scanDigits.
	runs first ifEmpty: [ ^ '' ].
	places := OrderedCollection new.
	sign := signs signAt: position in: text.
	(signs isGroup: sign) ifTrue: [
			[ (signs signAt: position in: text) = sign and: [ signs isDigit: (text at: position + 1) ] ] whileTrue: [
					places add: position.
					position := position + 1.
					runs add: self scanDigits ] ].
	wrong := self wrongGroupIn: runs.
	wrong = 0 ifTrue: [
			self noteSeparator.
			^ '' join: runs ].
	reading note: #group at: (places at: wrong).
	position := places first.
	^ runs first
]

{ #category : 'initialization' }
MFNumberScanner >> setReading: aReading signs: aNumberSigns text: aFoldedText position: anInteger [

	reading := aReading.
	text := aFoldedText.
	layout := aReading layout.
	signs := aNumberSigns.
	position := anInteger.
	results := OrderedCollection new
]

{ #category : 'private' }
MFNumberScanner >> wrongGroupIn: runs [
	"The number of the first group sign with too few or too many digits beside it, or 0. A zero at the start needs a format that writes such zeros: 0,123 is rather a decimal number of another language."

	| sizes |
	runs size = 1 ifTrue: [ ^ 0 ].
	sizes := layout groupSizes.
	(runs first size > sizes last or: [ runs first first = $0 and: [ (runs sumNumbers: #size) > layout minimumIntegerDigits ] ])
		ifTrue: [ ^ 1 ].
	2 to: runs size do: [ :index |
			(runs at: index) size = (index = runs size
				 ifTrue: [ sizes first ]
				 ifFalse: [ sizes last ]) ifFalse: [ ^ index - 1 ] ].
	^ 0
]
