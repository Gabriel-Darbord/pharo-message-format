"
I am `:pharo:relativeTime`. The standard has no function for relative times, so my name has a namespace. The operand is a number, a MFRelativeTime or a date.

- `unit`: `year`, `quarter`, `month`, `week`, `day`, `hour`, `minute` or `second`, for a number. A number below zero is in the past.
- `from`: for a date, the moment from which it is counted; without it the present one. MFRelativeTime then chooses the unit.
- `style`: `long`, `short` or `narrow`; without it `long`
- `numeric`: `always` writes a number, `auto` a word such as `yesterday` where the language has one; without it `always`
- `pharo:numberingSystem`: a name of CLDR, such as `arab`

```
(MessageFormat locale: 'en' source: 'Changed {$days :pharo:relativeTime unit=day}.')
	format: { 'days' -> -3 }
"">>> 'Changed 3 days ago.'""
```

```
(MessageFormat locale: 'fr' source: '{|2026-12-11| :pharo:relativeTime from=|2026-12-25|}') format
"">>> 'il y a 2 semaines'""
```
"
Class {
	#name : 'MFRelativeTimeFunction',
	#superclass : 'MFFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFRelativeTimeFunction class >> standardName [

	^ 'pharo:relativeTime'
]

{ #category : 'accessing' }
MFRelativeTimeFunction >> allowedValues [

	^ {
		  ('style' -> #( 'long' 'short' 'narrow' )).
		  ('numeric' -> #( 'always' 'auto' )) } asDictionary
]

{ #category : 'formatting' }
MFRelativeTimeFunction >> formatFor: settings in: aContext [

	^ aContext
		  formatFor: {
				  self.
				  settings }
		  ifAbsentPut: [ self newFormatFor: settings locale: aContext locale ]
]

{ #category : 'formatting' }
MFRelativeTimeFunction >> newFormatFor: settings locale: aLocale [

	| format |
	format := (MFRelativeTimeFormat locale: aLocale)
		          width: (settings at: 'style');
		          numeric: (settings at: 'numeric') asSymbol;
		          yourself.
	settings at: 'pharo:numberingSystem' ifPresent: [ :system | format numberingSystem: system ].
	^ format
]

{ #category : 'private' }
MFRelativeTimeFunction >> relativeTimeOf: operand for: aCall [
	"The distance of a date, with the unit that fits it. The time zone of the program says when a day begins."

	| date start |
	date := operand asDateValueIn: aCall context.
	date moment hasDate ifFalse: [ ^ MFBadOperand signal: 'A time alone has no date' ].
	(aCall hasOption: 'unit') ifTrue: [ aCall badOption: 'unit' reason: 'the unit of a date comes from its distance' ].
	start := aCall options at: 'from' ifAbsent: [ DateAndTime now asMessageValueIn: aCall context ].
	start := [ start asDateValueIn: aCall context ]
		         on: MFBadOperand
		         do: [ ^ MFBadOption signal: 'from: the value is no date' ].
	start moment hasDate ifFalse: [ ^ MFBadOption signal: 'from: a time alone has no date' ].
	^ MFRelativeTime from: start shownMoment to: date shownMoment
]

{ #category : 'resolving' }
MFRelativeTimeFunction >> resolve: aCall [

	| operand settings number |
	operand := aCall operand ifNil: [ ^ MFBadOperand signal: 'The function needs a number or a date' ].
	settings := self settingsFrom: operand for: aCall.
	number := [ operand asNumberValue number ]
		          on: MFBadOperand
		          do: [
				          | relative |
				          relative := self relativeTimeOf: operand for: aCall.
				          settings at: 'unit' put: relative unit.
				          MFDecimal from: relative number ].
	number isFinite ifFalse: [ ^ MFBadOperand signal: 'No time is an infinite number of units away, and none is NaN' ].
	settings at: 'unit' ifAbsentPut: [ self unitOf: operand for: aCall ].
	^ MFRelativeTimeValue
		  number: number
		  settings: settings
		  function: self
		  context: aCall context
]

{ #category : 'private' }
MFRelativeTimeFunction >> settingsFrom: operand for: aCall [
	"The options that the operand brings count when the message has no others."

	| settings |
	settings := Dictionary new.
	self allowedValues keysAndValuesDo: [ :name :allowed |
		settings at: name put: (aCall textAt: name among: allowed ifAbsent: [ operand settings at: name ifAbsent: [ allowed first ] ]) ].
	(aCall numberingSystemIfAbsent: [ operand settings at: 'pharo:numberingSystem' ifAbsent: [ nil ] ]) ifNotNil: [ :system |
		settings at: 'pharo:numberingSystem' put: system ].
	^ settings
]

{ #category : 'private' }
MFRelativeTimeFunction >> unitOf: operand for: aCall [
	"The unit of a number: the one of a MFRelativeTime or a MFMeasure, or the one of the option."

	| own unit |
	own := operand settings at: 'unit' ifAbsent: [ nil ].
	unit := aCall textAt: 'unit' ifAbsent: [ own ].
	unit ifNil: [ ^ MFBadOperand signal: 'A number needs the option unit' ].
	(own isNil or: [ own = unit ]) ifFalse: [
			aCall badOption: 'unit' reason: 'the number already has another unit'.
			unit := own ].
	(MFRelativeTimeFormat units includes: unit) ifFalse: [
		^ MFBadOption signal: ('unit: there is no relative time with the unit `{1}`' format: { unit }) ].
	^ unit
]

{ #category : 'converting' }
MFRelativeTimeFunction >> valueOf: aRelativeTime in: aContext [
	"The value of a relative time of the program that has no function in the message."

	^ MFRelativeTimeValue
		  number: (MFDecimal from: aRelativeTime number)
		  settings: {
				  ('unit' -> aRelativeTime unit).
				  ('style' -> 'long').
				  ('numeric' -> 'always') } asDictionary
		  function: self
		  context: aContext
]
