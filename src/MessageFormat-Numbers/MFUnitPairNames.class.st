"
I find the units that a text puts together from two names, such as `liter-per-hour` in `3 liters per hour`. So I know each unit that two names can make, and need no list of them.

- `names` has the names of the first unit.
- `perTexts` are the texts for the second unit, which stand around the number with its first unit. They are kept by the text before and the text after.

"
Class {
	#name : 'MFUnitPairNames',
	#superclass : 'Object',
	#instVars : [
		'names',
		'perTexts'
	],
	#category : 'MessageFormat-Numbers-Reading',
	#package : 'MessageFormat-Numbers',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
MFUnitPairNames class >> of: someReadingNames [

	^ self new
		  setNames: someReadingNames;
		  yourself
]

{ #category : 'private' }
MFUnitPairNames >> addMeanings: meanings per: units to: aCollection [

	(meanings reject: [ :each | self isPair: each name ]) do: [ :each |
			units keysAndValuesDo: [ :name :rank |
					aCollection add: (MFNumberMeaning
							 decimal: each decimal
							 name: (self nameOf: each name per: name)
							 rank: (rank max: each rank)
							 place: each place) ] ]
]

{ #category : 'adding' }
MFUnitPairNames >> addUnit: aName forms: aDictionary pattern: aStringOrNil rank: anInteger [
	"The unit as the second one of a pair. A unit that is already a pair is none: `3 kg/mpg` are kilograms per (mile per gallon), but in CLDR `kilogram-per-mile-per-gallon` are kilograms per mile and per gallon."

	| name text index |
	name := names writtenNameFor: aName.
	((self isPair: name) or: [ (aDictionary includesKey: 'other') not ]) ifTrue: [ ^ self ].
	(aStringOrNil isNil and: [ (aDictionary includesKey: 'per') not ]) ifTrue: [ ^ self ].
	text := MFUnitFormat textAfterPer: aDictionary pattern: aStringOrNil.
	index := text findString: '{0}'.
	names
		putName: name
		rank: anInteger
		in: (names ranksBetween: (names fold: (text first: index - 1)) and: (names foldEnd: (text allButFirst: index + 2)) in: perTexts)
]

{ #category : 'testing' }
MFUnitPairNames >> isPair: aName [
	"Whether the unit is already one unit per another."

	^ aName isNotNil and: [ aName includesSubstring: '-per-' ]
]

{ #category : 'accessing' }
MFUnitPairNames >> meaningsOf: aString [
	"What a word with a second unit says, such as the Arabic for `two liters per hour`."

	| result |
	result := OrderedCollection new.
	perTexts keysAndValuesDo: [ :before :afters |
			(aString beginsWith: before) ifTrue: [
					self
						placesIn: (aString allButFirst: before size) trim
						of: names words
						and: afters
						do: [ :meanings :units | self addMeanings: meanings per: units to: result ] ] ].
	^ result
]

{ #category : 'private' }
MFUnitPairNames >> nameOf: aName per: anotherName [

	^ names writtenNameFor: ('{1}-per-{2}' format: {
				   aName.
				   anotherName })
]

{ #category : 'private' }
MFUnitPairNames >> placesIn: aString of: firstTexts and: secondTexts do: aBlock [
	"Evaluate the block for each place that cuts the text into one of the first texts and one of the second ones. The space between them must be the one of the language. When the first text is empty, as in the Swahili `lita 3 kwa saa`, this is the space after the number, which does not count."

	firstTexts at: '' ifPresent: [ :first |
			{
				aString.
				(' ' , aString) } do: [ :rest | secondTexts at: rest ifPresent: [ :second | aBlock value: first value: second ] ] ].
	1 to: (aString size min: names longest) do: [ :size |
			firstTexts
				at: (aString first: size)
				ifPresent: [ :first | secondTexts at: (aString allButFirst: size) ifPresent: [ :second | aBlock value: first value: second ] ] ]
]

{ #category : 'private' }
MFUnitPairNames >> ranksOf: aString in: afters and: unitAfters [
	"The ranks of all units that two names make when this text stands after the number."

	| result |
	result := Dictionary new.
	self
		placesIn: aString
		of: afters
		and: unitAfters
		do: [ :tops :bottoms |
				tops keysAndValuesDo: [ :top :rank |
						(self isPair: top) ifFalse: [
							bottoms keysAndValuesDo: [ :bottom :other |
								names putName: (self nameOf: top per: bottom) rank: (rank max: other) in: result ] ] ] ].
	^ result
]

{ #category : 'initialization' }
MFUnitPairNames >> setNames: someReadingNames [

	names := someReadingNames.
	perTexts := Dictionary new
]

{ #category : 'accessing' }
MFUnitPairNames >> startsAt: anIndex in: aFoldedText do: aBlock [
	"As the message of the names. The text for the second unit can stand before the number, as in Korean."

	perTexts keysAndValuesDo: [ :before :units |
			(aFoldedText has: before at: anIndex) ifTrue: [
					names
						wrappersAt: (aFoldedText skipSpacesFrom: anIndex + before size)
						in: aFoldedText
						do: [ :position :afters | aBlock value: position value: [ :after | self ranksOf: after in: afters and: units ] ] ] ]
]

{ #category : 'accessing' }
MFUnitPairNames >> textsAfterNumbers [

	^ perTexts values flatCollect: [ :afters | afters keys collect: [ :each | each trim ] ]
]
