"
I am a date, a time, or both, with the way to write it. The next function takes over my moment and my `settings`, which are the time zone and the count of the hours, but not which fields I show: `:date` and `:time` can share one variable.
"
Class {
	#name : 'MFDateValue',
	#superclass : 'MFLocalizedValue',
	#instVars : [
		'moment',
		'options',
		'settings',
		'original',
		'problem'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFDateValue class >> moment: aMoment options: options settings: settings context: aContext [

	^ self new
		  setMoment: aMoment
		  options: options
		  settings: settings
		  context: aContext;
		  yourself
]

{ #category : 'converting' }
MFDateValue >> asDateValueIn: aContext [

	^ self
]

{ #category : 'converting' }
MFDateValue >> asPart [

	^ self partOf: #datetime with: self shownParts
]

{ #category : 'accessing' }
MFDateValue >> end [
	"The date value at the end of a range, or nil."

	^ nil
]

{ #category : 'accessing' }
MFDateValue >> moment [
	"The date as it was given, or in the zone that a function asked for."

	^ moment
]

{ #category : 'accessing' }
MFDateValue >> original: anObject [

	original := anObject
]

{ #category : 'accessing' }
MFDateValue >> problem: anErrorOrNil [
	"Why the calendar of the language could not serve, for a date that no function has seen yet."

	problem := anErrorOrNil
]

{ #category : 'accessing' }
MFDateValue >> problems [

	^ problem ifNil: [ #(  ) ] ifNotNil: [ :error | { error } ]
]

{ #category : 'converting' }
MFDateValue >> rangeTo: aValue [

	| last |
	last := aValue asDateValueIn: context.
	last moment hasDate = moment hasDate ifFalse: [ ^ MFBadOperand signal: 'Only one end of the range has a date' ].
	^ (MFDateRangeValue
		   moment: moment
		   options: options
		   settings: settings
		   context: context)
		  end: last;
		  problem: problem;
		  yourself
]

{ #category : 'initialization' }
MFDateValue >> setMoment: aMoment options: aDateOptions settings: aDictionary context: aContext [

	moment := aMoment.
	options := aDateOptions.
	settings := aDictionary.
	context := aContext
]

{ #category : 'accessing' }
MFDateValue >> settings [

	^ settings
]

{ #category : 'accessing' }
MFDateValue >> shownMoment [
	"The date as the reader sees it. The time zone of the program counts when the message names none, and without both of them the date keeps its own."

	((settings includesKey: 'timeZone') or: [ context timeZone isNil ]) ifTrue: [ ^ moment ].
	^ moment inZone: context timeZone
]

{ #category : 'converting' }
MFDateValue >> shownParts [
	"Associations of a kind, such as #month, and a text."

	| shown |
	shown := self shownMoment.
	^ (options formatFor: shown in: context locale) partsFor: shown
]

{ #category : 'accessing' }
MFDateValue >> unwrap [
	"The object of the program, or for a date that stands in the message, the object that says the same."

	^ original ifNil: [ moment asDateOrTime ]
]
