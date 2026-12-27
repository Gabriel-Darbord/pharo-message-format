"
I write how far away a time is: ""in 3 days"", ""3 days ago"".

```
(MFRelativeTimeFormat locale: 'en') format: -3 unit: 'day'
"">>> '3 days ago'""
```

```
(MFRelativeTimeFormat locale: 'en')
	numeric: #auto;
	format: -1 unit: 'day'
"">>> 'yesterday'""
```

The units are `year`, `quarter`, `month`, `week`, `day`, `hour`, `minute` and `second`. A number below zero is in the past, and so is -0.

`width:` is `long`, `short` or `narrow`. `numeric:` is #always, or #auto for the words that the language has. These settings have the names of ECMAScript.

`MFRelativeTime from:to:` chooses the unit for two dates.
"
Class {
	#name : 'MFRelativeTimeFormat',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'width',
		'numeric',
		'numberFormat'
	],
	#category : 'MessageFormat-Dates-RelativeTimes',
	#package : 'MessageFormat-Dates',
	#tag : 'RelativeTimes'
}

{ #category : 'instance creation' }
MFRelativeTimeFormat class >> locale: aNameOrLocale [

	^ self new
		  locale: (aNameOrLocale isString
				   ifTrue: [ MFLocale named: aNameOrLocale ]
				   ifFalse: [ aNameOrLocale ]);
		  yourself
]

{ #category : 'accessing' }
MFRelativeTimeFormat class >> units [
	"The units that I can write."

	^ #( 'year' 'quarter' 'month' 'week' 'day' 'hour' 'minute' 'second' )
]

{ #category : 'formatting' }
MFRelativeTimeFormat >> format: aRelativeTime [

	^ self format: aRelativeTime number unit: aRelativeTime unit
]

{ #category : 'formatting' }
MFRelativeTimeFormat >> format: aNumber unit: aString [
	"The text of a number of units from now."

	^ String streamContents: [ :stream |
		  (self partsFor: (MFDecimal from: aNumber) unit: aString) do: [ :each | stream nextPutAll: each value ] ]
]

{ #category : 'private' }
MFRelativeTimeFormat >> formsFor: aUnit [

	^ ((locale sectionAt: 'relativeTimes') at: width)
		  at: aUnit
		  ifAbsent: [ MFError signal: ('There is no relative time with the unit `{1}`' format: { aUnit }) ]
]

{ #category : 'initialization' }
MFRelativeTimeFormat >> initialize [

	super initialize.
	width := 'long'.
	numeric := #always
]

{ #category : 'initialization' }
MFRelativeTimeFormat >> locale: aLocale [
	"A half is rounded to even, as ICU does for relative times."

	locale := aLocale.
	numberFormat := (MFNumberFormat locale: aLocale)
		                signDisplay: #never;
		                roundingMode: #halfEven;
		                yourself
]

{ #category : 'accessing' }
MFRelativeTimeFormat >> numberFormat [
	"What writes the number, for a program that wants other digits."

	^ numberFormat
]

{ #category : 'settings' }
MFRelativeTimeFormat >> numberingSystem: aString [

	numberFormat numberingSystem: aString
]

{ #category : 'settings' }
MFRelativeTimeFormat >> numeric: aSymbol [
	"#always writes a number, as in `in 1 day`. #auto writes `tomorrow` when the language has a word."

	numeric := aSymbol
]

{ #category : 'formatting' }
MFRelativeTimeFormat >> partsFor: aDecimal unit: aString [
	"The parts of the text, as the ones of a number. Signal an error for infinity and for what is not a number."

	| forms formatted patterns pattern |
	aDecimal isFinite ifFalse: [ MFError signal: ('{1} is not a distance in time' format: { aDecimal asNumber }) ].
	forms := self formsFor: aString.
	(self wordFor: aDecimal in: forms) ifNotNil: [ :word | ^ OrderedCollection with: #literal -> word ].
	patterns := forms at: (aDecimal isNegative
			             ifTrue: [ 'past' ]
			             ifFalse: [ 'future' ]).
	formatted := numberFormat formatDecimal: aDecimal.
	pattern := patterns at: (numberFormat categoryOf: formatted number) ifAbsent: [ patterns at: 'other' ].
	^ (locale
		   at: {
				   #template.
				   pattern }
		   ifAbsentPut: [ MFTemplate from: pattern ]) fill: { formatted parts }
]

{ #category : 'printing' }
MFRelativeTimeFormat >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: locale name;
		nextPut: $)
]

{ #category : 'settings' }
MFRelativeTimeFormat >> width: aString [
	"`long`, `short` or `narrow`."

	width := aString
]

{ #category : 'private' }
MFRelativeTimeFormat >> wordFor: aDecimal in: aDictionary [
	"The word for a whole number, such as yesterday for -1, or nil."

	(numeric = #auto and: [ aDecimal isInteger ]) ifFalse: [ ^ nil ].
	^ aDictionary at: aDecimal asNumber printString ifAbsent: [ nil ]
]
