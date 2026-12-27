"
I find the pattern of a date as V8 asks ICU for it, with the option `UDATPG_MATCH_HOUR_FIELD_LENGTH`: the hour has as many digits as were asked for. Only a pattern that `availableFormats` has under a skeleton with this length of the hour keeps its own.

German has `Hms` as `HH:mm:ss` there. It has no skeleton with a zone of its own, so `HH:mm:ss z` comes from `timeFormats`, and V8 writes `7:21:57 MEZ` beside `07:21:57`. LDML leaves the digits of the hour to the language, and so does MFDatePatternFinder.

I am used for the habit `hours` of MFIntlDateRangeFormat.

```smalltalk
((MFIntlDatePatternFinder for: (MFLocale named: 'de') calendar: (MFCalendar named: 'gregory')) patternFor: 'jmsz') text
"">>> 'H:mm:ss z'""
```
"
Class {
	#name : 'MFIntlDatePatternFinder',
	#superclass : 'MFDatePatternFinder',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'instance creation' }
MFIntlDatePatternFinder class >> for: aLocale calendar: aCalendar [
	"I have the patterns of the finder that the locale keeps."

	^ self new copyFrom: (MFDatePatternFinder for: aLocale calendar: aCalendar)
]

{ #category : 'private' }
MFIntlDatePatternFinder >> hasHourOf: aSkeleton in: anEntry [
	"Whether the language has the pattern under a skeleton with the same length of the hour."

	^ anEntry isSpecified and: [ (self hourLengthOf: anEntry skeleton) = (self hourLengthOf: aSkeleton) ]
]

{ #category : 'private' }
MFIntlDatePatternFinder >> hourLengthOf: aSkeleton [

	^ aSkeleton fieldAt: MFHourField rank ifPresent: [ :hour | hour length ] ifAbsent: [ 0 ]
]

{ #category : 'private' }
MFIntlDatePatternFinder >> patternOf: aDistance for: aSkeleton [

	| pattern |
	pattern := super patternOf: aDistance for: aSkeleton.
	((self hourLengthOf: aSkeleton) = 0 or: [ self hasHourOf: aSkeleton in: aDistance entry ]) ifTrue: [ ^ pattern ].
	^ MFDatePattern items: (pattern items collect: [ :each |
				   (each isField and: [ each rank = MFHourField rank ])
					   ifTrue: [ MFDateField symbol: each symbol length: (self hourLengthOf: aSkeleton) ]
					   ifFalse: [ each ] ])
]
