"
I check the two classes that compare random cases with other programs, MFIntlComparison and MFTreeComparison. They need files that Node writes, so I give them a few cases of my own. A comparison that finds nothing is worth something only when it can find a difference.
"
Class {
	#name : 'MFRandomComparisonTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFRandomComparisonTest >> calendarComparison [

	^ MFCalendarComparison new
		  data: MFAllLanguages current data;
		  yourself
]

{ #category : 'private' }
MFRandomComparisonTest >> comparisonOf: cases [
	"Each case has a kind, a language, a value, options and the text that Node is said to write."

	| comparison |
	comparison := MFIntlComparison new
		              data: MFAllLanguages current data;
		              yourself.
	cases do: [ :each |
			comparison compare: (Dictionary newFromPairs: {
						 'kind'.
						 each first.
						 'locale'.
						 each second.
						 'value'.
						 each third.
						 'options'.
						 (Dictionary newFromPairs: each fourth).
						 'text'.
						 each fifth }) ].
	^ comparison
]

{ #category : 'private' }
MFRandomComparisonTest >> olderEstonianData [
	"A release of CLDR with Estonian alone, in which a list of `and` has a comma before its last word, `a, b, ja c`, and a pattern for five elements."

	| directory |
	directory := FileSystem memory root.
	#( 'supplemental' 'root' 'et' ) do: [ :each |
			| name |
			name := each , '.jsonl'.
			directory / name writeStreamDo: [ :stream |
					(MFLocaleData defaultDirectory / name) contents linesDo: [ :line |
							stream
								nextPutAll: (line copyReplaceAll: '"end":"{0} ja {1}"' with: '"5":"{0}","end":"{0}, ja {1}"');
								lf ] ] ].
	^ (MFLocaleData on: directory)
		  load: 'et';
		  yourself
]

{ #category : 'tests' }
MFRandomComparisonTest >> testCalendarDays [
	"The same month three times: as Node gives it, in the wrong month, and with a day that is not there. In 5784 there are two months of Adar, and the leap one has the number 6."

	| comparison |
	comparison := self calendarComparison.
	comparison compareLine: '{"calendar":"hebrew","start":"2024-02-10","era":"AM","year":"5784","number":"6","day":1,"days":30}'.
	self assertEmpty: comparison differences.
	self assert: comparison counts size equals: 30.
	comparison compareLine: '{"calendar":"hebrew","start":"2024-02-10","era":"AM","year":"5784","number":"7","day":1,"days":30}'.
	self assert: comparison differences size equals: 30.
	comparison compareLine: '{"calendar":"hebrew","start":"2024-02-10","era":"AM","year":"5784","number":"6","day":1,"days":31}'.
	self assert: comparison differences size equals: 31
]

{ #category : 'tests' }
MFRandomComparisonTest >> testCalendarDaysWithEra [
	"May 2019 is the first month of Reiwa. The second line has the era before it, the third one none, and the fourth is a month of a calendar without eras."

	| comparison |
	comparison := self calendarComparison.
	comparison compareLine: '{"calendar":"japanese","start":"2019-05-01","era":"Reiwa","year":"1","number":"5","day":1,"days":31}'.
	self assertEmpty: comparison differences.
	comparison compareLine: '{"calendar":"japanese","start":"2019-05-01","era":"Heisei","year":"1","number":"5","day":1,"days":31}'.
	self assert: comparison differences size equals: 31.
	comparison compareLine: '{"calendar":"japanese","start":"2019-05-01","year":"1","number":"5","day":1,"days":31}'.
	self assert: comparison differences size equals: 62.
	comparison compareLine:
		'{"calendar":"chinese","start":"2024-02-10","year":"2024","yearName":"jia-chen","number":"1","day":1,"days":29}'.
	self assert: comparison differences size equals: 62
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlCalendars [
	"The second text has the wrong month of Adar, and the fourth the wrong era."

	| comparison texts |
	texts := { '14 Adar I 5784'. '14 Adar 5784'. '4/30/31 H'. '4/30/31 R' }.
	comparison := self comparisonOf: ({
			               {
				               '2024-02-23T10:00:00Z'.
				               'yMMMMd'.
				               'hebrew'.
				               texts first }.
			               {
				               '2024-02-23T10:00:00Z'.
				               'yMMMMd'.
				               'hebrew'.
				               texts second }.
			               {
				               '2019-04-30T10:00:00Z'.
				               'GGGGGyMd'.
				               'japanese'.
				               texts third }.
			               {
				               '2019-04-30T10:00:00Z'.
				               'GGGGGyMd'.
				               'japanese'.
				               texts fourth } } collect: [ :each |
				               {
					               'calendar'.
					               'en'.
					               each first.
					               {
						               'skeleton'.
						               each second.
						               'timeZone'.
						               'UTC'.
						               'calendar'.
						               each third }.
					               each fourth } ]).
	self assert: (comparison differences collect: [ :each | each at: 'text' ] as: Array) equals: {
			texts second.
			texts fourth }.
	self assertEmpty: comparison explained
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlDifferences [
	"The second case has a wrong text, and the third one the plain space that Node writes."

	| comparison directory |
	directory := FileSystem memory root / 'cases.jsonl'.
	directory writeStreamDo: [ :stream |
			stream << '{"kind":"cardinal","locale":"en","value":"1","options":{},"text":"one"}
{"kind":"number","locale":"fr","value":"1.5","options":{},"text":"1.5"}
{"kind":"date","locale":"en","value":"2026-01-02T15:04:05Z","options":{"skeleton":"hmma","timeZone":"UTC"},"text":"3:04 PM"}
' withInternalLineEndings ].
	comparison := MFIntlComparison new
		              data: MFAllLanguages current data;
		              yourself.
	comparison compareFile: directory.
	self assert: comparison counts size equals: 3.
	self assert: (comparison differences collect: [ :each | each at: 'ours' ] as: Array) equals: #( '1,5' ).
	self assert: comparison explained size equals: 1
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlElevenThousand [
	"The library writes `u` before 11 thousand, as LDML does. Before 112 it would be a fault."

	| casesWith |
	casesWith := [ :last |
		             { {
			             'list'.
			             'es'.
			             {
				             '10'.
				             last }.
			             #( 'type' 'or' 'style' 'long' ).
			             ('10 o {1}' format: { last }) } } ].
	self assert: (self comparisonOf: (casesWith value: '11.000')) explained size equals: 1.
	MFPlantedFault
		in: MFSpanishListJoiner
		at: #startsWithSoundOfO:
		answering: [ :right | true ]
		during: [ self assert: (self comparisonOf: (casesWith value: '112')) differences size equals: 1 ]
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlFaultsOfLibrary [
	"The library is wrong here, and the texts of Node are right. A habit of ICU must not hide it: each case is without a difference, and has one as soon as the fault is planted."

	| root |
	root := (MFAllLanguages current data supplementalAt: 'plurals') at: 'root'.
	{
		{
			#rangeCategoryFrom:to:.
			[ :right | 'one' ].
			{
				'unitRange'.
				'en'.
				#( '2' '5' ).
				#( 'unit' 'day' 'unitDisplay' 'long' ).
				(self unescaped: '2\u20135 days') } }.
		{
			#rangeCategoryFrom:to:.
			[ :right | 'one' ].
			#( 'cardinalRange' 'pt-PT' #( '1' '3' ) #(  ) 'other' ) }.
		{
			#sharedAt:.
			[ :right | root ].
			#( 'relativeTime' 'en' '1' #( 'unit' 'day' 'style' 'long' 'numeric' 'always' )
			   'in 1 day' ) }.
		{
			#sharedAt:.
			[ :right | root ].
			#( 'cardinal' 'pt-AO' '1' #(  ) 'one' ) } } do: [ :row |
			self assertEmpty: (self comparisonOf: { row last }) differences.
			MFPlantedFault
				in: MFLocale
				at: row first
				answering: row second
				during: [ self assert: (self comparisonOf: { row last }) differences size equals: 1 ] ]
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlHabits [
	"Two ranges as Node writes them, each with a habit of ICU, and the same ones with a fault in the last number."

	| texts comparison casesWith |
	texts := {
		         (self unescaped: '21/1/2092 \u4E0A\u53489:47\u81F3\u4E2D\u534812:49').
		         (self unescaped: '\u0DB8\u0DD2\u0DB8\u0DD3 1.5\u20132.5') }.
	casesWith := [ :someTexts |
		             {
			             {
				             'dateRange'.
				             'zh-Hant-HK'.
				             #( '2092-01-21T09:47:51Z' '2092-01-21T12:49:35Z' ).
				             #( 'skeleton' 'yMddjm' 'timeZone' 'UTC' ).
				             someTexts first }.
			             {
				             'unitRange'.
				             'si'.
				             #( '1458827' '2474715' ).
				             #( 'unit' 'meter' 'unitDisplay' 'narrow' 'pharo:notation' 'compact' ).
				             someTexts second } } ].
	comparison := self comparisonOf: (casesWith value: texts).
	self assertEmpty: comparison differences.
	self assert: comparison explained size equals: 2.
	comparison := self comparisonOf: (casesWith value: (texts collect: [ :each | each , '1' ])).
	self assert: comparison differences size equals: 2
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlLists [
	"The third text is wrong in Spanish, and the fourth is the one that ICU writes."

	| comparison |
	comparison := self comparisonOf: {
			              {
				              'list'.
				              'en'.
				              #( 'a' 'b' ).
				              #( 'type' 'or' 'style' 'long' ).
				              'a or b' }.
			              {
				              'list'.
				              'es'.
				              #( 'a' 'hijo' ).
				              #( 'type' 'and' 'style' 'long' ).
				              'a e hijo' }.
			              {
				              'list'.
				              'es'.
				              #( 'a' 'hijo' ).
				              #( 'type' 'and' 'style' 'long' ).
				              'a y hijo' }.
			              {
				              'list'.
				              'es'.
				              #( 'a' '11.000' ).
				              #( 'type' 'or' 'style' 'long' ).
				              'a o 11.000' }.
			              {
				              'list'.
				              'es'.
				              #( 'a' '11.000' ).
				              #( 'type' 'and' 'style' 'long' ).
				              'a o 11.000' } }.
	self assert: (comparison differences collect: [ :each | each at: 'text' ] as: Array) equals: #( 'a y hijo' 'a o 11.000' ).
	self assert: comparison explained size equals: 1
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlPairWithoutPlural [
	"CLDR has no `pluralRanges` for Breton. ICU answers `other`, which is a reason only when the library has the category of the second number."

	| case |
	case := #( 'cardinalRange' 'br' #( '5' '21' ) #(  ) 'other' ).
	self assert: (self comparisonOf: { case }) explained size equals: 1.
	MFPlantedFault
		in: MFLocale
		at: #rangeCategoryFrom:to:
		answering: [ :right | 'few' ]
		during: [ self assert: (self comparisonOf: { case }) differences size equals: 1 ]
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlPlantedFaults [
	"Each row has what Node writes and the same text with a fault. The case is one for which a reason is known, or looks like one, so a loose reason would let the fault pass."

	{
		{
			'cardinalRange'.
			'pt-PT'.
			#( '1' '3' ).
			#(  ).
			'other'.
			'one' }.
		{
			'unitRange'.
			'pt-PT'.
			#( '2' '5' ).
			#( 'unit' 'day' 'unitDisplay' 'long' ).
			'2 - 5 dias'.
			'2 - 5 dia' }.
		{
			'number'.
			'en'.
			'1234'.
			#( 'pharo:notation' 'compact' 'roundingPriority' 'morePrecision' ).
			'1.234K'.
			'planted fault' }.
		{
			'numberRange'.
			'en'.
			#( '10' '12' ).
			#( 'pharo:notation' 'compact' 'roundingPriority' 'morePrecision' ).
			(self unescaped: '10\u201312').
			'planted fault' }.
		{
			'date'.
			'fr-ML'.
			'1935-10-05T20:39:37Z'.
			#( 'skeleton' 'dh' 'timeZone' 'Asia/Kathmandu' ).
			'6 2 AM'.
			'7 2 AM' }.
		{
			'calendar'.
			'en'.
			'2124-07-25T12:00:00Z'.
			#( 'skeleton' 'yMd' 'timeZone' 'UTC' 'calendar' 'persian' ).
			'5/4/1503 AP'.
			'5/5/1503 AP' }.
		{
			'calendarRange'.
			'de-AT'.
			#( '1935-03-15T08:28:58Z' '1954-09-22T02:44:56Z' ).
			#( 'skeleton' 'EEEEEdjmsz' 'timeZone' 'America/Los_Angeles' 'calendar' 'persian' ).
			(self unescaped: 'F, 24., 00:28:58 GMT-8\u2009\u2013\u2009D, 30., 19:44:56 GMT-7').
			(self unescaped: 'F, 24., 00:28:58 GMT-8\u2009\u2013\u2009D, 31., 19:44:56 GMT-7') } } do: [ :row |
			| comparison |
			comparison := self comparisonOf: (#( 5 6 ) collect: [ :index | (row first: 4) copyWith: (row at: index) ]).
			self assert: (comparison differences collect: [ :each | each at: 'text' ] as: Array) equals: { row last } ]
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlRanges [
	"The plural form of the last number is planted in the range of days, and a month too many in the one of dates."

	| comparison |
	comparison := self comparisonOf: {
			              {
				              'unitRange'.
				              'sl'.
				              #( '1' '101' ).
				              #( 'unit' 'day' 'unitDisplay' 'long' ).
				              (self unescaped: '1\u2013101 dni') }.
			              {
				              'unitRange'.
				              'sl'.
				              #( '1' '101' ).
				              #( 'unit' 'day' 'unitDisplay' 'long' ).
				              (self unescaped: '1\u2013101 dan') }.
			              {
				              'cardinalRange'.
				              'sl'.
				              #( '1' '101' ).
				              #(  ).
				              'one' }.
			              {
				              'dateRange'.
				              'de'.
				              #( '2026-01-10T10:00:00Z' '2026-01-12T10:00:00Z' ).
				              #( 'skeleton' 'MMMMd' 'timeZone' 'UTC' ).
				              (self unescaped: '10.\u201312. Januar') }.
			              {
				              'dateRange'.
				              'de'.
				              #( '2026-01-10T10:00:00Z' '2026-01-12T10:00:00Z' ).
				              #( 'skeleton' 'MMMMd' 'timeZone' 'UTC' ).
				              (self unescaped: '10. Januar \u2013 12. Januar') } }.
	self assert: (comparison differences collect: [ :each | each at: 'text' ] as: Array) equals: {
			(self unescaped: '1\u2013101 dan').
			'one'.
			(self unescaped: '10. Januar \u2013 12. Januar') }.
	self assertEmpty: comparison explained
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlReasonOfEra [
	"The habit that only one calendar has is counted under its own reason, not under one that tries it together with others."

	| comparison year options |
	year := '\uD83A\uDD57\uD83A\uDD54\uD83A\uDD54\uD83A\uDD55'.
	options := #( 'skeleton' 'y' 'timeZone' 'UTC' 'calendar' 'ethioaa' ).
	comparison := self comparisonOf: { {
			              'calendar'.
			              'ff-Adlm'.
			              '1953-03-22T15:54:04Z'.
			              options.
			              (self unescaped: year , ' AA') } }.
	self assertEmpty: comparison differences.
	self assert: (comparison explained keys anyOne beginsWith: 'CLDR 48 has other eras for ethiopic-amete-alem').
	comparison := self comparisonOf: { {
			              'calendar'.
			              'ff-Adlm'.
			              '1953-03-22T15:54:04Z'.
			              options.
			              (self unescaped: year , ' AM') } }.
	self assert: comparison differences size equals: 1
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlReasons [
	"Three answers of Node with a known reason, and three wrong ones that look like them."

	| comparison ofSeconds |
	ofSeconds := #( 'unit' 'second' 'unitDisplay' 'long' 'pharo:notation' 'compact' ).
	comparison := self comparisonOf: {
			              {
				              'cardinal'.
				              'fr'.
				              '0.5'.
				              #( 'pharo:notation' 'scientific' ).
				              'many' }.
			              {
				              'unit'.
				              'sr-Latn'.
				              '762194'.
				              ofSeconds.
				              (self unescaped: '762\u00A0hilj. sekunde') }.
			              {
				              'currency'.
				              'zh'.
				              '2'.
				              #( 'currency' 'EUR' 'currencyDisplay' 'name' 'fractionDigits' 0 'pharo:numberingSystem' 'talu' ).
				              (self unescaped: '\u19D2\u6B27\u5143') } }.
	self assertEmpty: comparison differences.
	self assert: comparison explained size equals: 3.
	comparison := self comparisonOf: {
			              {
				              'cardinal'.
				              'en'.
				              '1000000'.
				              #( 'pharo:notation' 'scientific' ).
				              'one' }.
			              {
				              'unit'.
				              'sr-Latn'.
				              '762194'.
				              ofSeconds.
				              (self unescaped: '762\u00A0hilj. sekunda') }.
			              {
				              'number'.
				              'en'.
				              '1234.5'.
				              #( 'pharo:numberingSystem' 'arab' ).
				              (self unescaped: '\u0661,\u0662\u0663\u0664.\u0665') } }.
	self assert: comparison differences size equals: 3
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlRelativeTimes [
	"A right text, a wrong plural form, and a word for a number that is nearly whole."

	| comparison |
	comparison := self comparisonOf: {
			              {
				              'relativeTime'.
				              'en'.
				              '-3'.
				              #( 'unit' 'day' 'style' 'long' ).
				              '3 days ago' }.
			              {
				              'relativeTime'.
				              'en'.
				              '-3'.
				              #( 'unit' 'day' 'style' 'long' ).
				              '3 day ago' }.
			              {
				              'relativeTime'.
				              'en'.
				              '0.998'.
				              #( 'unit' 'day' 'style' 'long' 'numeric' 'auto' ).
				              'tomorrow' }.
			              {
				              'relativeTime'.
				              'en'.
				              '0.9'.
				              #( 'unit' 'day' 'style' 'long' 'numeric' 'auto' ).
				              'tomorrow' } }.
	self assert: (comparison differences collect: [ :each | each at: 'text' ] as: Array) equals: #( '3 day ago' 'tomorrow' ).
	self assert: comparison explained size equals: 1
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlShortMonths [
	"Czech has long names for the months of `dangi` only. The second text has the wrong one."

	| comparison texts |
	texts := { '1953 Osm\u00FD m\u011Bs\u00EDc 28'. '1953 Sedm\u00FD m\u011Bs\u00EDc 28' } collect: [ :each | self unescaped: each ].
	comparison := self comparisonOf: (texts collect: [ :each |
				               {
					               'calendar'.
					               'cs'.
					               '1953-10-05T02:55:12Z'.
					               #( 'skeleton' 'yMMMd' 'timeZone' 'UTC' 'calendar' 'dangi' ).
					               each } ]).
	self assert: (comparison differences collect: [ :each | each at: 'text' ] as: Array) equals: { texts second }.
	self assert: comparison explained size equals: 1
]

{ #category : 'tests' }
MFRandomComparisonTest >> testIntlSignOfHiddenNumber [
	"Node writes minus two days as `two days` in Arabic. A word of another number has no reason."

	| comparison |
	comparison := self comparisonOf: (#( '\u064A\u0648\u0645\u0627\u0646' '\u064A\u0648\u0645' ) collect: [ :text |
				               {
					               'unit'.
					               'ar'.
					               '-2'.
					               #( 'unit' 'day' 'unitDisplay' 'long' ).
					               (self unescaped: text) } ]).
	self assert: comparison explained size equals: 1.
	self assert: comparison differences size equals: 1
]

{ #category : 'tests' }
MFRandomComparisonTest >> testMixedData [
	"An entry of the newer release changes the text, and a longer path below an entry nothing more."

	| older |
	older := self olderEstonianData.
	{
		(#(  ) -> 'a, b, ja c').
		(#( #( 'lists' 'and' 'long' '2' ) ) -> 'a, b, ja c').
		(#( #( 'lists' 'and' 'long' 'end' ) ) -> 'a, b ja c').
		(#( #( 'lists' ) #( 'lists' 'and' 'long' '2' ) ) -> 'a, b ja c').
		(#( #( 'lists' 'and' 'long' '2' ) #( 'lists' ) ) -> 'a, b ja c') } do: [ :each |
			| data |
			data := MFMixedLocaleData older: older newer: MFAllLanguages current data entries: each key.
			self assert: ((MFListFormat locale: (data localeNamed: 'et')) format: #( 'a' 'b' 'c' )) equals: each value ]
]

{ #category : 'tests' }
MFRandomComparisonTest >> testMixedDataWithoutEntry [
	"An entry that the newer release does not have goes away."

	| data |
	data := MFMixedLocaleData
		        older: self olderEstonianData
		        newer: MFAllLanguages current data
		        entries: #( #( 'lists' 'and' 'long' '5' ) ).
	self
		assert: (((data localeNamed: 'et') sectionAt: 'lists') at: 'and' at: 'long') keys sorted
		equals: #( '2' 'end' 'middle' 'start' ).
	self assertCollection: (((data localeNamed: 'et') sectionAt: 'lists') at: 'and' at: 'short') keys includesAll: #( '5' )
]

{ #category : 'tests' }
MFRandomComparisonTest >> testReleases [
	"The comma went away in the newer release. The first text is the one of the older release and has an entry as its reason, the second one is the same in both, and the third is wrong for the older one too."

	| comparison |
	comparison := MFReleaseComparison older: self olderEstonianData newer: MFAllLanguages current data.
	{
		(#( 'a' 'b' 'c' ) -> 'a, b, ja c').
		(#( 'a' 'b' ) -> 'a ja b').
		(#( 'a' 'b' 'd' ) -> 'a, b ja d') } do: [ :each |
			comparison compare: (Dictionary newFromPairs: {
						 'kind'.
						 'list'.
						 'locale'.
						 'et'.
						 'value'.
						 each key.
						 'options'.
						 (Dictionary newFromPairs: #( 'type' 'and' 'style' 'long' )).
						 'text'.
						 each value }) ].
	self assertEmpty: comparison differences.
	self assert: comparison explained keys asArray equals: #( #( 'lists' 'and' 'long' 'end' ) ).
	self assert: (comparison explained anyOne collect: [ :each | each at: 'newer' ] as: Array) equals: #( 'a, b ja c' 'a, b ja d' ).
	self assert: (comparison intl differences collect: [ :each | each at: 'ours' ] as: Array) equals: #( 'a, b, ja d' )
]

{ #category : 'tests' }
MFRandomComparisonTest >> testSameTree [

	| comparison |
	comparison := self treeComparisonOf: 'Hello {$name}!' errors: #(  ) tree: (self treeOf: 'Hello {|| }' , '!').
	self assert: comparison differences size equals: 1.
	comparison := self treeComparisonOf: 'Hello {$name}!' errors: #(  ) tree: (self treeOf: 'Hello { $name }!').
	self assertEmpty: comparison differences
]

{ #category : 'tests' }
MFRandomComparisonTest >> testSignsOfOtherDigits [
	"With Thai digits Bosnian has a space before the sign of percent. Only the XML of CLDR says so."

	| comparison space |
	space := Character nbsp asString.
	comparison := self comparisonOf: { {
			              'percent'.
			              'bs'.
			              '0.5'.
			              #( 'pharo:numberingSystem' 'thai' ).
			              ((String withAll: {
					                (Character value: 16rE55).
					                (Character value: 16rE50) }) , space , '%') } }.
	self assertEmpty: comparison differences.
	self assertEmpty: comparison explained
]

{ #category : 'tests' }
MFRandomComparisonTest >> testTreeErrors [

	| comparison |
	comparison := self treeComparisonOf: '{' errors: #( 'parse-error' ) tree: nil.
	self assertEmpty: comparison differences.
	comparison := self treeComparisonOf: 'a' errors: #( 'parse-error' ) tree: nil.
	self assert: comparison differences size equals: 1.
	comparison := self treeComparisonOf: '{:f a=1 a=2}' errors: #( 'duplicate-option-name' ) tree: nil.
	self assertEmpty: comparison differences.
	comparison := self treeComparisonOf: '{' errors: #(  ) tree: (self treeOf: 'a').
	self assert: comparison differences size equals: 1
]

{ #category : 'tests' }
MFRandomComparisonTest >> testTreeExplanations [

	| comparison marks |
	comparison := self treeComparisonOf: 'a' , Character null asString errors: #(  ) tree: (self treeOf: 'a').
	self assert: comparison explained size equals: 1.
	marks := (Character codePoint: 16r2068) asString , (Character codePoint: 16r200E) asString.
	comparison := self treeComparisonOf: '{$' , marks , 'a}' errors: #(  ) tree: (self treeOf: '{$a}').
	self assert: comparison explained size equals: 1.
	self assertEmpty: comparison differences
]

{ #category : 'private' }
MFRandomComparisonTest >> treeComparisonOf: aString errors: aCollection tree: aTree [

	| case |
	case := Dictionary new.
	case
		at: 'source' put: aString;
		at: 'errors' put: aCollection.
	aTree ifNotNil: [ case at: 'tree' put: aTree ].
	^ MFTreeComparison new
		  compareLine: (STONJSON toString: case);
		  yourself
]

{ #category : 'private' }
MFRandomComparisonTest >> treeOf: aString [

	^ (MFParser parse: aString) asDataModel
]
