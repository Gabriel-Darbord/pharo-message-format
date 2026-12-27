"
I write two dates or times as a range. I am made for a skeleton, as MFDateFormat is, and what both dates share is written once when the language does so.

```smalltalk
(MFDateRangeFormat locale: (MFLocale named: 'de') skeleton: 'yMMMMd')
	textFrom: (MFMoment readFrom: '2026-01-10')
	to: (MFMoment readFrom: '2026-01-12')
"">>> '10.–12. Januar 2026'""
```

I look for the greatest difference between the two dates, here the day, and take the pattern of the language for it. Two dates that look the same are written as one.
"
Class {
	#name : 'MFDateRangeFormat',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'single',
		'skeleton',
		'patterns',
		'known',
		'date',
		'time',
		'calendar'
	],
	#category : 'MessageFormat-Dates-Ranges',
	#package : 'MessageFormat-Dates',
	#tag : 'Ranges'
}

{ #category : 'instance creation' }
MFDateRangeFormat class >> locale: aLocale skeleton: aString [
	"The calendar is the one of the locale, which is the Gregorian one if its name does not say another."

	^ self locale: aLocale skeleton: aString calendar: (MFCalendar for: aLocale)
]

{ #category : 'instance creation' }
MFDateRangeFormat class >> locale: aLocale skeleton: aString calendar: aCalendar [

	^ self new
		  setLocale: aLocale skeleton: aString calendar: aCalendar;
		  yourself
]

{ #category : 'private' }
MFDateRangeFormat >> addedLettersAt: aLetter [
	"Two times of different days are written with the date, also when only the time was asked for. A day without its month gets the month when this is another one, and so on. Answer nil when nothing must be added."

	| lengths |
	self hasDate ifFalse: [
			^ aLetter = $G
				  ifTrue: [ 'GyMd' ]
				  ifFalse: [ 'yMd' ] ].
	lengths := date rangeLengths.
	(lengths includesKey: aLetter) ifTrue: [ ^ nil ].
	^ ('dMyG' copyUpTo: aLetter) , aLetter asString reject: [ :each | lengths includesKey: each ]
]

{ #category : 'private' }
MFDateRangeFormat >> datePatternAt: aLetter [

	^ patterns patternAt: aLetter for: skeleton
]

{ #category : 'private' }
MFDateRangeFormat >> dayPeriodOf: aMoment [
	"Some languages have more parts of the day than two, such as the evening."

	^ (time rangeLengths includesKey: $B)
		  ifTrue: [ $B -> ((MFDayPeriods for: locale) nameAt: aMoment hour isExact: false) ]
		  ifFalse: [ $a -> (aMoment hour < 12) ]
]

{ #category : 'private' }
MFDateRangeFormat >> greatestDifferenceBetween: aMoment and: anotherMoment [
	"The letter of the first field with another value, or nil. An hour before noon and one after it are told apart by AM and PM."

	(self valuesOf: aMoment) with: (self valuesOf: anotherMoment) do: [ :a :b | a value = b value ifFalse: [ ^ a key ] ].
	^ nil
]

{ #category : 'testing' }
MFDateRangeFormat >> hasDate [

	^ date ranks isNotEmpty
]

{ #category : 'testing' }
MFDateRangeFormat >> hasTime [
	"A time zone alone makes no time."

	^ time ranks anySatisfy: [ :rank | rank < MFZoneField rank ]
]

{ #category : 'testing' }
MFDateRangeFormat >> isRankOfDate: aRank [

	^ aRank <= MFDayField rank
]

{ #category : 'formatting' }
MFDateRangeFormat >> partsFrom: aMoment to: anotherMoment [
	"Associations of a kind, such as #month or #literal, and a text. The second date is written in the time zone of the first one."

	| start end letter |
	start := aMoment inCalendar: calendar.
	end := (aMoment isFloating
		        ifTrue: [ anotherMoment ]
		        ifFalse: [ anotherMoment inZone: aMoment zone ]) inCalendar: calendar.
	letter := self greatestDifferenceBetween: start and: end.
	(letter isNil or: [ (self shows: letter) not ]) ifTrue: [ ^ single partsFor: aMoment ].
	^ (self patternAt: letter)
		  partsFrom: start
		  to: end
		  in: locale
		  calendar: calendar
]

{ #category : 'private' }
MFDateRangeFormat >> patternAt: aLetter [
	"The pattern for a greatest difference. When the language has none, both dates are written with all their fields."

	^ known at: aLetter ifAbsentPut: [ (self sharedPatternAt: aLetter) ifNil: [ patterns repeating: single pattern ] ]
]

{ #category : 'private' }
MFDateRangeFormat >> patternFor: aString [

	^ (MFDatePatternFinder for: locale calendar: calendar) patternFor: aString
]

{ #category : 'initialization' }
MFDateRangeFormat >> setLocale: aLocale skeleton: aString calendar: aCalendar [
	"The fields are the ones that the language shows in a single date, so that a range looks like it."

	locale := aLocale.
	calendar := aCalendar.
	single := self singleFor: aString.
	skeleton := single pattern skeleton.
	date := skeleton only: [ :rank | self isRankOfDate: rank ].
	time := skeleton only: [ :rank | (self isRankOfDate: rank) not ].
	patterns := MFDateRangePatterns for: aLocale calendar: aCalendar.
	known := Dictionary new
]

{ #category : 'private' }
MFDateRangeFormat >> sharedPatternAt: aLetter [
	"A pattern in which something is written once, or nil."

	self hasTime ifFalse: [ ^ self datePatternAt: aLetter ].
	('GyMd' includes: aLetter) ifFalse: [ ^ self timePatternAt: aLetter ].
	^ (self addedLettersAt: aLetter) ifNotNil: [ :letters | patterns repeating: (self patternFor: letters , skeleton text) ]
]

{ #category : 'testing' }
MFDateRangeFormat >> shows: aLetter [
	"Whether the reader sees the difference. Two days of January are both January. A weekday tells days apart as a day does."

	| least |
	least := aLetter = $d
		         ifTrue: [ MFWeekdayField rank ]
		         ifFalse: [ (MFDateField classFor: aLetter) rank ].
	^ skeleton ranks anySatisfy: [ :rank | rank between: least and: MFZoneField rank - 1 ]
]

{ #category : 'initialization' }
MFDateRangeFormat >> singleFor: aString [
	"What writes one date with this skeleton."

	^ MFDateFormat locale: locale skeleton: aString calendar: calendar
]

{ #category : 'formatting' }
MFDateRangeFormat >> textFrom: aMoment to: anotherMoment [

	^ String streamContents: [ :stream | (self partsFrom: aMoment to: anotherMoment) do: [ :each | stream nextPutAll: each value ] ]
]

{ #category : 'private' }
MFDateRangeFormat >> timePatternAt: aLetter [
	"The pattern for two times of the same day."

	| result |
	result := patterns patternAt: aLetter for: time.
	self hasDate ifFalse: [ ^ result ].
	result ifNil: [ result := patterns repeating: (self patternFor: time text) ].
	^ result
		  after: (self patternFor: date text)
		  in: (MFDatePattern from: ((calendar sectionAt: 'dates' in: locale) at: 'both' at: 'medium'))
]

{ #category : 'private' }
MFDateRangeFormat >> valuesOf: aMoment [
	"A leap month is another month than the one before it, although it has the same number."

	| day |
	day := aMoment calendarDate.
	^ {
		  ($G -> day era).
		  ($y -> day year).
		  ($M -> day month position).
		  ($d -> day day).
		  (self dayPeriodOf: aMoment).
		  ($h -> aMoment hour).
		  ($m -> aMoment minute).
		  ($s -> aMoment second) }
]
