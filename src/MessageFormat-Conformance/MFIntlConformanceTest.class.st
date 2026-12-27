"
I compare random cases with the answers of `Intl` in Node, and the reading of random texts with the one of ICU4J. I fail when a difference has no reason.

Two things can make a difference. ICU can do something else with the same data: MFIntlComparison knows these reasons, and gets the data of the release that Node has. And the library ships a newer release: MFReleaseComparison finds the entries of CLDR behind each text that changed.

The cases are made by `checks/intl.sh`, see MFIntlFiles and `docs/conformance.md`. Without them my tests are skipped. Each of them writes two tables in the directory `reports`, beside the cases: `lists.md` has the reasons, and `lists-releases.md` the entries. The texts to read have only the first table, `reading.md`.
"
Class {
	#name : 'MFIntlConformanceTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIntlConformanceTest class >> resources [
	"MFAllLanguages has the release of CLDR that the library ships, and MFIntlFiles the one that Node has."

	^ {
		  MFAllLanguages.
		  MFIntlFiles }
]

{ #category : 'private' }
MFIntlConformanceTest >> assertNoDifferences: aCollection [
	"The first ones are enough to find what is wrong."

	self assert: aCollection isEmpty description: [
			String streamContents: [ :stream |
					stream
						print: aCollection size;
						nextPutAll: ' differences have no reason:'.
					(aCollection first: (20 min: aCollection size)) do: [ :each |
							stream
								lf;
								print: each ] ] ]
]

{ #category : 'private' }
MFIntlConformanceTest >> cases: aName [

	^ MFIntlFiles current directory / 'cases' / (aName , '.jsonl')
]

{ #category : 'private' }
MFIntlConformanceTest >> compare: aName [

	| comparison intl |
	comparison := MFReleaseComparison older: self data newer: MFAllLanguages current data.
	comparison compareFile: (self cases: aName).
	intl := comparison intl.
	self denyEmpty: intl counts.
	self report: intl to: aName.
	self reportReleases: comparison to: aName.
	self assertNoDifferences: intl differences.
	self assertNoDifferences: comparison differences
]

{ #category : 'private' }
MFIntlConformanceTest >> compareSome: aName with: aComparison [
	"One case of eleven, with the data that Node has, until there are enough differences. The kinds of the cases come in turn, five or twelve of them, and with one case of ten a kind could be missing."

	(self cases: aName) readStreamDo: [ :stream |
			[ stream atEnd or: [ aComparison differences size >= 3 ] ] whileFalse: [
					aComparison compare: (STONJSON fromString: stream nextLine).
					10 timesRepeat: [ stream atEnd ifFalse: [ stream nextLine ] ] ] ].
	^ aComparison
]

{ #category : 'private' }
MFIntlConformanceTest >> comparisonOfSome: aName [

	^ self compareSome: aName with: (MFIntlComparison new
			   data: self data;
			   yourself)
]

{ #category : 'accessing' }
MFIntlConformanceTest >> data [

	^ MFIntlFiles current data
]

{ #category : 'accessing' }
MFIntlConformanceTest >> defaultTimeLimit [

	^ 1 hour
]

{ #category : 'private' }
MFIntlConformanceTest >> nameOfEntry: aPath [

	^ String streamContents: [ :stream |
			  stream nextPut: $`.
			  aPath do: [ :key | stream << key asString ] separatedBy: [ stream nextPut: $. ].
			  stream nextPut: $` ]
]

{ #category : 'private' }
MFIntlConformanceTest >> report: aComparison to: aName [
	"The kinds of the cases, and how many differences each reason has."

	self writeReport: aName do: [ :stream |
			self
				writeRow: {
						aName.
						'Cases' }
				on: stream.
			self writeRow: #( '---' '---' ) on: stream.
			aComparison counts sortedCounts
			, ((aComparison explained associations collect: [ :each | each value size -> each key ]) sorted: [ :a :b | a key >= b key ])
				do: [ :each |
						self
							writeRow: {
									each value.
									each key }
							on: stream ].
			self
				writeRow: {
						'No reason'.
						aComparison differences size }
				on: stream ]
]

{ #category : 'private' }
MFIntlConformanceTest >> reportReleases: aComparison to: aName [
	"The entries that differ between the two releases and change the text of a case, with the locales of these cases and the texts of the first one. A case whose text needs several entries counts for each."

	self writeReport: aName , '-releases' do: [ :stream |
			self
				writeRow: {
						(aName , ': entry').
						'Cases'.
						'Locales'.
						'First case'.
						'Older text'.
						'Newer text' }
				on: stream.
			self writeRow: #( '---' '---' '---' '---' '---' '---' ) on: stream.
			(aComparison explained associations sorted: [ :each | each value size ] descending) do: [ :each |
					| first |
					first := each value first.
					self
						writeRow: {
								(self nameOfEntry: each key).
								each value size.
								(', ' join: (each value collect: [ :case | case at: 'locale' ] as: Set) sorted).
								(first at: 'locale').
								(first at: 'ours' ifAbsent: [ first at: 'text' ]).
								(first at: 'newer') }
						on: stream ].
			self
				writeRow: {
						'All entries together'.
						(aComparison explained values flatCollect: [ :cases | cases ] as: IdentitySet) size.
						''.
						''.
						''.
						'' }
				on: stream.
			self
				writeRow: {
						'No entry'.
						aComparison differences size.
						''.
						''.
						''.
						'' }
				on: stream ]
]

{ #category : 'running' }
MFIntlConformanceTest >> setUp [

	super setUp.
	MFIntlFiles current directory ifNil: [ self skip: 'checks/intl.sh makes the cases, and MESSAGEFORMAT_INTL names their directory' ]
]

{ #category : 'tests' }
MFIntlConformanceTest >> testCalendarDays [
	"Each day from 1900 to 2100 in each calendar, and back."

	| comparison |
	comparison := MFCalendarComparison new
		              data: self data;
		              yourself.
	comparison compareFile: (self cases: 'days').
	self denyEmpty: comparison counts.
	self assertNoDifferences: comparison differences
]

{ #category : 'tests' }
MFIntlConformanceTest >> testCalendarRanges [

	self compare: 'calendar-ranges'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testCalendars [

	self compare: 'calendars'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testDateRanges [

	self compare: 'date-ranges'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testDigits [

	self compare: 'digits'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testLists [

	self compare: 'lists'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testMessages [

	self compare: 'messages'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testMissingYears [
	"English of India has `MMMEEEEd` in the generic calendar of CLDR 48 without `yMMMEEEEd`. For `MMMMEEEEd` ICU then writes two dates of different years without a year. With `MMM` it finds the pattern of `MMMEEEEd` itself, and a text without a year has no reason."

	#( #( 'MMMMEEEEd' 0 ) #( 'MMMEEEEd' 1 ) ) do: [ :each |
			| comparison case |
			case := STONJSON fromString:
				        '{"kind":"calendarRange","locale":"en-IN","value":["1949-05-22T07:21:07Z","1951-03-22T13:05:36Z"],"options":{"timeZone":"UTC","calendar":"coptic"},"text":"Sunday, 14 Bashans\u2009\u2013\u2009Thursday, 13 Baramhat"}'.
			(case at: 'options') at: 'skeleton' put: each first.
			comparison := MFIntlComparison new
				              data: self data;
				              yourself.
			comparison compare: case.
			self assert: comparison differences size equals: each second ]
]

{ #category : 'tests' }
MFIntlConformanceTest >> testNumberRanges [

	self compare: 'number-ranges'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testPlantedFaults [
	"A fault in the library itself must leave differences without a reason among the random cases, here in one case of eleven."

	| root |
	root := (self data supplementalAt: 'plurals') at: 'root'.
	{
		{
			'number-ranges'.
			MFLocale.
			#rangeCategoryFrom:to:.
			[ :right | 'one' ] }.
		{
			'number-ranges'.
			MFLocale.
			#rangeCategoryFrom:to:.
			[ :right | 'other' ] }.
		{
			'number-ranges'.
			MFLocale.
			#pluralRanges.
			[ :right | Dictionary new ] }.
		{
			'number-ranges'.
			MFNumberRangeFormat.
			#writtenCategoryFor:to:.
			[ :right | 'one' ] }.
		{
			'relative-times'.
			MFLocale.
			#sharedAt:.
			[ :right | root ] }.
		{
			'messages'.
			MFLocale.
			#sharedAt:.
			[ :right | root ] }.
		{
			'messages'.
			MFPluralRules.
			#categoryOf:.
			[ :right | 'other' ] }.
		{
			'lists'.
			MFSpanishListJoiner.
			#startsWithSoundOfI:.
			[ :right | false ] }.
		{
			'date-ranges'.
			MFDateRangeFormat.
			#greatestDifferenceBetween:and:.
			[ :right | $y ] } } do: [ :row |
			| comparison |
			comparison := MFPlantedFault
				              in: row second
				              at: row third
				              answering: row fourth
				              during: [ self comparisonOfSome: row first ].
			self deny: comparison differences isEmpty description: [ 'Not found in {1}: {2}' format: (row first: 3) allButFirst ] ]
]

{ #category : 'tests' }
MFIntlConformanceTest >> testPlantedFaultsInReading [

	{
		{
			MFNumberScanner.
			#wrongGroupIn:.
			[ :right | 0 ] }.
		{
			MFNumberShape.
			#decimalFor:.
			[ :right | right * 2 ] }.
		{
			MFNumberFormat.
			#decimalSign.
			[ :right | '.' ] }.
		{
			MFNumberFormat.
			#groupSign.
			[ :right | '.' ] }.
		{
			MFNumberReader.
			#nearestOf:.
			[ :right |
				right collect: [ :each |
						MFNumberMeaning
							decimal: each decimal
							name: 'EUR'
							rank: 1
							place: 1 ] ] } } do: [ :row |
			| comparison |
			comparison := MFReadingComparison new
				              data: self data;
				              yourself.
			MFPlantedFault
				in: row first
				at: row second
				answering: row third
				during: [ self compareSome: 'reading' with: comparison ].
			self deny: comparison differences isEmpty description: [ 'Not found in {1}: {2}' format: (row first: 2) ] ]
]

{ #category : 'tests' }
MFIntlConformanceTest >> testReading [
	"With the texts and the answers of ICU4J."

	| comparison |
	comparison := MFReadingComparison new
		              data: self data;
		              yourself.
	comparison compareFile: (self cases: 'reading').
	self denyEmpty: comparison counts.
	self report: comparison to: 'reading'.
	self assertNoDifferences: comparison differences
]

{ #category : 'tests' }
MFIntlConformanceTest >> testRelativeTimes [

	self compare: 'relative-times'
]

{ #category : 'private' }
MFIntlConformanceTest >> writeReport: aName do: aBlock [

	| file |
	file := MFIntlFiles current directory / 'reports' / (aName , '.md').
	file parent ensureCreateDirectory.
	file ensureDelete.
	file writeStreamDo: aBlock
]

{ #category : 'private' }
MFIntlConformanceTest >> writeRow: anArray on: aStream [

	aStream << '| '.
	anArray do: [ :each | aStream << each asString ] separatedBy: [ aStream << ' | ' ].
	aStream
		<< ' |';
		lf
]
