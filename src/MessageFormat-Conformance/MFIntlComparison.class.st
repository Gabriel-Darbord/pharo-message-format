"
I compare random cases with the answers of `Intl` in Node. The program `checks/intl-cases.mjs` writes the cases, and `docs/conformance.md` says how to run both.

Numbers and plurals go through a whole message, such as `{$v :number minimumFractionDigits=2}`. Dates go through MFDateFormat with a skeleton, because `Intl` can ask for more combinations of fields than a message.

Give me the data of the CLDR version that `Intl` has. MFReleaseComparison finds what changed between this version and another one.

A difference has a reason only when I can write the text of `Intl` again, sign by sign, with a known habit of ICU or V8. MFIntlLocale, MFIntlCalendar and MFIntlDateRangeFormat have these habits. Each method with the pragma `reason:kinds:` tries one of them. A habit counts only for a case whose options and data have a place for it, and MFPlantedFault proves that a fault of the library is not taken for one.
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

{ #category : 'habits' }
MFIntlComparison >> addCurrencyHabitsOf: aCase to: aStream [

	| locale currencies |
	locale := self localeOf: aCase.
	currencies := locale sectionAt: 'currencies'.
	(currencies at: ((aCase at: 'options') at: 'currency') ifPresent: [ :each | self hasSigns: each ] ifAbsent: [ false ])
		ifTrue: [ aStream nextPut: #signs ]
		ifFalse: [
				(currencies at: (self regionCurrencyOf: aCase) ifPresent: [ :each | self hasSigns: each ] ifAbsent: [ false ]) ifTrue: [
					aStream nextPut: #regionSigns ] ].
	(self isCurrencyName: aCase) ifFalse: [ ^ self ].
	((aCase at: 'options') includesKey: 'pharo:numberingSystem') ifTrue: [ aStream nextPut: #latinPattern ].
	locale id language = 'my' ifTrue: [ aStream nextPut: #rootPattern ]
]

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
	^ (known isEmpty or: [ calendar name = 'gregory' ])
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

{ #category : 'habits' }
MFIntlComparison >> changed: aCase with: symbols [
	"A copy of the case with the options that ICU makes of the ones that were asked for."

	| other options |
	other := aCase copy.
	options := (aCase at: 'options') copy.
	other at: 'options' put: options.
	(symbols includes: #usualDigits) ifTrue: [ options removeKey: 'pharo:numberingSystem' ].
	(symbols includes: #language) ifTrue: [ other at: 'locale' put: (self localeOf: aCase) id language ].
	(symbols includes: #percent) ifTrue: [ self makePercent: other ].
	(symbols includes: #significant) ifTrue: [
			options
				at: 'minimumSignificantDigits' put: 1;
				at: 'maximumSignificantDigits' put: 21;
				at: 'minimumFractionDigits' put: 0;
				at: 'maximumFractionDigits' put: ((self singleKindOf: aCase) = 'percent'
						 ifTrue: [ 0 ]
						 ifFalse: [ 3 ]) ].
	^ other
]

{ #category : 'habits' }
MFIntlComparison >> commonHabitsOf: aCase [
	"The habits that can come with all others in a date with a time zone, one Array for each way to have some of them."

	| hasOldZone |
	(((aCase at: 'options') at: 'skeleton') includes: $z) ifFalse: [ ^ #( #(  ) ) ].
	hasOldZone := (self momentsOf: aCase) anySatisfy: [ :each | each utcSeconds < 0 ].
	^ hasOldZone
		  ifTrue: [ #( #(  ) #( hours ) #( oldZones ) #( hours oldZones ) ) ]
		  ifFalse: [ #( #(  ) #( hours ) ) ]
]

{ #category : 'comparing' }
MFIntlComparison >> compare: aCase [

	| text |
	counts add: (aCase at: 'kind').
	counts size \\ 1000 = 0 ifTrue: [ self forgetLocales ].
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

{ #category : 'habits' }
MFIntlComparison >> dateLocaleOf: aCase habits: symbols [

	| known |
	known := symbols select: [ :each | #( latinNames oldZones parentJoins ) includes: each ].
	^ locales at: (self nameOfLocaleOf: aCase habits: known) ifAbsent: [ self localeOf: aCase ]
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

	^ (MFDateFormat
		   locale: (self localeOf: aCase)
		   skeleton: ((aCase at: 'options') at: 'skeleton')
		   calendar: (self calendarOf: aCase)) textFor: (self momentsOf: aCase) first
]

{ #category : 'habits' }
MFIntlComparison >> dateTextFor: aCase habits: symbols [

	| locale calendar skeleton moments |
	locale := self dateLocaleOf: aCase habits: symbols.
	calendar := self calendarOf: aCase habits: symbols.
	skeleton := (aCase at: 'options') at: 'skeleton'.
	moments := self momentsOf: aCase.
	^ (self isRange: aCase)
		  ifTrue: [
				  (MFIntlDateRangeFormat
					   locale: locale
					   skeleton: skeleton
					   calendar: calendar
					   habits: symbols) textFrom: moments first to: moments last ]
		  ifFalse: [
				  (MFIntlDateRangeFormat
					   single: skeleton
					   locale: locale
					   calendar: calendar
					   habits: symbols) textFor: moments first ]
]

{ #category : 'accessing' }
MFIntlComparison >> differences [
	"The cases with another answer. My answer is at the key `ours`."

	^ differences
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
MFIntlComparison >> forgetLocales [
	"Each locale keeps the patterns of each calendar that was asked for, and all of them together do not fit in the memory of an image."

	locales := Dictionary new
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
	"The habits of a calendar that can meet in a date of this language, with the ones that only this calendar or this language has."

	| gaps own |
	gaps := MFIntlCalendar gapsOf: (self localeOf: aCase).
	own := self ownDateHabitsOf: aCase.
	^ own isEmpty
		  ifTrue: [ gaps ]
		  ifFalse: [ gaps , { own } , (gaps collect: [ :each | each , own ]) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasCalendarHabitsTogether: aCase [

	<reason: 'Several gaps in the files of ICU for the calendars other than the Gregorian one, see MFIntlCalendar' kinds:
	#( 'calendar' 'calendarRange' )>
	^ (self gapsOf: aCase) anySatisfy: [ :each | self isDate: aCase writtenWith: each ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasCompactFormOfLanguage: aCase [
	"1781 has a short form in bs, and none in bs-Cyrl. `Intl.PluralRules` knows only bs."

	<reason: 'JavaScript chooses a compact plural with the short forms of the language, not of its script' kinds:
	#( 'cardinal' 'ordinal' )>
	^ self is: aCase writtenWith: #language
]

{ #category : 'explaining' }
MFIntlComparison >> hasDefaultDigits: aCase [
	"JavaScript then takes from 1 to 21 significant digits as if they were asked for, and up to 3 digits of a fraction, or none in a percentage."

	<reason: 'JavaScript drops the rounding of compact forms when roundingPriority stands alone' kinds:
	#( 'number' 'percent' 'cardinal' 'ordinal' )>
	^ self is: aCase writtenWith: #significant
]

{ #category : 'explaining' }
MFIntlComparison >> hasElevenThousand: aCase [
	"LDML has the example `10 u 11.000`, and the value 11.23 million too. ICU has `u` before 11 alone and before 11 with a space."

	<reason: 'LDML writes `u` before 11 thousand and before 11 with a fraction in Spanish, and ICU only before 11 itself' kinds:
	#( 'list' )>
	| last |
	(self localeOf: aCase) id language = 'es' ifFalse: [ ^ false ].
	last := (aCase at: 'value') last.
	^ (last matchesRegex: '11((\d\d\d)+([^\d].*)?|[^\d\s].*)') and: [
		  (aCase at: 'ours') = ((aCase at: 'text') copyReplaceAll: ' o ' , last with: ' u ' , last) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasForgottenLatinDigits: aCase [

	<reason: 'V8 writes a range in the default digits of the language when the digits latn are asked for' kinds:
	#( 'numberRange' 'percentRange' 'currencyRange' 'unitRange' )>
	^ self is: aCase writtenWith: #usualDigits
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfAgain: aCase [

	<reason:
	'V8 makes a second skeleton from the pattern of one date. ICU then finds a style of timeFormats or dateFormats in the place of the pattern in availableFormats'
	kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( again )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfDayPeriod: aCase [

	<reason:
	'ICU keeps one pattern for a and B in intervalFormats, and names the finer parts of the day when the language has B there or in the pattern h of availableFormats'
	kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( dayPeriod )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfDigits: aCase [

	<reason:
	'ICU forgets the two digits asked for in a date with two times when no skeleton in intervalFormats fits the times, such as with seconds'
	kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( digits )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfEras: aCase [

	<reason:
	'ICU finds no pattern in intervalFormats for two eras, or for two years, when CLDR has none with the era or the year added to the nearest skeleton, and writes neither'
	kinds: #( 'calendarRange' )>
	^ self isDate: aCase writtenWith: #( eras )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfJoins: aCase [

	<reason:
	'The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes the ones of the Gregorian calendar'
	kinds: #( 'calendar' 'calendarRange' )>
	^ self isDate: aCase writtenWith: #( joins )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfLeapMonths: aCase [

	<reason: 'ICU takes a leap month for the month before it, because both have the same number' kinds: #( 'calendarRange' )>
	^ (self isChinese: aCase) and: [ self isDate: aCase writtenWith: #( leapMonths ) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfLetters: aCase [

	<reason:
	'ICU searches intervalFormats with the letters L, c and Y of a month, weekday or year in the pattern of one date, and CLDR has M, E and y there'
	kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( letters )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfPlainJoins: aCase [

	<reason:
	'The root of ICU has no alias for dateTimeFormats with the type atTime in the calendars other than the Gregorian one, and takes dateTimeFormats without a type when the language has none with it in the Gregorian calendar either'
	kinds: #( 'calendar' 'calendarRange' )>
	^ self isDate: aCase writtenWith: #( plainJoins )
]

{ #category : 'reasons' }
MFIntlComparison >> hasHabitOfSeconds: aCase [

	<reason:
	'ICU adds no day, month, year or era to a range of dates with a time when no skeleton in intervalFormats fits the time, such as with seconds. Both dates can then look the same'
	kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( seconds )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfShortMonths: aCase [

	<reason:
	'In CLDR the short months of dangi are the ones of chinese, which are an alias to the long ones there. ICU follows the alias inside dangi'
	kinds: #( 'calendar' 'calendarRange' )>
	^ self isDate: aCase writtenWithOwn: #shortMonths
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfSplits: aCase [
	"In Persian the pattern for two months is `LLL - MMM y G`, with its own word in the place of the line."

	<reason:
	'ICU finds the second date of a pattern in intervalFormats by a letter that comes again. A pattern with L for the first month and M for the second one has none, and V8 then writes the first date alone'
	kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( splits )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfStyles: aCase [
	"Chinese has only the full style for `ethiopic` and `coptic`. In Hong Kong the short one is then the one of `zh` in ICU, and the one of `generic` in `zh-Hans-HK` in CLDR."

	<reason:
	'ICU has one table for the four dateFormats of a calendar. When a parent of the language has one of its own there, ICU takes the other ones from this parent too'
	kinds: #( 'calendar' 'calendarRange' )>
	^ (MFIntlCalendar parentsOf: (self localeOf: aCase) withStylesFor: (self calendarOf: aCase)) anySatisfy: [ :name |
			  #( #(  ) #( joins ) #( plainJoins ) ) anySatisfy: [ :each |
					  self isDate: aCase writtenWith: {
							  #again.
							  (#styles -> name) } , each ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfTimes: aCase [

	<reason:
	'The root of ICU has a copy of timeFormats in the generic calendar, where CLDR has an alias to the ones of the Gregorian calendar'
	kinds: #( 'calendar' 'calendarRange' )>
	^ (MFIntlCalendar gapsOf: (self localeOf: aCase)) anySatisfy: [ :each |
		  self isDate: aCase writtenWith: (each copyWithoutAll: #( joins plainJoins )) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfWeekday: aCase [

	<reason: 'ICU keeps the short weekday of a pattern in intervalFormats when a long one is asked for' kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( weekday )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfYearCycles: aCase [

	<reason: 'ICU takes the cycles of 60 years of the Chinese calendar for eras, and CLDR has no era in it' kinds:
	#( 'calendarRange' )>
	^ (self isChinese: aCase) and: [
			  #( #( yearCycles ) #( yearCycles joins ) #( yearCycles plainJoins ) ) anySatisfy: [ :each |
				  self isDate: aCase writtenWith: each ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitOfZone: aCase [

	<reason: 'ICU shortens a zone name, because the skeletons in intervalFormats have one v' kinds: #( 'dateRange' )>
	^ self isDate: aCase writtenWith: #( zone )
]

{ #category : 'explaining' }
MFIntlComparison >> hasHabitsTogether: aCase [
	"The methods whose names start with `hasHabitOf` have one of them. The parts of the day are asked for by themselves: ICU does not name them in all calendars."

	<reason: 'Several habits of ICU and V8 in ranges of dates together, see MFIntlDateRangeFormat' kinds: #( 'dateRange' )>
	^ {
		  MFIntlDateRangeFormat habits.
		  (MFIntlDateRangeFormat habits copyWithout: #dayPeriod) } anySatisfy: [ :habits |
		  (self gapsOf: aCase) , #( #(  ) ) anySatisfy: [ :each | self isDate: aCase writtenWith: habits , each ] ]
]

{ #category : 'reasons' }
MFIntlComparison >> hasHourLength: aCase [

	<reason:
	'V8 asks ICU for an hour with one digit. Only the patterns of availableFormats for this skeleton keep their two digits, and a time with seconds and a zone comes from timeFormats'
	kinds: #( 'date' )>
	^ self isDate: aCase writtenWith: #( hours )
]

{ #category : 'explaining' }
MFIntlComparison >> hasLargeNumber: aCase [

	<reason: 'ICU chooses the plural of a number over 2^53 from a Float' kinds: #( 'unit' 'currency' )>
	^ self is: aCase writtenWith: #large
]

{ #category : 'explaining' }
MFIntlComparison >> hasLatinNames: aCase [

	<reason: 'ICU takes the names of sr-Cyrl-ME from sr-Latn-ME' kinds: #( 'unit' 'currency' 'date' )>
	^ (self isDate: aCase)
		  ifTrue: [ self isDate: aCase writtenWithOwn: #latinNames ]
		  ifFalse: [ self is: aCase writtenWith: #latinNames ]
]

{ #category : 'testing' }
MFIntlComparison >> hasLostRounding: aCase [

	| options |
	options := aCase at: 'options'.
	^ (self isCompact: aCase) and: [
			  (options includesKey: 'roundingPriority') and: [
				  options keys noneSatisfy: [ :each | (each endsWith: 'Digits') and: [ each ~= 'minimumIntegerDigits' ] ] ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasManyBeforeOne: aCase [
	"In French and Portuguese 7E-1 is `one` because its whole part is 0, and `many` because its exponent is not from 0 to 5. CLDR has no example with a negative exponent."

	<reason: 'ICU tries the plural rule of many before the one of one, and a negative exponent fits both' kinds:
	#( 'cardinal' 'unit' 'currency' )>
	^ self is: aCase writtenWith: #many
]

{ #category : 'private' }
MFIntlComparison >> hasNameOutsideNumbers: aCase [
	"Whether a word stands beside both numbers of a range: a unit, a percent sign or the name of a currency."

	^ (self isRange: aCase) and: [ (#( 'unit' 'percent' ) includes: (self singleKindOf: aCase)) or: [ self isCurrencyName: aCase ] ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasNoLongForm: aCase [

	<reason: 'The files of ICU lack the long compact forms that a language gets from the root' kinds: #( 'number' )>
	^ self is: aCase writtenWith: #longForms
]

{ #category : 'explaining' }
MFIntlComparison >> hasNoPairOfPlurals: aCase [

	<reason:
	'CLDR names no plural category for this pair in pluralRanges. LDML then takes the one of the second number, and ICU takes other'
	kinds: #( 'cardinalRange' 'unitRange' 'currencyRange' )>
	^ self is: aCase writtenWith: #ranges
]

{ #category : 'explaining' }
MFIntlComparison >> hasNumberHabitsTogether: aCase [

	<reason: 'Several of these habits of ICU and V8 together, see MFIntlLocale' kinds:
	#( 'cardinal' 'ordinal' 'number' 'percent' 'currency' 'unit' 'relativeTime' )>
	| habits text |
	habits := self numberHabitsOf: aCase.
	text := aCase at: 'text'.
	2 to: (habits size min: 4) do: [ :size |
	habits combinations: size atATimeDo: [ :each | (self textFor: aCase habits: each copy) = text ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'reasons' }
MFIntlComparison >> hasOldZoneName: aCase [

	<reason: 'ICU has no metazones before 1970, and writes the distance from UTC in the place of their names' kinds: #( 'date' )>
	^ self isDate: aCase writtenWith: #( oldZones )
]

{ #category : 'explaining' }
MFIntlComparison >> hasOneNamePattern: aCase [
	"`unitPattern` in `currencyFormats` of CLDR can be different for each numbering system: Chinese has none of its space for the digits 0 to 9. The files of ICU have one table for the language."

	<reason: 'ICU has one unitPattern of currencyFormats for all numbering systems of a language' kinds: #( 'currency' )>
	^ self is: aCase writtenWith: #latinPattern
]

{ #category : 'testing' }
MFIntlComparison >> hasOtherCompactForms: aCase [
	"Whether the short forms are not the ones of the language without its script."

	| locale |
	locale := self localeOf: aCase.
	(locale id script isNotNil and: [ self isCompact: aCase ]) ifFalse: [ ^ false ].
	^ (self shortFormsOf: locale) ~= (self shortFormsOf: (data localeNamed: locale id language))
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherEra: aCase [

	<reason:
	'CLDR 48 has other eras for ethiopic-amete-alem than for ethiopic in two languages. CLDR 49 has the same, and the data are built from the ones of ethiopic'
	kinds: #( 'calendar' 'calendarRange' )>
	^ self isDate: aCase writtenWithOwn: #oldEras
]

{ #category : 'reasons' }
MFIntlComparison >> hasOtherJoin: aCase [

	<reason: 'The files of ICU for fr-ML lack its dateTimeFormats, which join a date and a time with a comma' kinds: #( 'date' )>
	^ self isDate: aCase writtenWithOwn: #parentJoins
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherMidnight: aCase [

	<reason: 'JavaScript counts from 12 to 11 when twelve hours are asked for, CLDR from 0 to 11 in Japanese' kinds: #( 'date' )>
	^ self isDate: aCase writtenWithOwn: #midnight
]

{ #category : 'explaining' }
MFIntlComparison >> hasOtherNameOrder: aCase [

	<reason: 'ICU always writes the name of a currency after the amount in Burmese' kinds: #( 'currency' )>
	^ self is: aCase writtenWith: #rootPattern
]

{ #category : 'testing' }
MFIntlComparison >> hasOtherRulesWhenCut: aCase [

	| locale cut |
	locale := self localeOf: aCase.
	^ locale at: #hasOtherRulesWhenCut ifAbsentPut: [
			  cut := MFIntlLocale of: locale habits: #( cut ).
			  #( 'plurals' 'ordinals' 'pluralRanges' ) anySatisfy: [ :each | (locale sharedAt: each) ~= (cut sharedAt: each) ] ]
]

{ #category : 'testing' }
MFIntlComparison >> hasOtherWordWhenRounded: aCase [
	"Whether a compact number has another plural category than the number before it was rounded, with the rules of CLDR or with the ones that ICU finds."

	((#( 'unit' 'currency' ) includes: (self singleKindOf: aCase)) and: [ self isCompact: aCase ]) ifFalse: [ ^ false ].
	^ #( #(  ) #( ranges cut large ) ) anySatisfy: [ :each |
		  (self wordFor: aCase habits: each) ~= (self roundedWordFor: aCase habits: each) ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasPairOfEquals: aCase [
	"`Intl.NumberFormat` writes `~1 dan` in Slovenian for a range from 1 to 1, and `Intl.PluralRules` answers `few`, the category of 1-1 days."

	<reason:
	'Two numbers with the same digits are written once, with the plural of one number. Intl.PluralRules answers the one of the pair in pluralRanges'
	kinds: #( 'cardinalRange' )>
	^ self is: aCase writtenWith: #pair
]

{ #category : 'explaining' }
MFIntlComparison >> hasPercentPattern: aCase [

	<reason: 'ICU writes the unit percent as :percent does, not with the pattern of the unit' kinds: #( 'unit' )>
	^ self is: aCase writtenWith: #percent
]

{ #category : 'explaining' }
MFIntlComparison >> hasPersianLeapYear: aCase [

	<reason:
	'ICU has a list of single years after 1501 in which the Persian calendar leaves the cycle of 33 years, and CLDR does not have it'
	kinds: #( 'calendar' 'calendarRange' )>
	^ self isDate: aCase writtenWithOwn: #leapYears
]

{ #category : 'reasons' }
MFIntlComparison >> hasPlainSpaces: aCase [

	<reason: 'V8 writes a plain space in the place of U+202F' kinds: #( 'date' )>
	^ (self plainSpacesIn: (aCase at: 'ours')) = (aCase at: 'text')
]

{ #category : 'explaining' }
MFIntlComparison >> hasPluralBeforeRounding: aCase [
	"762,194 seconds are 762K in both. ICU then takes the word for 762,194 and not the one for 762,000."

	<reason: 'ICU chooses the word after a compact number from the whole number, not from its rounded digits' kinds:
	#( 'unit' 'currency' )>
	^ self is: aCase writtenWith: #word
]

{ #category : 'explaining' }
MFIntlComparison >> hasPrefixOutsideUnit: aCase [
	"In Swahili `lita -12`, but `-lita 12-3` with the digits `arab`, whose pattern for ranges lets both numbers share the sign. In Sinhala the compact form of a million stands before the number, and changes places with the unit. In the Swahili of Kenya the word for percent does so too, and in Anii the name of a currency."

	<reason:
	'ICU writes a sign or a compact form that both numbers of a range share before the unit, and the one of a single number after it'
	kinds: #( 'unitRange' 'percentRange' 'currencyRange' )>
	^ self is: aCase writtenWith: #outside
]

{ #category : 'explaining' }
MFIntlComparison >> hasRulesOfLanguage: aCase [
	"The parent of pt-AO is pt-PT and the one of hi-Latn is en-IN."

	<reason: 'ICU searches plural rules by cutting the name, not by the parents of CLDR' kinds:
	#( 'cardinal' 'ordinal' 'unit' 'currency' 'number' 'relativeTime' )>
	^ self is: aCase writtenWith: #cut
]

{ #category : 'testing' }
MFIntlComparison >> hasSigns: aCurrency [
	"Whether the language gives the currency a pattern or a sign of its own."

	^ #( 'pattern' 'decimal' 'group' ) anySatisfy: [ :each | aCurrency includesKey: each ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasSignsOfCurrency: aCase [
	"CLDR gives the euro a pattern of its own in the English of Europe, and the lira one in Turkish."

	<reason: 'ICU keeps signs with the pattern that a currency has of its own, and writes the symbol beside the name then' kinds:
	#( 'currency' )>
	^ self is: aCase writtenWith: #signs
]

{ #category : 'explaining' }
MFIntlComparison >> hasSignsOfRegion: aCase [
	"The escudo of Cape Verde has the decimal sign $: 1$50. ICU then writes 1$50 for the euro too. In the English of Europe it takes the pattern of the euro for all others."

	<reason: 'ICU writes all currencies with the pattern and signs that the currency of the region has of its own' kinds:
	#( 'currency' )>
	^ self is: aCase writtenWith: #regionSigns
]

{ #category : 'testing' }
MFIntlComparison >> hasUnusualLatinDigits: aCase [
	"Whether the digits `latn` are asked for in a language that uses other ones by default."

	^ ((aCase at: 'options') at: 'pharo:numberingSystem' ifAbsent: [ nil ]) = 'latn' and: [
		  (((self localeOf: aCase) sectionAt: 'numbers') at: 'system') ~= 'latn' ]
]

{ #category : 'explaining' }
MFIntlComparison >> hasWeekYear: aCase [
	"In a range ICU also searches with this letter, and `intervalFormats` has no skeleton with it."

	<reason:
	'CLDR 48 has the letter Y, the year of a week, in some patterns without a week. ICU writes this year, and LDML has y for the year of the date'
	kinds: #( 'date' )>
	^ ((self ownDateHabitsOf: aCase) includes: #weekYears) and: [
		  #( #( weekYears ) #( weekYears letters ) ) anySatisfy: [ :each | self isDate: aCase writtenWith: each ] ]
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

{ #category : 'explaining' }
MFIntlComparison >> hasWordWithoutNumbers: aCase [
	"In Nepali the long form for one mile is the word alone, and CLDR gives this form to the pair of 0 and 1. In Arabic the word for two days has no place for a minus sign."

	<reason:
	'ICU writes a range, or a number with a sign, with the form of a unit that has no place for a number, so the numbers or the sign are lost. This library takes the form other then'
	kinds: #( 'unit' 'unitRange' )>
	^ self is: aCase writtenWith: #hidden
]

{ #category : 'initialization' }
MFIntlComparison >> initialize [

	super initialize.
	locales := Dictionary new.
	counts := Bag new.
	differences := OrderedCollection new.
	explained := Dictionary new.
	reasons := (Pragma allNamed: #reason:kinds: in: self class) sorted:
		           [ :each | self rankOf: each methodSelector ] ascending , #methodSelector ascending
]

{ #category : 'habits' }
MFIntlComparison >> is: aCase writtenWith: aHabit [
	"Whether `Intl` answered what I write with one habit, sign by sign."

	^ (self numberHabitsOf: aCase) anySatisfy: [ :each |
		  each = aHabit and: [ (self textFor: aCase habits: { each }) = (aCase at: 'text') ] ]
]

{ #category : 'private' }
MFIntlComparison >> isChinese: aCase [

	^ #( 'chinese' 'dangi' ) includes: (self calendarOf: aCase) name
]

{ #category : 'testing' }
MFIntlComparison >> isCompact: aCase [

	^ (self notationOf: aCase) = 'compact'
]

{ #category : 'private' }
MFIntlComparison >> isCurrencyName: aCase [

	^ ((aCase at: 'options') at: 'currencyDisplay' ifAbsent: [ nil ]) = 'name'
]

{ #category : 'testing' }
MFIntlComparison >> isDate: aCase [

	^ (aCase at: 'options') includesKey: 'skeleton'
]

{ #category : 'habits' }
MFIntlComparison >> isDate: aCase like: symbols [

	^ (self plainSpacesIn: (self textFor: aCase habits: symbols)) = (aCase at: 'text')
]

{ #category : 'habits' }
MFIntlComparison >> isDate: aCase writtenWith: symbols [
	"Whether `Intl` answered what I write with these habits, sign by sign. V8 writes plain spaces in all dates, and the common habits can be there too. The other ones count only when the text without them is another one, and when the library writes what my model writes without any habit."

	^ (self textFor: aCase habits: #(  )) = (aCase at: 'ours') and: [
			  (self commonHabitsOf: aCase) anySatisfy: [ :each |
				  (self isDate: aCase like: symbols , each) and: [ (self isDate: aCase like: each) not ] ] ]
]

{ #category : 'habits' }
MFIntlComparison >> isDate: aCase writtenWithOwn: aHabit [
	"For a habit that only one calendar or one language has."

	^ ((self ownDateHabitsOf: aCase) includes: aHabit) and: [ self isDate: aCase writtenWith: { aHabit } ]
]

{ #category : 'private' }
MFIntlComparison >> isDigit: aCharacter [
	"In any numbering system. The class Unicode of Pharo does not know the digits that Unicode added last."

	allDigits ifNil: [ allDigits := (data supplementalAt: 'digits') values flatCollect: [ :each | each asArray ] as: Set ].
	^ allDigits includes: aCharacter
]

{ #category : 'testing' }
MFIntlComparison >> isPairOfEquals: aCase [
	"Whether both numbers have the same digits."

	| texts |
	texts := (aCase at: 'value') collect: [ :each |
			         | single |
			         single := aCase copy.
			         single
				         at: 'kind' put: 'number';
				         at: 'value' put: each.
			         self textFor: single ].
	^ texts first = texts last
]

{ #category : 'testing' }
MFIntlComparison >> isRange: aCase [

	^ (aCase at: 'kind') endsWith: 'Range'
]

{ #category : 'habits' }
MFIntlComparison >> kindOfWordFor: aCase [

	^ (self isRange: aCase)
		  ifTrue: [ 'cardinalRange' ]
		  ifFalse: [ 'cardinal' ]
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

{ #category : 'habits' }
MFIntlComparison >> localeHabitsFrom: symbols of: aCase [
	"The habits for MFIntlLocale, some of them with what they need to know about the case."

	| habits currency |
	habits := OrderedCollection withAll: (symbols select: [ :each | MFIntlLocale habits includes: each ]).
	(symbols includes: #regionSigns) ifTrue: [ habits add: #regionSigns -> (self regionCurrencyOf: aCase) ].
	(symbols includes: #word) ifTrue: [ habits add: #word -> (self wordFor: aCase habits: symbols) ].
	((symbols includesAny: #( signs regionSigns )) and: [ self isCurrencyName: aCase ]) ifTrue: [
			self nameOfLocaleOf: aCase habits: habits.
			currency := ((self localeOf: aCase habits: habits) sectionAt: 'currencies') at: ((aCase at: 'options') at: 'currency').
			currency at: 'pattern' ifPresent: [ :text | habits add: #amount -> text ] ].
	^ habits
]

{ #category : 'private' }
MFIntlComparison >> localeOf: aCase [
	"A locale of my own, so that the patterns it keeps go away with it."

	^ locales at: (aCase at: 'locale') ifAbsentPut: [
			  | locale |
			  locale := data localeNamed: (aCase at: 'locale').
			  MFLocale new
				  setId: locale id record: locale record data: data;
				  yourself ]
]

{ #category : 'habits' }
MFIntlComparison >> localeOf: aCase habits: symbols [

	^ locales at: (self nameOfLocaleOf: aCase habits: symbols) ifAbsent: [ self localeOf: aCase ]
]

{ #category : 'habits' }
MFIntlComparison >> makePercent: aCase [
	"The unit percent of 5 is 0.05 for `:percent`. A unit has at most three digits after the sign when nothing else is asked for, and a percentage none."

	| options hundredth |
	hundredth := [ :each |
		             | number |
		             number := MFDecimal readFrom: each.
		             number asNumber isZero
			             ifTrue: [ each ]
			             ifFalse: [ (number * (1 / 100)) plainText ] ].
	aCase
		at: 'value' put: ((self isRange: aCase)
				 ifTrue: [ (aCase at: 'value') collect: hundredth ]
				 ifFalse: [ hundredth value: (aCase at: 'value') ]);
		at: 'kind' put: ((aCase at: 'kind') copyReplaceAll: 'unit' with: 'percent').
	options := aCase at: 'options'.
	#( 'unit' 'unitDisplay' ) do: [ :each | options removeKey: each ].
	(self isCompact: aCase) ifFalse: [ options at: 'maximumFractionDigits' put: 3 ]
]

{ #category : 'private' }
MFIntlComparison >> momentsOf: aCase [
	"The one date of the case, or the two of a range."

	| zone |
	zone := MFTimeZone named: ((aCase at: 'options') at: 'timeZone').
	^ (self valuesOf: aCase) collect: [ :each | (MFMoment readFrom: each) inZone: zone ]
]

{ #category : 'habits' }
MFIntlComparison >> nameOfLocaleOf: aCase habits: symbols [
	"The name under which I keep the locale of the case with these habits. Cases find it by this name."

	| name |
	symbols ifEmpty: [ ^ aCase at: 'locale' ].
	name := String streamContents: [ :stream |
			        stream << (aCase at: 'locale').
			        symbols do: [ :each |
					        stream
						        space;
						        print: each ] ].
	locales at: name ifAbsentPut: [ MFIntlLocale of: (self localeOf: aCase) habits: symbols ].
	^ name
]

{ #category : 'private' }
MFIntlComparison >> notationOf: aCase [

	^ (aCase at: 'options') at: 'pharo:notation' ifAbsent: [ nil ]
]

{ #category : 'habits' }
MFIntlComparison >> numberHabitsOf: aCase [
	"The habits that can change the text of the case. Each one has its place in the data of CLDR or in the options. Without it the two texts must be the same, so a difference is a fault."

	| options locale isRange kind |
	options := aCase at: 'options'.
	locale := self localeOf: aCase.
	isRange := self isRange: aCase.
	kind := self singleKindOf: aCase.
	^ Array streamContents: [ :stream |
			  isRange ifTrue: [ stream nextPut: #ranges ].
			  (self hasOtherRulesWhenCut: aCase) ifTrue: [ stream nextPut: #cut ].
			  (#( 'scientific' 'engineering' ) includes: (self notationOf: aCase)) ifTrue: [ stream nextPut: #many ].
			  ((self numbersOf: aCase) anySatisfy: [ :each | each abs > (2 raisedTo: 53) ]) ifTrue: [ stream nextPut: #large ].
			  (self hasOtherWordWhenRounded: aCase) ifTrue: [ stream nextPut: #word ].
			  kind = 'currency' ifTrue: [ self addCurrencyHabitsOf: aCase to: stream ].
			  (options at: 'unit' ifAbsent: [ nil ]) = 'percent' ifTrue: [ stream nextPut: #percent ].
			  (isRange and: [ self hasUnusualLatinDigits: aCase ]) ifTrue: [ stream nextPut: #usualDigits ].
			  locale id name = 'sr-Cyrl-ME' ifTrue: [ stream nextPut: #latinNames ].
			  (self hasLostRounding: aCase) ifTrue: [ stream nextPut: #significant ].
			  (options at: 'pharo:compactDisplay' ifAbsent: [ nil ]) = 'long' ifTrue: [ stream nextPut: #longForms ].
			  ((#( 'cardinal' 'ordinal' ) includes: kind) and: [ self hasOtherCompactForms: aCase ]) ifTrue: [ stream nextPut: #language ].
			  ((aCase at: 'kind') = 'cardinalRange' and: [ self isPairOfEquals: aCase ]) ifTrue: [ stream nextPut: #pair ].
			  (self hasNameOutsideNumbers: aCase) ifTrue: [ stream nextPut: #outside ].
			  kind = 'unit' ifTrue: [ stream nextPut: #hidden ] ]
]

{ #category : 'private' }
MFIntlComparison >> numbersOf: aCase [

	^ (self valuesOf: aCase) collect: [ :each | (MFDecimal readFrom: each) asNumber ]
]

{ #category : 'habits' }
MFIntlComparison >> ownDateHabitsOf: aCase [
	"The letter `Y` stands in patterns of six languages in CLDR 48 that `Intl` can ask for."

	| names |
	names := {
		         (self calendarOf: aCase) name.
		         (self localeOf: aCase) id language.
		         (self localeOf: aCase) id name }.
	^ #( #( #( 'dangi' ) shortMonths ) #( #( 'persian' ) leapYears ) #( #( 'ethioaa' ) oldEras ) #( #( 'my' 'te' 'gd' 'ksh' 'sc' 'de-CH' )
	        weekYears ) #( #( 'ja' ) midnight ) #( #( 'fr-ML' ) parentJoins ) #( #( 'sr-Cyrl-ME' ) latinNames ) )
		  select: [ :each | each first includesAny: names ]
		  thenCollect: [ :each | each last ]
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
MFIntlComparison >> rankOf: aSelector [
	"The plain space comes first: it is the most frequent reason, and no text is written again for it. A method that tries several habits together comes after all others."

	aSelector = #hasPlainSpaces: ifTrue: [ ^ 0 ].
	^ (aSelector endsWith: 'Together:')
		  ifTrue: [ 2 ]
		  ifFalse: [ 1 ]
]

{ #category : 'habits' }
MFIntlComparison >> regionCurrencyOf: aCase [
	"The currency of the region that has a pattern or signs of its own there."

	^ (self localeOf: aCase) id language = 'en'
		  ifTrue: [ 'EUR' ]
		  ifFalse: [ 'CVE' ]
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

{ #category : 'habits' }
MFIntlComparison >> roundedWordFor: aCase habits: symbols [
	"The plural category of the number with the digits of its compact form."

	| rounded options |
	rounded := aCase copy.
	options := (aCase at: 'options') copy.
	#( 'unit' 'unitDisplay' 'currency' 'currencyDisplay' ) do: [ :each | options removeKey: each ifAbsent: [ ] ].
	rounded
		at: 'kind' put: (self kindOfWordFor: aCase);
		at: 'options' put: options.
	^ self textFor: rounded habits: symbols
]

{ #category : 'private' }
MFIntlComparison >> shortFormsOf: aLocale [

	^ ((aLocale sectionAt: 'numbers') at: 'latn') at: 'short'
]

{ #category : 'private' }
MFIntlComparison >> singleKindOf: aCase [
	"The kind of a single number for a range: `unit` for `unitRange`."

	^ (aCase at: 'kind') withoutSuffix: 'Range'
]

{ #category : 'habits' }
MFIntlComparison >> text: aString of: aCase with: symbols [
	"The habits that move something in the text."

	(symbols includes: #pair) ifTrue: [ ^ (self localeOf: aCase) rangeCategoryFrom: aString to: aString ].
	(symbols includes: #outside) ifTrue: [ ^ self withOuterPrefix: aString of: aCase ].
	(symbols includes: #hidden) ifTrue: [ ^ self withoutNumbers: aString of: aCase ].
	^ ((self isRange: aCase) not and: [ (symbols includesAny: #( signs regionSigns )) and: [ self isCurrencyName: aCase ] ])
		  ifTrue: [ self withEarlyName: aString of: aCase ]
		  ifFalse: [ aString ]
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

{ #category : 'habits' }
MFIntlComparison >> textFor: aCase habits: symbols [
	"What the case would be with some habits of ICU and V8."

	| other |
	(self isDate: aCase) ifTrue: [ ^ self dateTextFor: aCase habits: symbols ].
	other := self changed: aCase with: symbols.
	other at: 'locale' put: (self nameOfLocaleOf: other habits: (self localeHabitsFrom: symbols of: other)).
	^ self text: (self textFor: other) of: other with: symbols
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

{ #category : 'habits' }
MFIntlComparison >> withEarlyName: aString of: aCase [
	"ICU counts the characters of the amount before it adds the space between a code and a digit, and so writes the name before the last digit: `KWD 230.00 Kuwaiti dinars0`. In a range it does not."

	| pattern index |
	pattern := (self localeOf: aCase) habitAt: #amount.
	((aString includes: Character nbsp) and: [ (pattern includes: Character nbsp) not ]) ifFalse: [ ^ aString ].
	index := aString findLast: [ :each | self isDigit: each ].
	^ (aString copyReplaceFrom: index to: index with: '') , (aString at: index) asString
]

{ #category : 'habits' }
MFIntlComparison >> withOuterPrefix: aString of: aCase [
	"What stands before the first digit in the range without its unit comes before the unit."

	| plain options range start prefix |
	plain := aCase copy.
	options := (aCase at: 'options') copy.
	#( 'unit' 'unitDisplay' 'currency' 'currencyDisplay' ) do: [ :each | options removeKey: each ifAbsent: [ ] ].
	(self singleKindOf: aCase) = 'percent' ifTrue: [
		plain at: 'value' put: ((aCase at: 'value') collect: [ :each | ((MFDecimal readFrom: each) * 100) plainText ]) ].
	plain
		at: 'kind' put: 'numberRange';
		at: 'options' put: options.
	range := self textFor: plain.
	start := aString indexOfSubCollection: range.
	prefix := range first: (range findFirst: [ :each | self isDigit: each ]) - 1.
	start = 0 ifTrue: [ ^ aString ].
	^ prefix , (aString first: start - 1) , (aString allButFirst: start - 1 + prefix size)
]

{ #category : 'habits' }
MFIntlComparison >> withoutNumbers: aString of: aCase [
	"The text of the number without its sign, or of the second one of a range, when it is a word without a digit."

	| single text |
	single := aCase copy.
	single
		at: 'kind' put: (self singleKindOf: aCase);
		at: 'value' put: ((self valuesOf: aCase) last withoutPrefix: '-');
		at: 'options' put: ((aCase at: 'options') copy
				 at: 'signDisplay' put: 'never';
				 yourself).
	text := self textFor: single.
	^ (text anySatisfy: [ :each | self isDigit: each ])
		  ifTrue: [ aString ]
		  ifFalse: [ text ]
]

{ #category : 'habits' }
MFIntlComparison >> wordFor: aCase habits: symbols [
	"The plural category of the number before it got its compact form. ICU rounds it to an integer for that, or to the digits that were asked for in a currency."

	| whole digits |
	whole := aCase copy.
	digits := (aCase at: 'options') at: 'fractionDigits' ifAbsent: [ 0 ].
	whole
		at: 'kind' put: (self kindOfWordFor: aCase);
		at: 'options' put: {
				('minimumFractionDigits' -> digits).
				('maximumFractionDigits' -> digits) } asDictionary.
	^ self textFor: whole habits: (symbols select: [ :each | #( ranges cut many large ) includes: each ])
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
