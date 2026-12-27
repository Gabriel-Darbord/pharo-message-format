"
I write dates and times of the Gregorian calendar in one language. I am made for a skeleton, the fields to show with their lengths, see MFDateSkeleton. MFDateOptions makes the skeleton from words such as #long.

```
(MFDateFormat locale: (MFLocale named: 'en') skeleton: 'yMMMMd') textFor: (MFMoment readFrom: '2026-01-02')
"">>> 'January 2, 2026'""
```
"
Class {
	#name : 'MFDateFormat',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'pattern',
		'symbols',
		'calendar'
	],
	#category : 'MessageFormat-Dates-Formats',
	#package : 'MessageFormat-Dates',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
MFDateFormat class >> locale: aLocale pattern: aDatePattern [
	"The calendar is the one of the locale, which is the Gregorian one if its name does not say another."

	^ self locale: aLocale pattern: aDatePattern calendar: (MFCalendar for: aLocale)
]

{ #category : 'instance creation' }
MFDateFormat class >> locale: aLocale pattern: aDatePattern calendar: aCalendar [

	^ self new
		  setLocale: aLocale pattern: aDatePattern calendar: aCalendar;
		  yourself
]

{ #category : 'instance creation' }
MFDateFormat class >> locale: aLocale skeleton: aString [
	"The nearest pattern of the language for the fields of the skeleton."

	^ self locale: aLocale skeleton: aString calendar: (MFCalendar for: aLocale)
]

{ #category : 'instance creation' }
MFDateFormat class >> locale: aLocale skeleton: aString calendar: aCalendar [

	^ self locale: aLocale pattern: ((MFDatePatternFinder for: aLocale calendar: aCalendar) patternFor: aString) calendar: aCalendar
]

{ #category : 'accessing' }
MFDateFormat >> dayPeriods [

	^ MFDayPeriods for: locale
]

{ #category : 'writing' }
MFDateFormat >> digits: anInteger width: aSize [
	"The digits of the language, with zeros in front up to the size. Only a year of a calendar with one era can be negative."

	anInteger < 0 ifTrue: [ ^ (symbols symbolAt: 'minusSign') , (self digits: anInteger negated width: aSize) ].
	^ symbols digitsFor: anInteger width: aSize
]

{ #category : 'writing' }
MFDateFormat >> leapMonth: aString form: aForm width: aWidth [
	"The name of a month with the sign of a leap month. The Hebrew calendar has a name of its own for it, and needs no sign."

	^ (self namesAt: #(  ))
		  at: 'leapMonths'
		  ifPresent: [ :patterns | (((patterns at: aForm) at: aWidth) at: 'leap') copyReplaceAll: '{0}' with: aString ]
		  ifAbsent: [ aString ]
]

{ #category : 'writing' }
MFDateFormat >> nameAt: aPath index: anInteger [
	"A name of a month, a weekday or a year."

	^ (self namesAt: aPath) at: anInteger
]

{ #category : 'writing' }
MFDateFormat >> nameOfEra: aString width: aWidth [
	"The eras of a calendar that are not in its data are the ones of the Gregorian calendar: a Japanese date before 1868."

	^ (self namesAt: {
			   'eras'.
			   aWidth }) at: aString ifAbsent: [ (((locale sectionAt: 'dates') at: 'eras') at: aWidth) at: aString ]
]

{ #category : 'writing' }
MFDateFormat >> nameOfYear: anInteger [
	"The year of an era as Japanese writes it before the sign for a year: a word for the first one, and plain digits for the others, never `05`. Answer nil when the year is a number like all others."

	^ (self namesAt: #(  ))
		  at: 'firstYear'
		  ifPresent: [ :words |
				  (pattern text includesSubstring: words second) ifTrue: [
						  anInteger = 1
							  ifTrue: [ words first ]
							  ifFalse: [ anInteger printString ] ] ]
		  ifAbsent: [ nil ]
]

{ #category : 'private' }
MFDateFormat >> namesAt: aPath [

	^ aPath inject: (calendar sectionAt: 'dates' in: locale) into: [ :names :key | names at: key ]
]

{ #category : 'writing' }
MFDateFormat >> numberOfWeekday: anInteger [
	"The place in the week of a day that is counted from Sunday. The region says with which day the week starts."

	| first days |
	days := locale data supplementalAt: 'firstWeekdays'.
	first := days at: locale fullId region ifAbsent: [ days at: '001' ].
	^ anInteger - first \\ 7 + 1
]

{ #category : 'formatting' }
MFDateFormat >> partsFor: aMoment [
	"Associations of a kind, such as #month or #literal, and a text."

	^ pattern partsFor: (aMoment inCalendar: calendar) in: self
]

{ #category : 'accessing' }
MFDateFormat >> pattern [

	^ pattern
]

{ #category : 'initialization' }
MFDateFormat >> setLocale: aLocale pattern: aDatePattern calendar: aCalendar [

	locale := aLocale.
	pattern := aDatePattern.
	calendar := aCalendar.
	symbols := MFNumberSymbols locale: locale system: nil
]

{ #category : 'writing' }
MFDateFormat >> showsWholeHour: aMoment [
	"Whether the minutes and seconds that the reader sees are zero."

	^ (aMoment minute = 0 or: [ (pattern hasFieldOfKind: #minute) not ]) and: [
		  aMoment second = 0 or: [ (pattern hasFieldOfKind: #second) not ] ]
]

{ #category : 'formatting' }
MFDateFormat >> textFor: aMoment [

	^ String streamContents: [ :stream | (self partsFor: aMoment) do: [ :each | stream nextPutAll: each value ] ]
]

{ #category : 'accessing' }
MFDateFormat >> zoneNames [

	^ MFZoneNames for: locale
]
