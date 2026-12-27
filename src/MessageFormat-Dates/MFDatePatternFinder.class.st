"
I find the pattern of a language for the fields that a date must show. CLDR does not list all combinations. So I take the nearest one, change the length of its fields, and join two patterns when none has all fields. The steps are the ones of ICU (DateTimePatternGenerator), so that the results are the same.

```
((MFDatePatternFinder for: (MFLocale named: 'en')) patternFor: 'yMMMd') text
"">>> 'MMM d, y'""
```
"
Class {
	#name : 'MFDatePatternFinder',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'entries',
		'appendPatterns',
		'joinPatterns',
		'preferredHour',
		'allowedHour',
		'appendNames',
		'calendar'
	],
	#category : 'MessageFormat-Dates-Patterns',
	#package : 'MessageFormat-Dates',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFDatePatternFinder class >> for: aLocale [
	"The one of the locale and the calendar in its name."

	^ self for: aLocale calendar: (MFCalendar for: aLocale)
]

{ #category : 'instance creation' }
MFDatePatternFinder class >> for: aLocale calendar: aCalendar [
	"It is slow to make, so the locale keeps it."

	^ aLocale
		  at: {
				  #datePatternFinder.
				  aCalendar name }
		  ifAbsentPut: [
				  self new
					  setLocale: aLocale calendar: aCalendar;
					  yourself ]
]

{ #category : 'private' }
MFDatePatternFinder >> add: aPattern for: ranks to: anotherPattern [

	| field name |
	field := MFDateField subclasses detect: [ :each | each rank = ranks max ].
	name := appendNames at: field appendName ifAbsent: [ '' ].
	^ (MFDatePattern from: (appendPatterns at: field appendName ifAbsent: [ '{0} {1}' ])) with: {
			  anotherPattern.
			  aPattern.
			  (MFDatePattern items: { (MFDateLiteral text: name) }) }
]

{ #category : 'initialization' }
MFDatePatternFinder >> addAvailablePatterns: aDictionary [
	"The patterns that CLDR lists under a skeleton. They take the place of the ones that I have."

	(self nearestFirst: aDictionary keys) do: [ :key |
			| pattern |
			pattern := aDictionary at: key.
			((MFDatePattern canRead: key) and: [ MFDatePattern canRead: pattern ]) ifTrue: [
				self addPattern: pattern skeleton: (MFDateSkeleton from: key) ] ]
]

{ #category : 'initialization' }
MFDatePatternFinder >> addPattern: aString [
	"A pattern without a skeleton of its own. It counts only when no other has the same fields."

	| pattern skeleton |
	pattern := MFDatePattern from: aString.
	skeleton := pattern skeleton.
	(entries anySatisfy: [ :each | each skeleton baseText = skeleton baseText ]) ifFalse: [
		entries add: (MFDatePatternEntry skeleton: skeleton pattern: pattern isSpecified: false) ]
]

{ #category : 'initialization' }
MFDatePatternFinder >> addPattern: aString skeleton: aSkeleton [

	| entry |
	(entries anySatisfy: [ :each | each isSpecified and: [ each skeleton text = aSkeleton text ] ]) ifTrue: [ ^ self ].
	entry := MFDatePatternEntry skeleton: aSkeleton pattern: (MFDatePattern from: aString) isSpecified: true.
	entries
		detect: [ :each | each skeleton isSameAs: aSkeleton ]
		ifFound: [ :same | entries replaceAll: same with: entry ]
		ifNone: [ entries add: entry ]
]

{ #category : 'initialization' }
MFDatePatternFinder >> addSimplePatterns [
	"A field alone is its own pattern, when the language has no better one."

	#( 'G' 'y' 'M' 'E' 'd' 'H' 'm' 's' 'v' ) do: [ :each | self addPattern: each ]
]

{ #category : 'initialization' }
MFDatePatternFinder >> addStylesOf: dates [

	#( 'date' 'time' ) do: [ :part |
		#( 'full' 'long' 'medium' 'short' ) do: [ :style | self addPattern: ((dates at: part) at: style) ] ]
]

{ #category : 'initialization' }
MFDatePatternFinder >> hourSymbolFor: aNameOrNil [

	^ {
		  ('h11' -> $K).
		  ('h12' -> $h).
		  ('h23' -> $H).
		  ('h24' -> $k) } asDictionary at: aNameOrNil ifAbsent: [ nil ]
]

{ #category : 'private' }
MFDatePatternFinder >> joinStyleFor: aSkeleton [
	"A date with the full name of the month is a long one."

	| length |
	length := aSkeleton fieldAt: MFMonthField rank ifPresent: [ :month | month length ] ifAbsent: [ 0 ].
	length = 4 ifTrue: [ ^ aSkeleton fieldAt: MFWeekdayField rank ifPresent: [ 'full' ] ifAbsent: [ 'long' ] ].
	^ length = 3
		  ifTrue: [ 'medium' ]
		  ifFalse: [ 'short' ]
]

{ #category : 'initialization' }
MFDatePatternFinder >> levelOf: aKey in: available [
	"How many parents away the pattern is written."

	2 to: available size do: [ :index |
			(available at: index)
				at: aKey
				ifPresent: [ :pattern | pattern = (available first at: aKey) ifFalse: [ ^ index - 1 ] ]
				ifAbsent: [ ^ index - 1 ] ].
	^ available size
]

{ #category : 'initialization' }
MFDatePatternFinder >> nearestFirst: skeletons [
	"First the patterns of the calendar itself, then the ones that it shares. Among each of them, first the patterns of the locale itself, then the ones that come from its parent, and so on, as ICU reads them."

	| own levels available |
	own := calendar ownSkeletonsIn: locale.
	available := locale parentNames collect: [ :each |
		             (calendar sectionAt: 'dates' in: (locale data localeNamed: each)) at: 'available' ].
	levels := Dictionary new.
	skeletons do: [ :key |
			levels at: key put: (self levelOf: key in: available) + ((own includes: key)
					 ifTrue: [ 0 ]
					 ifFalse: [ available size ]) ].
	^ skeletons sorted: [ :a :b |
			  | first second |
			  first := levels at: a.
			  second := levels at: b.
			  first = second
				  ifTrue: [ a <= b ]
				  ifFalse: [ first < second ] ]
]

{ #category : 'private' }
MFDatePatternFinder >> nearestTo: aSkeleton among: ranks [

	| best |
	entries do: [ :each |
			| distance |
			distance := aSkeleton distanceTo: each skeleton among: ranks.
			(best isNil or: [ distance isBetterThan: best ]) ifTrue: [ best := distance entry: each ].
			best isExact ifTrue: [ ^ best ] ].
	^ best
]

{ #category : 'searching' }
MFDatePatternFinder >> patternFor: aString [
	"The pattern for a skeleton such as `yMMMdjm`."

	| skeleton best date time |
	skeleton := self skeletonFrom: aString.
	best := self nearestTo: skeleton among: skeleton ranks.
	best hasAllFields ifTrue: [ ^ self patternOf: best for: skeleton ].
	date := self patternFor: skeleton among: (skeleton ranks select: [ :rank | rank <= MFDayField rank ]).
	time := self patternFor: skeleton among: (skeleton ranks select: [ :rank | rank > MFDayField rank ]).
	date ifNil: [ ^ time ].
	time ifNil: [ ^ date ].
	^ (MFDatePattern from: (joinPatterns at: (self joinStyleFor: skeleton))) with: {
			  time.
			  date }
]

{ #category : 'private' }
MFDatePatternFinder >> patternFor: aSkeleton among: ranks [
	"The nearest pattern, and then the ones for the fields that it lacks. Answer nil when nothing is asked for."

	| best result missing |
	ranks ifEmpty: [ ^ nil ].
	best := self nearestTo: aSkeleton among: ranks.
	result := self patternOf: best for: aSkeleton.
	[
		missing := best missing.
		missing isEmpty ] whileFalse: [
			best := self nearestTo: aSkeleton among: missing.
			best missing = missing ifTrue: [ ^ result ].
			result := self add: (self patternOf: best for: aSkeleton) for: (missing copyWithoutAll: best missing) to: result ].
	^ result
]

{ #category : 'private' }
MFDatePatternFinder >> patternOf: aDistance for: aSkeleton [

	^ aDistance entry patternFor: aSkeleton hourSymbol: preferredHour
]

{ #category : 'initialization' }
MFDatePatternFinder >> readHours [
	"CLDR lists for each region the way to count hours that people prefer, and then the ones that are allowed, the best first. The extension `u-hc` of the language is stronger."

	| hours id region choices |
	(self hourSymbolFor: (locale id keywordAt: 'hc')) ifNotNil: [ :symbol |
			preferredHour := symbol.
			^ allowedHour := symbol asString ].
	hours := locale data supplementalAt: 'hours'.
	id := locale fullId.
	region := id region ifNil: [ '001' ].
	choices := hours at: id language , '-' , region ifAbsent: [ hours at: region ifAbsent: [ hours at: '001' ] ].
	preferredHour := choices first first.
	allowedHour := choices second
]

{ #category : 'initialization' }
MFDatePatternFinder >> setLocale: aLocale calendar: aCalendar [

	| dates |
	locale := aLocale.
	calendar := aCalendar.
	dates := calendar sectionAt: 'dates' in: locale.
	appendPatterns := dates at: 'append'.
	appendNames := dates at: 'appendNames'.
	joinPatterns := dates at: 'atTime' ifAbsent: [ dates at: 'both' ].
	self readHours.
	entries := OrderedCollection new.
	self addSimplePatterns.
	self addStylesOf: dates.
	self addAvailablePatterns: (dates at: 'available').
	self sortEntries
]

{ #category : 'searching' }
MFDatePatternFinder >> skeletonFrom: aString [
	"In a skeleton `j` stands for the hour that people of the region prefer, and `C` for the first one that is allowed. CLDR lists its patterns under `h` and `H`, so `K` and `k` search with these. The pattern that is found gets the letter that people prefer."

	| text |
	text := (aString copyReplaceAll: 'j' with: preferredHour asString) copyReplaceAll: 'C' with: allowedHour.
	^ MFDateSkeleton from: ((text copyReplaceAll: 'K' with: 'h') copyReplaceAll: 'k' with: 'H')
]

{ #category : 'initialization' }
MFDatePatternFinder >> sortEntries [
	"ICU looks at the entries in the order of their first letter. The order counts when two are equally near."

	entries := (entries groupedBy: [ :each | each skeleton baseText first ]) associations sorted: [ :a :b | a key < b key ].
	entries := entries flatCollect: [ :each | each value ]
]
