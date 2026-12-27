"
I write ranges of dates with some habits of ICU 78 and V8 that LDML does not ask for. MFIntlComparison uses me to say whether a difference comes from one of them:

- `letters`: ICU looks for the patterns of a range with the letters of the pattern of one date. When this has `L` or `c`, for a month or a weekday that stands alone, it finds nothing, because the skeletons of `intervalFormats` in CLDR have only `M` and `E`. It is the same for a year with `Y`: `yMMM` in `availableFormats` is `LLL Y` in Scottish Gaelic. ICU then adds the day and the year to two times of different years, as if the year was missing.
- `zone`: the long name of a time zone becomes the short one, because the skeletons of `intervalFormats` have only one `v`.
- `again`: ICU makes a skeleton from the pattern of one date, and then a pattern from this skeleton. The second pattern can be another one: `H:mm:ss` finds `Hms` in `availableFormats`, and `HH:mm:ss` the style `medium` of `timeFormats`.
- `dayPeriod`: ICU has one place for the patterns with the greatest difference `a` and `B` in `intervalFormats`, and Chinese in Hong Kong has both, so the one of `B` is taken. Also, when the pattern `h` in `availableFormats` names the finer parts of the day with `B`, ICU names them in all ranges of 12 hours.
- `weekday`: a long weekday becomes short when the pattern in `intervalFormats` has `EEE` or `ccc` under a skeleton with one `E`.
- `digits`: a date with two digits loses them before two times with seconds. The skeletons of `intervalFormats` have no seconds, and ICU then searches `availableFormats` with a skeleton without lengths.
- `midnight`: Japanese counts from 0 to 11 with `K`, and JavaScript from 12 to 11.
- `eras`: when a month was asked for without a year, ICU finds no pattern in `intervalFormats` for two eras, and writes neither the years nor the eras. It is the same for `yyMMMM` when the nearest skeleton is `yMMMM`, because there is no `GyMMMM`, and ICU searches another one only when the lengths are the same.
- `yearCycles`: ICU takes the cycles of 60 years of the Chinese calendar for eras. CLDR has no era in it, so for me 1983 and 1984 differ in the year only.
- `leapMonths`: ICU compares the numbers of two months, and a leap month has the number of the month before it. A range between both is then written like one inside a month.
- `splits`: a pattern of `intervalFormats` has both dates, and the second one starts at the field that comes again. ICU compares the letters. Persian has `LLL` for the first month and `MMM` for the second one in the generic calendar, so ICU finds no second date, and V8 writes the first one alone.
"
Class {
	#name : 'MFIntlDateRangeFormat',
	#superclass : 'MFDateRangeFormat',
	#instVars : [
		'habits'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIntlDateRangeFormat class >> habits [
	"All that I know."

	^ #( again letters zone dayPeriod weekday digits midnight eras yearCycles leapMonths splits )
]

{ #category : 'instance creation' }
MFIntlDateRangeFormat class >> locale: aLocale skeleton: aString calendar: aCalendar habits: symbols [

	^ self basicNew
		  setHabits: symbols;
		  initialize;
		  setLocale: aLocale skeleton: aString calendar: aCalendar;
		  yourself
]

{ #category : 'private' }
MFIntlDateRangeFormat >> addedLettersAt: aLetter [
	"With the letter L the month counts as missing, and with Y the year."

	| missing |
	((habits includes: #letters) and: [ self hasDate and: [ (patterns entryFor: time) isNotNil ] ]) ifFalse: [
		^ super addedLettersAt: aLetter ].
	missing := (aLetter = $M and: [ date text includes: $L ]) or: [ aLetter = $y and: [ date text includes: $Y ] ].
	missing ifFalse: [ ^ super addedLettersAt: aLetter ].
	^ (date rangeLengths includesKey: $d)
		  ifTrue: [ aLetter asString ]
		  ifFalse: [ aLetter asString , 'd' ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> datePatternAt: aLetter [

	((habits includes: #letters) and: [ 'Lc' includesAny: skeleton text ]) ifTrue: [ ^ nil ].
	(self hasNoErasFor: aLetter) ifTrue: [ ^ nil ].
	^ (habits includes: #weekday)
		  ifTrue: [ self withShortWeekdayAt: aLetter ]
		  ifFalse: [ super datePatternAt: aLetter ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> fromTwelve: aDatePattern [
	"With the letter h, which counts 12, 1, 2, in the place of K, which counts 0, 1, 2."

	^ MFDatePattern items: (aDatePattern items collect: [ :each |
				   (each isField and: [ each symbol = $K ])
					   ifTrue: [ MFDateField symbol: $h length: each length ]
					   ifFalse: [ each ] ])
]

{ #category : 'private' }
MFIntlDateRangeFormat >> hasNoErasFor: aLetter [

	(aLetter = $G and: [ habits includes: #eras ]) ifFalse: [ ^ false ].
	(skeleton rangeLengths includesKey: $y) ifFalse: [ ^ true ].
	^ (patterns entryFor: skeleton)
		  ifNil: [ false ]
		  ifNotNil: [ :entry |
		  (entry distanceTo: skeleton rangeLengths) > 0 and: [ (patterns hasLongerSkeletonWith: $G than: skeleton) not ] ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> isSplitByLetters: aPattern [
	"Whether the second half starts with a letter that is in the first one."

	| start |
	start := aPattern second items detect: [ :each | each isField ] ifNone: [ ^ true ].
	^ aPattern first items anySatisfy: [ :each | each isField and: [ each symbol = start symbol ] ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> namesDayPeriods [
	"Whether ICU names the finer parts of the day also when both times have the same half of the day."

	^ (time rangeLengths includesKey: $h) and: [ ((calendar sectionAt: 'dates' in: locale) at: 'available' at: 'h') includes: $B ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> patternFor: aString [

	| pattern |
	pattern := super patternFor: aString.
	^ (habits includes: #midnight)
		  ifTrue: [ self fromTwelve: pattern ]
		  ifFalse: [ pattern ]
]

{ #category : 'initialization' }
MFIntlDateRangeFormat >> setHabits: symbols [

	habits := symbols
]

{ #category : 'initialization' }
MFIntlDateRangeFormat >> setLocale: aLocale skeleton: aString calendar: aCalendar [

	super setLocale: aLocale skeleton: aString calendar: aCalendar.
	(habits includes: #again) ifTrue: [ single := MFDateFormat locale: locale skeleton: skeleton text calendar: calendar ].
	(habits includes: #midnight) ifTrue: [
		single := MFDateFormat locale: locale pattern: (self fromTwelve: single pattern) calendar: calendar ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> sharedPatternAt: aLetter [

	| pattern |
	pattern := super sharedPatternAt: aLetter.
	(pattern isNil or: [ (habits includes: #splits) not ]) ifTrue: [ ^ pattern ].
	^ (self isSplitByLetters: pattern)
		  ifTrue: [ pattern ]
		  ifFalse: [ MFDateRangePattern first: single pattern second: (MFDatePattern items: #(  )) isLaterFirst: false ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> short: aSkeleton [
	"With one digit in the place of two, but for a year."

	^ MFDateSkeleton fields: (aSkeleton ranks collect: [ :rank |
				   | field |
				   field := aSkeleton fieldAt: rank.
				   field isNumeric & (rank ~= MFYearField rank)
					   ifTrue: [ MFDateField symbol: field symbol length: 1 ]
					   ifFalse: [ field ] ])
]

{ #category : 'private' }
MFIntlDateRangeFormat >> timePatternAt: aLetter [

	| keptTime keptDate letter |
	keptTime := time.
	keptDate := date.
	letter := aLetter.
	(habits includes: #zone) ifTrue: [ time := MFDateSkeleton from: (time text copyReplaceAll: 'zzzz' with: 'z') ].
	(habits includes: #dayPeriod) ifTrue: [
			aLetter = $a
				ifTrue: [ letter := $B ]
				ifFalse: [ self namesDayPeriods ifTrue: [ time := MFDateSkeleton from: 'B' , (time text copyWithout: $a) ] ] ].
	((habits includes: #digits) and: [ (patterns entryFor: time) isNil ]) ifTrue: [
			date := self short: date.
			time := self short: time ].
	^ [ super timePatternAt: letter ] ensure: [
			  time := keptTime.
			  date := keptDate ]
]

{ #category : 'private' }
MFIntlDateRangeFormat >> valuesOf: aMoment [

	| values |
	values := super valuesOf: aMoment.
	(#( 'chinese' 'dangi' ) anySatisfy: [ :each | calendar name beginsWith: each ]) ifFalse: [ ^ values ].
	(habits includes: #yearCycles) ifTrue: [ values at: 1 put: $G -> (aMoment calendarDate year - 4 // 60) ].
	(habits includes: #leapMonths) ifTrue: [ values at: 3 put: $M -> aMoment calendarDate month number ].
	^ values
]

{ #category : 'private' }
MFIntlDateRangeFormat >> withShortWeekdayAt: aLetter [

	| kept pattern |
	kept := skeleton.
	skeleton := MFDateSkeleton fields: (skeleton ranks collect: [ :rank |
				             rank = MFWeekdayField rank
					             ifTrue: [ MFDateField symbol: $E length: 3 ]
					             ifFalse: [ skeleton fieldAt: rank ] ]).
	pattern := [ super datePatternAt: aLetter ] ensure: [ skeleton := kept ].
	^ (pattern isNotNil and: [ #( 'EEE' 'ccc' ) anySatisfy: [ :each | pattern first text includesSubstring: each ] ])
		  ifTrue: [ pattern ]
		  ifFalse: [ super datePatternAt: aLetter ]
]
