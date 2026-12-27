"
I compare what this library reads in random texts with what ICU4J reads in them. `checks/intl.sh` makes the texts, see MFRandomReadingCase.

Both must read the same number, and in an amount the same currency, or both must refuse the text. Every other case is a difference, and needs a reason.
"
Class {
	#name : 'MFReadingComparison',
	#superclass : 'Object',
	#instVars : [
		'data',
		'counts',
		'differences',
		'explained'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFReadingComparison >> caseFor: aDictionary [

	^ MFRandomReadingCase new
		  settings: aDictionary locale: (data localeNamed: (aDictionary at: 'locale'));
		  yourself
]

{ #category : 'comparing' }
MFReadingComparison >> compare: aDictionary [

	| case |
	case := self caseFor: aDictionary.
	case agrees ifTrue: [
			counts add: (case isRead
					 ifTrue: [ #read ]
					 ifFalse: [ #refused ]).
			^ self ].
	counts add: #different.
	case explanation
		ifNil: [ differences add: case ]
		ifNotNil: [ :reason | (explained at: reason ifAbsentPut: [ OrderedCollection new ]) add: case ]
]

{ #category : 'comparing' }
MFReadingComparison >> compareFile: aFileReference [

	aFileReference contents linesDo: [ :line | line ifNotEmpty: [ self compare: (STONJSON fromString: line) ] ]
]

{ #category : 'accessing' }
MFReadingComparison >> counts [
	"How many texts both read, how many both refuse, and how many are different."

	^ counts
]

{ #category : 'initialization' }
MFReadingComparison >> data: aLocaleData [
	"The data of the release of CLDR that ICU has."

	data := aLocaleData
]

{ #category : 'accessing' }
MFReadingComparison >> differences [
	"The cases without a reason."

	^ differences
]

{ #category : 'accessing' }
MFReadingComparison >> explained [
	"The cases with another answer whose reason is known, by the reason."

	^ explained
]

{ #category : 'initialization' }
MFReadingComparison >> initialize [

	super initialize.
	counts := Bag new.
	differences := OrderedCollection new.
	explained := Dictionary new
]
