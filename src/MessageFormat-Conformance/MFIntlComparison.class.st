"
I compare random cases with the answers of `Intl` in Node. The program `checks/intl-cases.mjs` writes the cases, and `docs/conformance.md` says how to run both.

Numbers and plurals go through a whole message, such as `{$v :number minimumFractionDigits=2}`. Dates go through MFDateFormat with a skeleton, because `Intl` can ask for more combinations of fields than a message.

Give me the data of the CLDR version that `Intl` has, or I find what changed between two versions.
"
Class {
	#name : 'MFIntlComparison',
	#superclass : 'Object',
	#instVars : [
		'data',
		'locales',
		'counts',
		'differences',
		'explained',
		'reasons',
		'allDigits'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFIntlComparison >> calendarOf: aCase [
	"JavaScript takes the calendar that is usual in a country, such as the Persian one in Iran, so each case names its calendar when it is not the Gregorian one."

	^ MFCalendar named: ((aCase at: 'options') at: 'calendar' ifAbsent: [ 'gregory' ])
]

{ #category : 'private' }
MFIntlComparison >> calendarOf: aCase habits: aCollection [
	"The calendar with the patterns of ICU, when aCollection has a habit of MFIntlCalendar. The Gregorian one has none."

	| calendar known |
	calendar := self calendarOf: aCase.
	known := MFIntlCalendar habitsIn: aCollection.
	^ (known isEmpty or: [ calendar name = 'gregorian' ])
		  ifTrue: [ calendar ]
		  ifFalse: [ MFIntlCalendar on: calendar habits: known ]
]

{ #category : 'private' }
MFIntlComparison >> categoryFor: aCase [
	"A message whose variants write the name of the category."

	^ self
		  format: (String streamContents: [ :stream |
					   stream << '.input {$v ' << (self functionOf: aCase named: 'number') << '} .match $v'.
					   #( 'zero' 'one' 'two' 'few' 'many' ) do: [ :each | stream << ' ' << each << ' {{' << each << '}}' ].
					   stream << ' * {{other}}' ])
		  for: aCase
]

{ #category : 'comparing' }
MFIntlComparison >> compare: aCase [

	| text |
	counts add: (aCase at: 'kind').
	text := [ self textFor: aCase ]
		        on: Error
		        do: [ :error | error description ].
	text = (aCase at: 'text') ifTrue: [ ^ self ].
	aCase at: 'ours' put: text.
	(self explanationOf: aCase)
		ifNil: [ differences add: aCase ]
		ifNotNil: [ :reason | (explained at: reason ifAbsentPut: [ OrderedCollection new ]) add: aCase ]
]

{ #category : 'comparing' }
MFIntlComparison >> compareFile: aFileReference [

	aFileReference readStreamDo: [ :stream | [ stream atEnd ] whileFalse: [ self compare: (STONJSON fromString: stream nextLine) ] ]
]

{ #category : 'accessing' }
MFIntlComparison >> counts [
	"How many cases of each kind were compared, a Bag."

	^ counts
]

{ #category : 'accessing' }
MFIntlComparison >> data: aLocaleData [
	"The data to write with, of the same version of CLDR as Intl."

	data := aLocaleData
]

{ #category : 'comparing' }
MFIntlComparison >> dateRangeTextFor: aCase [

	| moments |
	moments := self momentsOf: aCase.
	^ (MFDateRangeFormat
		   locale: (self localeOf: aCase)
		   skeleton: ((aCase at: 'options') at: 'skeleton')
		   calendar: (self calendarOf: aCase)) textFrom: moments first to: moments last
]

{ #category : 'comparing' }
MFIntlComparison >> dateTextFor: aCase [

	^ self dateTextFor: aCase habits: #(  )
]

{ #category : 'comparing' }
MFIntlComparison >> dateTextFor: aCase habits: symbols [

	^ (MFDateFormat
		   locale: (self localeOf: aCase)
		   skeleton: ((aCase at: 'options') at: 'skeleton')
		   calendar: (self calendarOf: aCase habits: symbols)) textFor: (self momentsOf: aCase) first
]

{ #category : 'accessing' }
MFIntlComparison >> differences [
	"The cases with another answer. My answer is at the key `ours`."

	^ differences
]

{ #category : 'private' }
MFIntlComparison >> digitsIn: aString [

	^ aString select: [ :each | self isDigit: each ]
]

{ #category : 'accessing' }
MFIntlComparison >> explained [
	"The cases with another answer whose reason is known, by the reason."

	^ explained
]

{ #category : 'explaining' }
MFIntlComparison >> explanationOf: aCase [
	"The reason why Intl answers something else, or nil. Each method with the pragma `reason:kinds:` knows one. What holds for units holds for ranges of units too, and what holds for dates holds for the ones of other calendars."

	| kinds |
	kinds := {
		         (aCase at: 'kind').
		         (self singleKindOf: aCase) } flatCollect: [ :each |
			         {
				         each.
				         (each copyReplaceAll: 'calendar' with: 'date') } ].
	reasons do: [ :pragma |
			((pragma argumentAt: 2) includesAny: kinds) ifTrue: [
				(self perform: pragma methodSelector with: aCase) ifTrue: [ ^ pragma argumentAt: 1 ] ] ].
	^ nil
]

{ #category : 'private' }
MFIntlComparison >> format: aString for: aCase [

	| message result values |
	message := MessageFormat locale: (self localeOf: aCase) source: aString.
	message isolatesDirections: false.
	values := (self isRange: aCase)
		          ifTrue: [
				          {
					          ('v' -> (aCase at: 'value') first).
					          ('w' -> (aCase at: 'value') last) } asDictionary ]
		          ifFalse: [ Dictionary with: 'v' -> (aCase at: 'value') ].
	result := message resultFor: values.
	result errors ifNotEmpty: [ :errors | ^ errors first description ].
	^ result text
]

{ #category : 'private' }
MFIntlComparison >> functionOf: aCase named: aName [

	^ String streamContents: [ :stream |
			  stream << ':' << aName.
			  (self isRange: aCase) ifTrue: [ stream << ' pharo:to=$w' ].
			  (aCase at: 'options') keysAndValuesDo: [ :name :value | stream << ' ' << name << '=' << value asString ] ]
]

{ #category : 'private' }
MFIntlComparison >> gapsOf: aCase [

	| gaps |
	gaps := MFIntlCalendar gapsOf: (self localeOf: aCase).
	^ (self calendarOf: aCase) name = 'dangi'
		  ifTrue: [ gaps , (gaps collect: [ :each | each copyWith: #shortMonths ]) ]
		  ifFalse: [ gaps ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasDefaultDigits: aCase [
	"JavaScript then takes from 1 to 21 significant digits and no digits of a fraction as if they were asked for."

	<reason: 'JavaScript drops the rounding of compact forms when roundingPriority stands alone' kinds: #( 'number' 'cardinal' 'ordinal' )>
	| options |
	options := aCase at: 'options'.
	^ (options at: 'pharo:notation' ifAbsent: [ nil ]) = 'compact' and: [
		  (options includesKey: 'roundingPriority') and: [
			  options keys noneSatisfy: [ :each | (each endsWith: 'Digits') and: [ each ~= 'minimumIntegerDigits' ] ] ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasElevenThousand: aCase [
	"LDML has the example `10 u 11.000`, and the value 11.23 million too."

	<reason: 'LDML writes `u` before 11 thousand and before 11 with a fraction in Spanish, and ICU only before 11 itself' kinds:
	#( 'list' )>
	| last |
	(self localeOf: aCase) id language = 'es' ifFalse: [ ^ false ].
	last := (aCase at: 'value') last.
	^ (last beginsWith: '11') and: [ (aCase at: 'ours') = ((aCase at: 'text') copyReplaceAll: ' o ' , last with: ' u ' , last) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasEuropeanEnglish: aCase [
	"CLDR gives the euro a pattern of its own in the English of Europe, and the lira one in Turkish. ICU keeps signs with it: those of en-150, and those of the usual digits when other digits are asked for. In English it takes both for other currencies too when the euro is the currency of the region."

	<reason: 'ICU keeps signs with the pattern that a currency has of its own' kinds: #( 'currency' )>
	| locale options name currency |
	locale := self localeOf: aCase.
	options := aCase at: 'options'.
	name := locale id language = 'en'
		        ifTrue: [ 'EUR' ]
		        ifFalse: [
				        (options includesKey: 'pharo:numberingSystem') ifFalse: [ ^ false ].
				        options at: 'currency' ].
	currency := (locale sectionAt: 'currencies') at: name ifAbsent: [ ^ false ].
	^ (currency includesKey: 'pattern') and: [ (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasForgottenLatinDigits: aCase [

	<reason: 'V8 writes a range in the default digits of the language when the digits latn are asked for' kinds:
	#( 'numberRange' 'percentRange' 'currencyRange' 'unitRange' )>
	| plain |
	((aCase at: 'options') at: 'pharo:numberingSystem' ifAbsent: [ nil ]) = 'latn' ifFalse: [ ^ false ].
	plain := aCase copy.
	plain at: 'options' put: ((aCase at: 'options') copy
			 removeKey: 'pharo:numberingSystem';
			 yourself).
	plain at: 'ours' put: (self textFor: plain).
	^ (plain at: 'ours') = (aCase at: 'text') or: [ (self explanationOf: plain) isNotNil ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfAgain: aCase [

	<reason:
	'V8 makes a second skeleton from the pattern of one date. ICU then finds a style of timeFormats or dateFormats in the place of the pattern in availableFormats'
	kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( again )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfDayPeriod: aCase [

	<reason:
	'ICU keeps one pattern for a and B in intervalFormats, and names the finer parts of the day when the language has B there or in the pattern h of availableFormats'
	kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( dayPeriod )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfDigits: aCase [

	<reason:
	'ICU forgets the two digits asked for in a date with two times when no skeleton in intervalFormats fits the times, such as with seconds'
	kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( digits )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfEras: aCase [

	<reason:
	'ICU finds no pattern in intervalFormats for two eras when a month was asked for without a year, or when no skeleton has the lengths asked for, and writes no eras'
	kinds: #( 'calendarRange' )>
	^ self isDateRange: aCase withHabits: #( eras )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfJoins: aCase [

	<reason:
	'The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes the ones of the Gregorian calendar'
	kinds: #( 'calendar' 'calendarRange' )>
	^ self isDateRange: aCase withHabits: #( joins )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfLeapMonths: aCase [

	<reason: 'ICU takes a leap month for the month before it, because both have the same number' kinds: #( 'calendarRange' )>
	^ (self isChinese: aCase) and: [ self isDateRange: aCase withHabits: #( leapMonths ) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfLetters: aCase [

	<reason:
	'ICU searches intervalFormats with the letters L, c and Y of a month, weekday or year in the pattern of one date, and CLDR has M, E and y there'
	kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( letters )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfMidnight: aCase [

	<reason: 'JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese' kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( midnight )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfPlainJoins: aCase [

	<reason:
	'The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes dateTimeFormats without a type when the language has none with it in the Gregorian calendar either'
	kinds: #( 'calendar' 'calendarRange' )>
	^ self isDateRange: aCase withHabits: #( plainJoins )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfShortMonths: aCase [

	<reason:
	'In CLDR the short months of dangi are the ones of chinese, which are an alias to the long ones there. ICU follows the alias inside dangi'
	kinds: #( 'calendar' 'calendarRange' )>
	^ (self calendarOf: aCase) name = 'dangi' and: [ self isDateRange: aCase withHabits: #( shortMonths ) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfSplits: aCase [
	"In Persian the pattern for two months is `LLL - MMM y G`, with its own word in the place of the line."

	<reason:
	'ICU finds the second date of a pattern in intervalFormats by a letter that comes again. A pattern with L for the first month and M for the second one has none, and V8 then writes the first date alone'
	kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( splits )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfStyles: aCase [
	"Chinese has only the full style for `ethiopic` and `coptic`. In Hong Kong the short one is then the one of `zh` in ICU, and the one of `generic` in `zh-Hans-HK` in CLDR."

	<reason:
	'ICU has one table for the four dateFormats of a calendar. When a parent of the language has one of its own there, ICU takes the other ones from this parent too'
	kinds: #( 'calendar' 'calendarRange' )>
	^ (MFIntlCalendar parentsOf: (self localeOf: aCase) withStylesFor: (self calendarOf: aCase)) anySatisfy: [ :name |
			  #( #(  ) #( joins ) #( plainJoins ) ) anySatisfy: [ :each |
					  self isDateRange: aCase withHabits: {
							  #again.
							  (#styles -> name) } , each ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfTimes: aCase [

	<reason:
	'The root of ICU has a copy of timeFormats in the generic calendar, where CLDR has an alias to the ones of the Gregorian calendar'
	kinds: #( 'calendar' 'calendarRange' )>
	^ (self gapsOf: aCase) anySatisfy: [ :each | self isDateRange: aCase withHabits: (each copyWithoutAll: #( joins plainJoins )) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfWeekday: aCase [

	<reason: 'ICU keeps the short weekday of a pattern in intervalFormats when a long one is asked for' kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( weekday )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfYearCycles: aCase [

	<reason: 'ICU takes the cycles of 60 years of the Chinese calendar for eras, and CLDR has no era in it' kinds:
	#( 'calendarRange' )>
	^ (self isChinese: aCase) and: [
			  #( #( yearCycles ) #( yearCycles joins ) #( yearCycles plainJoins ) ) anySatisfy: [ :each |
				  self isDateRange: aCase withHabits: each ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfZone: aCase [

	<reason: 'ICU shortens a zone name, because the skeletons in intervalFormats have one v' kinds: #( 'dateRange' )>
	^ self isDateRange: aCase withHabits: #( zone )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitsOfCalendars: aCase [

	<reason: 'Several gaps in the files of ICU for the calendars other than the Gregorian one, see MFIntlCalendar' kinds:
	#( 'calendar' 'calendarRange' )>
	^ (self gapsOf: aCase) anySatisfy: [ :each | self isDateRange: aCase withHabits: each ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitsTogether: aCase [
	"The methods whose names start with `hasHabitOf` have one of them. The parts of the day are asked for by themselves: ICU does not name them in all calendars."

	<reason: 'Several habits of ICU and V8 in ranges of dates together, see MFIntlDateRangeFormat' kinds: #( 'dateRange' )>
	^ {
		  MFIntlDateRangeFormat habits.
		  (MFIntlDateRangeFormat habits copyWithout: #dayPeriod) } anySatisfy: [ :habits |
		  (self gapsOf: aCase) , #( #(  ) ) anySatisfy: [ :each | self isDateRange: aCase withHabits: habits , each ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasLargeNumber: aCase [

	<reason: 'ICU chooses the plural of a number over 2^53 from a Float' kinds: #( 'unit' 'currency' )>
	^ ((self numbersOf: aCase) anySatisfy: [ :each | each abs > (2 raisedTo: 53) ]) and: [
		  (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasLatinNames: aCase [
	"Before 1970 the name of the zone can differ too."

	<reason: 'ICU takes the names of sr-Cyrl-ME from sr-Latn-ME' kinds: #( 'unit' 'currency' 'date' )>
	| expected |
	(aCase at: 'locale') = 'sr-Cyrl-ME' ifFalse: [ ^ false ].
	expected := self digitsIn: (self simplified: (aCase at: 'text')).
	(self digitsIn: (self simplified: (aCase at: 'ours'))) = expected ifTrue: [ ^ true ].
	^ ((aCase at: 'options') includesKey: 'skeleton') and: [
			  #( true false ) anySatisfy: [ :isLong |
				  (self digitsIn: (self simplified: (self textWithOldZoneFor: aCase isLong: isLong))) = expected ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasNoLongForm: aCase [

	<reason: 'The files of ICU lack the long compact forms that a language gets from the root' kinds: #( 'number' )>
	^ (#( 'ast' 'ps' 'wo' ) includes: (self localeOf: aCase) id language) and: [
		  ((aCase at: 'options') at: 'pharo:compactDisplay' ifAbsent: [ nil ]) = 'long' ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasNoPairOfPlurals: aCase [

	<reason:
	'CLDR names no plural category for this pair in pluralRanges. LDML then takes the one of the second number, and ICU takes other'
	kinds: #( 'cardinalRange' 'unitRange' 'currencyRange' )>
	^ (self textWithIntlRangesFor: aCase) = (aCase at: 'text')
]

{ #category : 'explaining' }
MFIntlComparison >> hasOldZoneName: aCase [
	"A language can write the long name where the short one is asked for, as Greek does."

	<reason: 'ICU has no zone names before 1970' kinds: #( 'date' )>
	^ (self hasPlainSpaces: aCase) not and: [
		  #( true false ) anySatisfy: [ :isLong | (self simplified: (self textWithOldZoneFor: aCase isLong: isLong)) = (self simplified: (aCase at: 'text')) ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOneNamePattern: aCase [
	"`unitPattern` in `currencyFormats` of CLDR can be different for each numbering system: Chinese has none of its space for the digits 0 to 9. The files of ICU have one table for the language."

	<reason: 'ICU has one unitPattern of currencyFormats for all numbering systems of a language' kinds: #( 'currency' )>
	^ (self isCurrencyName: aCase) and: [
			  ((aCase at: 'options') includesKey: 'pharo:numberingSystem') and: [
				  ((aCase at: 'ours') copyWithout: Character space) = ((aCase at: 'text') copyWithout: Character space) ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherEra: aCase [
	"Only the digits are compared then. Habits of ICU in ranges can come on top."

	<reason: 'CLDR 48 has other letters for the era 0 of ethiopic-amete-alem than for the same era of ethiopic, and CLDR 49 the same'
	kinds: #( 'calendar' 'calendarRange' )>
	| language gaps |
	language := (self localeOf: aCase) id language.
	((self calendarOf: aCase) name = 'ethioaa' and: [ #( 'ff' 'sc' ) includes: language ]) ifFalse: [ ^ false ].
	gaps := (self gapsOf: aCase) copyWithFirst: #(  ).
	^ {
		  #(  ).
		  #( again ).
		  MFIntlDateRangeFormat habits } anySatisfy: [ :habits |
			  gaps anySatisfy: [ :each |
					  #( true false ) anySatisfy: [ :isLong |
							  | other |
							  other := aCase copy.
							  other at: 'ours' put: (self textFor: aCase habits: habits , each).
							  (self digitsIn: (self simplified: (self textWithOldZoneFor: other isLong: isLong)))
							  = (self digitsIn: (self simplified: (aCase at: 'text'))) ] ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherJoin: aCase [
	"Before 1970 the name of the zone can differ too."

	<reason: 'The files of ICU for fr-ML lack the pattern that joins a date and a time' kinds: #( 'date' )>
	| skeleton expected |
	(aCase at: 'locale') = 'fr-ML' ifFalse: [ ^ false ].
	skeleton := (aCase at: 'options') at: 'skeleton'.
	expected := self withoutCommas: (aCase at: 'text').
	^ (self withoutCommas: (aCase at: 'ours')) = expected or: [
		  (self withoutCommas: (self textWithOldZoneFor: aCase isLong: (skeleton endsWith: 'zzzz'))) = expected ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherMidnight: aCase [
	"Before 1970 the name of the zone can differ too, or be an offset such as GMT-0:25."

	<reason: 'JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese' kinds: #( 'date' )>
	| skeleton |
	skeleton := (aCase at: 'options') at: 'skeleton'.
	((self localeOf: aCase) id language = 'ja' and: [ skeleton includes: $h ]) ifFalse: [ ^ false ].
	^ {
		  (aCase at: 'ours').
		  (self textWithOldZoneFor: aCase isLong: (skeleton endsWith: 'zzzz')) } anySatisfy: [ :ours |
		  self isText: (aCase at: 'text') withMidnight: ours ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherNameOrder: aCase [

	<reason: 'ICU always writes the name of a currency after the amount in Burmese' kinds: #( 'currency' )>
	^ (self localeOf: aCase) id language = 'my' and: [
		  (self isCurrencyName: aCase) and: [ (aCase at: 'ours') sorted = (aCase at: 'text') sorted ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasPercentPattern: aCase [

	<reason: 'ICU writes the unit percent as :percent does, not with the pattern of the unit' kinds: #( 'unit' )>
	^ ((aCase at: 'options') at: 'unit') = 'percent' and: [ (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasPersianLeapYear: aCase [

	<reason:
	'ICU has a list of single years after 1501 in which the Persian calendar leaves the cycle of 33 years, and CLDR does not have it'
	kinds: #( 'calendar' 'calendarRange' )>
	^ (self calendarOf: aCase) name = 'persian' and: [
		  (self momentsOf: aCase) anySatisfy: [ :each | (each inCalendar: (self calendarOf: aCase)) calendarDate year > 1501 ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasPlainSpaces: aCase [

	<reason: 'V8 writes a plain space in the place of U+202F' kinds: #( 'date' )>
	^ (self plainSpacesIn: (aCase at: 'ours')) = (self plainSpacesIn: (aCase at: 'text'))
]

{ #category : 'explaining' }
MFIntlComparison >> hasPluralBeforeRounding: aCase [
	"762,194 seconds are 762K in both. ICU then takes the word for 762,194 and not the one for 762,000."

	<reason: 'ICU chooses the word after a compact number from the whole number, not from its rounded digits' kinds: #( 'unit' 'currency' )>
	| options whole text |
	options := (aCase at: 'options') copy.
	(options removeKey: 'pharo:notation' ifAbsent: [ nil ]) = 'compact' ifFalse: [ ^ false ].
	(self untilLastDigit: (aCase at: 'ours')) = (self untilLastDigit: (aCase at: 'text')) ifFalse: [ ^ false ].
	(options includesKey: 'unit')
		ifTrue: [ options at: 'maximumFractionDigits' put: 0 ]
		ifFalse: [ options at: 'fractionDigits' ifAbsentPut: [ 0 ] ].
	whole := aCase copy.
	whole at: 'options' put: options.
	text := self textFor: whole.
	^ (aCase at: 'text') endsWith: (text allButFirst: (self untilLastDigit: text) size) trim
]

{ #category : 'explaining' }
MFIntlComparison >> hasPrefixOutsideUnit: aCase [
	"In Swahili `lita -12`, but `-lita 12-3` with the digits `arab`, whose pattern for ranges lets both numbers share the sign. In Sinhala the compact form of a million stands before the number, and changes places with the unit."

	<reason:
	'ICU writes a sign or a compact form that both numbers of a range share before the unit, and the one of a single number after it'
	kinds: #( 'unitRange' )>
	| hasPrefix |
	hasPrefix := ((aCase at: 'options') at: 'pharo:notation' ifAbsent: [ nil ]) = 'compact' or: [
		             (aCase at: 'value') allSatisfy: [ :each | each beginsWith: '-' ] ].
	^ hasPrefix and: [ (aCase at: 'ours') sorted = (aCase at: 'text') sorted ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasRulesOfLanguage: aCase [
	"The parent of pt-AO is pt-PT and the one of hi-Latn is en-IN. Only the words can be different then."

	<reason: 'ICU searches plural rules by cutting the name, not by the parents of CLDR' kinds:
	#( 'cardinal' 'ordinal' 'unit' 'currency' 'number' 'relativeTime' )>
	| locale |
	locale := self localeOf: aCase.
	(locale parentNames anySatisfy: [ :each |
		 each = 'pt-PT' or: [ each ~= 'root' and: [ (each copyUpTo: $-) ~= locale id language ] ] ]) ifFalse: [ ^ false ].
	^ (self withoutWords: (aCase at: 'ours')) = (self withoutWords: (aCase at: 'text'))
]

{ #category : 'explaining' }
MFIntlComparison >> hasSignsOfEscudo: aCase [
	"The escudo of Cape Verde has the decimal sign $: 1$50. ICU then writes 1$50 € too, and the symbol beside the name of a currency."

	<reason: 'ICU writes all currencies in pt-CV with the signs of the escudo' kinds: #( 'currency' )>
	^ (aCase at: 'locale') = 'pt-CV' and: [ (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasSymbolBesideName: aCase [

	<reason: 'ICU writes the symbol beside the name when the currency has a pattern of its own' kinds: #( 'currency' )>
	| currency |
	currency := ((self localeOf: aCase) sectionAt: 'currencies') at: ((aCase at: 'options') at: 'currency') ifAbsent: [ ^ false ].
	^ (self isCurrencyName: aCase) and: [
		  (currency includesKey: 'pattern') and: [
			  ((aCase at: 'text') copyReplaceAll: (currency at: 'symbol' ifAbsent: [ '' ]) with: '') = (aCase at: 'ours') ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasWeekYear: aCase [

	<reason:
	'CLDR has the letter Y in some patterns of the generic calendar, and ICU writes the Gregorian year for it in some calendars'
	kinds: #( 'calendar' 'calendarRange' )>
	| finder skeleton |
	(self calendarOf: aCase) name = 'gregorian' ifTrue: [ ^ false ].
	finder := MFDatePatternFinder for: (self localeOf: aCase) calendar: (self calendarOf: aCase).
	skeleton := (aCase at: 'options') at: 'skeleton'.
	^ {
		  skeleton.
		  ('yMd' , skeleton) } anySatisfy: [ :each | (finder patternFor: each) text includes: $Y ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasWordForFraction: aCase [
	"0.001 seconds are `now` in ICU, and `in 0.001 seconds` here and in the rules of ECMAScript."

	<reason: 'ICU rounds a relative time to two digits before it looks for a word' kinds: #( 'relativeTime' )>
	| number whole |
	number := (MFDecimal readFrom: (aCase at: 'value')) asNumber.
	(((aCase at: 'options') at: 'numeric' ifAbsent: [ nil ]) = 'auto' and: [ (number - number rounded) abs <= (1 / 200) ]) ifFalse: [
		^ false ].
	whole := aCase copy
		         at: 'value' put: number rounded printString;
		         yourself.
	^ (self textFor: whole) = (aCase at: 'text')
]

{ #category : 'initialization' }
MFIntlComparison >> initialize [

	super initialize.
	locales := Dictionary new.
	counts := Bag new.
	differences := OrderedCollection new.
	explained := Dictionary new.
	reasons := (Pragma allNamed: #reason:kinds: in: self class) sorted: [ :a :b | a methodSelector <= b methodSelector ]
]

{ #category : 'private' }
MFIntlComparison >> intlRangeLocaleOf: aCase [

	^ locales at: (self nameOfIntlRangeLocaleOf: aCase) ifAbsentPut: [ MFIntlRangeLocale of: (self localeOf: aCase) ]
]

{ #category : 'private' }
MFIntlComparison >> isChinese: aCase [

	^ #( 'chinese' 'dangi' ) includes: (self calendarOf: aCase) name
]

{ #category : 'explaining' }
MFIntlComparison >> isCompactFormOfLanguage: aCase [
	"1781 has a short form in bs, and none in bs-Cyrl. `Intl.PluralRules` knows only bs."

	<reason: 'JavaScript chooses a compact plural with the short forms of the language, not of its script' kinds: #( 'cardinal' 'ordinal' )>
	| id language |
	id := (self localeOf: aCase) id.
	(id script isNotNil and: [ ((aCase at: 'options') at: 'pharo:notation' ifAbsent: [ nil ]) = 'compact' ]) ifFalse: [ ^ false ].
	language := aCase copy.
	language at: 'locale' put: id language.
	^ (self textFor: language) = (aCase at: 'text')
]

{ #category : 'private' }
MFIntlComparison >> isCurrencyName: aCase [

	^ ((aCase at: 'options') at: 'currencyDisplay' ifAbsent: [ nil ]) = 'name'
]

{ #category : 'private' }
MFIntlComparison >> isDateRange: aCase withHabits: symbols [

	| other expected |
	other := aCase copy.
	other at: 'ours' put: (self textFor: aCase habits: symbols).
	expected := self simplified: (aCase at: 'text').
	^ (other at: 'ours') ~= (aCase at: 'ours') and: [
			  (self simplified: (other at: 'ours')) = expected or: [
				  #( true false ) anySatisfy: [ :isLong | (self simplified: (self textWithOldZoneFor: other isLong: isLong)) = expected ] ] ]
]

{ #category : 'private' }
MFIntlComparison >> isDigit: aCharacter [
	"In any numbering system. The class Unicode of Pharo does not know the digits that Unicode added last."

	allDigits ifNil: [ allDigits := (data supplementalAt: 'digits') values flatCollect: [ :each | each asArray ] as: Set ].
	^ allDigits includes: aCharacter
]

{ #category : 'explaining' }
MFIntlComparison >> isManyBeforeOne: aCase [
	"In French and Portuguese 7E-1 is `one` because its whole part is 0, and `many` because its exponent is not from 0 to 5. CLDR has no example with a negative exponent."

	<reason: 'ICU tries the plural rule of many before the one of one, and a negative exponent fits both' kinds:
	#( 'cardinal' 'unit' 'currency' )>
	^ (#( 'fr' 'pt' ) includes: (self localeOf: aCase) id language) and: [
			  (#( 'scientific' 'engineering' ) includes: ((aCase at: 'options') at: 'pharo:notation' ifAbsent: [ nil ])) and: [
					  ((self numbersOf: aCase) anySatisfy: [ :each | each abs < 1 ]) and: [
						  (self digitsIn: (aCase at: 'ours')) = (self digitsIn: (aCase at: 'text')) ] ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> isPairOfEquals: aCase [
	"`Intl.NumberFormat` writes `~1 dan` in Slovenian for a range from 1 to 1, and `Intl.PluralRules` answers `few`, the category of 1-1 days."

	<reason:
	'Two numbers with the same digits are written once, with the plural of one number. Intl.PluralRules answers the one of the pair in pluralRanges'
	kinds: #( 'cardinalRange' )>
	| texts category |
	texts := (aCase at: 'value') collect: [ :each |
			         | single |
			         single := aCase copy.
			         single
				         at: 'kind' put: 'number';
				         at: 'value' put: each.
			         self textFor: single ].
	texts first = texts last ifFalse: [ ^ false ].
	category := aCase at: 'ours'.
	^ ((self intlRangeLocaleOf: aCase) rangeCategoryFrom: category to: category) = (aCase at: 'text')
]

{ #category : 'testing' }
MFIntlComparison >> isRange: aCase [

	^ (aCase at: 'kind') endsWith: 'Range'
]

{ #category : 'private' }
MFIntlComparison >> isText: aString withMidnight: ours [

	^ {
		  $:.
		  (Character codePoint: 16r6642) } anySatisfy: [ :each |
			  | index |
			  index := ours indexOfSubCollection: {
					           $0.
					           each }.
			  index > 0 and: [ aString = (ours copyReplaceFrom: index to: index with: '12') ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> isZero: aCharacter [

	^ (data supplementalAt: 'digits') anySatisfy: [ :each | each first = aCharacter ]
]

{ #category : 'comparing' }
MFIntlComparison >> listTextFor: aCase [

	| options |
	options := aCase at: 'options'.
	^ (MFListFormat locale: (self localeOf: aCase))
		  type: (options at: 'type');
		  width: (options at: 'style');
		  format: (aCase at: 'value')
]

{ #category : 'private' }
MFIntlComparison >> localeOf: aCase [

	^ locales at: (aCase at: 'locale') ifAbsentPut: [ data localeNamed: (aCase at: 'locale') ]
]

{ #category : 'private' }
MFIntlComparison >> momentsOf: aCase [
	"The one date of the case, or the two of a range."

	| zone |
	zone := MFTimeZone named: ((aCase at: 'options') at: 'timeZone').
	^ (self valuesOf: aCase) collect: [ :each | (MFMoment readFrom: each) inZone: zone ]
]

{ #category : 'private' }
MFIntlComparison >> nameOfIntlRangeLocaleOf: aCase [

	^ (aCase at: 'locale') , ' with the ranges of Intl'
]

{ #category : 'private' }
MFIntlComparison >> numbersOf: aCase [

	^ (self valuesOf: aCase) collect: [ :each | (MFDecimal readFrom: each) asNumber ]
]

{ #category : 'explaining' }
MFIntlComparison >> plainSpacesIn: aString [

	^ aString copyReplaceAll: (Character codePoint: 16r202F) asString with: ' '
]

{ #category : 'comparing' }
MFIntlComparison >> rangeTextFor: aCase [

	^ self format: ('\{$v {1}\}' format: { (self functionOf: aCase named: (self singleKindOf: aCase)) }) for: aCase
]

{ #category : 'private' }
MFIntlComparison >> rangeTextFor: aCase habits: symbols [

	| moments |
	moments := self momentsOf: aCase.
	^ (MFIntlDateRangeFormat
		   locale: (self localeOf: aCase)
		   skeleton: ((aCase at: 'options') at: 'skeleton')
		   calendar: (self calendarOf: aCase habits: symbols)
		   habits: symbols) textFrom: moments first to: moments last
]

{ #category : 'comparing' }
MFIntlComparison >> relativeTimeTextFor: aCase [

	| format options |
	options := aCase at: 'options'.
	format := (MFRelativeTimeFormat locale: (self localeOf: aCase))
		          width: (options at: 'style');
		          numeric: (options at: 'numeric' ifAbsent: [ #always ]) asSymbol;
		          yourself.
	options at: 'pharo:numberingSystem' ifPresent: [ :system | format numberingSystem: system ].
	^ String streamContents: [ :stream |
			  (format partsFor: (MFDecimal readFrom: (aCase at: 'value')) unit: (options at: 'unit')) do: [ :each |
				  stream nextPutAll: each value ] ]
]

{ #category : 'private' }
MFIntlComparison >> simplified: aString [
	"Plain spaces, and no zero before another digit at the start of a number."

	| previous |
	previous := Character space.
	^ String streamContents: [ :stream |
			  | text |
			  text := self plainSpacesIn: aString.
			  text withIndexDo: [ :each :index |
					  ((self isZero: each) and: [
						   (self isDigit: previous) not and: [ index < text size and: [ self isDigit: (text at: index + 1) ] ] ]) ifFalse: [
						  stream nextPut: each ].
					  previous := each ] ]
]

{ #category : 'private' }
MFIntlComparison >> singleKindOf: aCase [
	"The kind of a single number for a range: `unit` for `unitRange`."

	^ (aCase at: 'kind') withoutSuffix: 'Range'
]

{ #category : 'private' }
MFIntlComparison >> textFor: aCase [

	| kind |
	kind := aCase at: 'kind'.
	^ self writers
		  at: kind
		  ifPresent: [ :selector | self perform: selector with: aCase ]
		  ifAbsent: [ self format: ('\{$v {1}\}' format: { (self functionOf: aCase named: kind) }) for: aCase ]
]

{ #category : 'private' }
MFIntlComparison >> textFor: aCase habits: symbols [
	"What the case would be with some habits of ICU and V8."

	^ (self isRange: aCase)
		  ifTrue: [ self rangeTextFor: aCase habits: symbols ]
		  ifFalse: [ self dateTextFor: aCase habits: symbols ]
]

{ #category : 'private' }
MFIntlComparison >> textWithIntlRangesFor: aCase [

	| other |
	self intlRangeLocaleOf: aCase.
	other := aCase copy.
	other at: 'locale' put: (self nameOfIntlRangeLocaleOf: aCase).
	^ self textFor: other
]

{ #category : 'private' }
MFIntlComparison >> textWithOldZoneFor: aCase isLong: aBoolean [
	"My text, with the distance from UTC in the place of the name of the zone for the dates before 1970."

	| moments names text |
	text := aCase at: 'ours'.
	(((aCase at: 'options') at: 'skeleton') includes: $z) ifFalse: [ ^ text ].
	names := MFZoneNames for: (self localeOf: aCase).
	moments := self momentsOf: aCase.
	moments withIndexDo: [ :moment :index |
			moment year < 1970 ifTrue: [
					| name start |
					name := names nameFor: moment isLong: aBoolean.
					start := index = 1
						         ifTrue: [ text indexOfSubCollection: name ]
						         ifFalse: [ text findLastOccurrenceOfString: name startingAt: 1 ].
					start > 0 ifTrue: [
						text := text copyReplaceFrom: start to: start + name size - 1 with: (names offsetTextFor: moment offset isLong: aBoolean) ] ] ].
	^ text
]

{ #category : 'private' }
MFIntlComparison >> untilLastDigit: aString [

	^ aString first: (aString findLast: [ :each | self isDigit: each ])
]

{ #category : 'private' }
MFIntlComparison >> valuesOf: aCase [
	"The one value of the case, or the two of a range."

	| value |
	value := aCase at: 'value'.
	^ (self isRange: aCase)
		  ifTrue: [ value ]
		  ifFalse: [ { value } ]
]

{ #category : 'private' }
MFIntlComparison >> withoutCommas: aString [

	^ self simplified: (aString copyWithout: $,)
]

{ #category : 'private' }
MFIntlComparison >> withoutWords: aString [
	"The digits and signs, without the letters and the spaces beside them."

	^ aString reject: [ :each | each isLetter or: [ each isSeparator or: [ each = Character nbsp ] ] ]
]

{ #category : 'private' }
MFIntlComparison >> writers [
	"What writes the kinds of cases that are more than a function with options. All others have the name of their function."

	^ {
		  ('cardinal' -> #categoryFor:).
		  ('ordinal' -> #categoryFor:).
		  ('cardinalRange' -> #categoryFor:).
		  ('numberRange' -> #rangeTextFor:).
		  ('percentRange' -> #rangeTextFor:).
		  ('currencyRange' -> #rangeTextFor:).
		  ('unitRange' -> #rangeTextFor:).
		  ('dateRange' -> #dateRangeTextFor:).
		  ('date' -> #dateTextFor:).
		  ('calendar' -> #dateTextFor:).
		  ('calendarRange' -> #dateRangeTextFor:).
		  ('relativeTime' -> #relativeTimeTextFor:).
		  ('list' -> #listTextFor:) } asDictionary
]
