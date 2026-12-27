"
I am `:datetime`, and the parent of `:date` and `:time`. The operand is a DateAndTime, a Date, or a text such as `2026-01-02T15:04:05+01:00`.

A message says how much of the date to show, and the language decides how. These options must stand in the message, not in a variable, because a translator must see them:

- `dateFields`: `weekday`, `day-weekday`, `month-day`, `month-day-weekday`, `year-month-day`, `year-month-day-weekday`
- `dateLength`: `long`, `medium`, `short`
- `timePrecision`: `hour`, `minute`, `second`
- `timeZoneStyle`: `long`, `short`

These may come from a variable, and the next function keeps them:

- `timeZone`: a name such as `Europe/Paris`, `UTC`, or `input` for the zone of the operand
- `hour12`: `true` or `false`
- `calendar`: a name such as `hebrew` or `islamic-umalqura`, see `MFCalendar names`. Its names must be loaded with `MFLocaleData current loadCalendar: 'hebrew'`. A calendar that is not loaded or not known is reported, and the date is written in the Gregorian calendar.

```
(MessageFormat locale: 'de' source: '{|2026-01-02T15:04:05| :datetime dateLength=long}') format
"">>> '2. Januar 2026 um 15:04'""
```
"
Class {
	#name : 'MFDateTimeFunction',
	#superclass : 'MFFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFDateTimeFunction class >> standardName [

	^ 'datetime'
]

{ #category : 'testing' }
MFDateTimeFunction >> acceptsMoment: aMoment [

	^ aMoment hasDate
]

{ #category : 'accessing' }
MFDateTimeFunction >> allowedValues [
	"The options that say what to show. A translator must see them, so they stand in the message."

	^ {
		  ('dateFields' -> self dateFields).
		  ('dateLength' -> #( 'long' 'medium' 'short' )).
		  ('timePrecision' -> #( 'hour' 'minute' 'second' )).
		  ('timeZoneStyle' -> #( 'long' 'short' )) } asDictionary
]

{ #category : 'private' }
MFDateTimeFunction >> calendarFor: aCall settings: settings [
	"The one of the option, of the function before, or of the name of the language."

	^ self
		  calendarFrom: [
				  (aCall hasOption: 'calendar')
					  ifTrue: [ settings at: 'calendar' put: (MFCalendar named: (aCall textAt: 'calendar' ifAbsent: [ '' ])) ]
					  ifFalse: [ settings at: 'calendar' ifAbsent: [ MFCalendar for: aCall locale ] ] ]
		  in: aCall locale
		  onProblem: [ :error |
				  aCall report: error.
				  settings at: 'calendar' put: MFCalendar gregorian ]
]

{ #category : 'private' }
MFDateTimeFunction >> calendarFrom: aBlock in: aLocale onProblem: anotherBlock [
	"The calendar that aBlock answers. The date is still written when it cannot serve, because the Gregorian calendar is known in all countries. The other block has the error to report."

	^ [
		  | calendar |
		  calendar := aBlock value.
		  calendar checkDataOf: aLocale.
		  calendar ]
		  on: MFUnsupportedCalendar , MFMissingData
		  do: [ :error |
				  anotherBlock value: (MFUnsupportedOperation reason: error messageText).
				  MFCalendar gregorian ]
]

{ #category : 'accessing' }
MFDateTimeFunction >> dateFields [
	"The parts of a date that a message can ask for."

	^ #( 'weekday' 'day-weekday' 'month-day' 'month-day-weekday' 'year-month-day' 'year-month-day-weekday' )
]

{ #category : 'private' }
MFDateTimeFunction >> momentOf: aDateValue settings: settings for: aCall [
	"The moment in the time zone that the message asks for. Without the option the zone of the program counts when the date is written. An unknown zone leaves no text: a time in another zone would be a wrong time."

	| name zone |
	name := aCall textAt: 'timeZone' ifAbsent: [ ^ aDateValue moment ].
	name = 'input' ifTrue: [
			aDateValue moment isFloating
				ifTrue: [ aCall report: (MFBadOperand reason: 'The date has no time zone, although timeZone=input asks for it') ]
				ifFalse: [ settings at: 'timeZone' put: aDateValue moment zone ].
			^ aDateValue moment ].
	zone := [ name asMessageTimeZone ]
		        on: MFMissingData
		        do: [ ^ MFBadOption signal: ('timeZone: `{1}` is not known' format: { name }) ].
	settings at: 'timeZone' put: zone.
	^ aDateValue moment inZone: zone
]

{ #category : 'accessing' }
MFDateTimeFunction >> newOptions [
	"What I show when the message asks for nothing."

	^ MFDateOptions new
		  fields: 'year-month-day';
		  precision: #minute;
		  yourself
]

{ #category : 'resolving' }
MFDateTimeFunction >> rangeFrom: aDateValue of: operand for: aCall [
	"The end of a range comes from the option `pharo:to`, or from an operand that is a range. Without an end the date stands alone."

	| end |
	end := aCall options
		       at: 'pharo:to'
		       ifAbsent: [ ^ operand end ifNil: [ aDateValue ] ifNotNil: [ :last | aDateValue rangeTo: last ] ].
	^ [ aDateValue rangeTo: end ]
		  on: MFBadOperand
		  do: [ :error |
				  aCall badOption: 'pharo:to' reason: error reason.
				  aDateValue ]
]

{ #category : 'private' }
MFDateTimeFunction >> readHoursInto: settings from: aCall [

	| text |
	text := aCall textAt: 'hour12' ifAbsent: [ ^ self ].
	(#( 'true' 'false' ) includes: text) ifFalse: [
		^ aCall badOption: 'hour12' reason: ('`{1}` is neither true nor false' format: { text }) ].
	settings at: 'hour12' put: text = 'true'
]

{ #category : 'private' }
MFDateTimeFunction >> readOptions: options from: aCall [

	| setters |
	setters := self setters.
	self allowedValues keysAndValuesDo: [ :name :allowed |
			(aCall hasOption: name) ifTrue: [
				(self valueOf: name among: allowed in: aCall) ifNotNil: [ :value | options perform: (setters at: name) with: value ] ] ]
]

{ #category : 'resolving' }
MFDateTimeFunction >> resolve: aCall [

	| operand options settings moment value |
	operand := aCall operand ifNil: [ ^ MFBadOperand signal: 'The function needs a date or a time' ].
	operand := operand asDateValueIn: aCall context.
	(self acceptsMoment: operand moment) ifFalse: [ ^ MFBadOperand signal: 'A time alone has no date' ].
	settings := operand settings copy.
	options := self newOptions.
	self readOptions: options from: aCall.
	self readHoursInto: settings from: aCall.
	options calendar: (self calendarFor: aCall settings: settings).
	moment := self momentOf: operand settings: settings for: aCall.
	value := (self
		          valueOf: moment
		          options: options
		          settings: settings
		          in: aCall context)
		         original: operand unwrap;
		         yourself.
	^ self rangeFrom: value of: operand for: aCall
]

{ #category : 'accessing' }
MFDateTimeFunction >> setters [

	^ {
		  ('dateFields' -> #fields:).
		  ('dateLength' -> #length:).
		  ('timePrecision' -> #precision:).
		  ('timeZoneStyle' -> #zoneStyle:) } asDictionary
]

{ #category : 'private' }
MFDateTimeFunction >> valueOf: aName among: allowed in: aCall [
	"The value of an option, or nil after the report of a mistake."

	| text |
	(aCall isLiteral: aName) ifFalse: [
			aCall badOption: aName reason: 'the value must stand in the message, not in a variable'.
			^ nil ].
	text := aCall textAt: aName ifAbsent: [ ^ nil ].
	(allowed includes: text) ifTrue: [ ^ text asSymbol ].
	aCall badOption: aName reason: ('`{1}` is not allowed' format: { text }).
	^ nil
]

{ #category : 'converting' }
MFDateTimeFunction >> valueOf: aMoment in: aContext [
	"The value of a date of the program that has no function in the message."

	| options problem value |
	options := self newOptions.
	options calendar:
		(self calendarFrom: [ MFCalendar for: aContext locale ] in: aContext locale onProblem: [ :error | problem := error ]).
	value := self
		         valueOf: aMoment
		         options: options
		         settings: Dictionary new
		         in: aContext.
	^ value
		  problem: problem;
		  yourself
]

{ #category : 'converting' }
MFDateTimeFunction >> valueOf: aMoment options: options settings: settings in: aContext [

	options isTwelveHours: (settings at: 'hour12' ifAbsent: [ nil ]).
	^ MFDateValue
		  moment: aMoment
		  options: options
		  settings: settings
		  context: aContext
]
