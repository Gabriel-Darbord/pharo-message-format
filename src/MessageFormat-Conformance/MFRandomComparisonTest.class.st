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

{ #category : 'tests' }
MFRandomComparisonTest >> testCalendarDays [
	"The same month three times: as Node gives it, in the wrong month, and with a day that is not there. In 5784 there are two months of Adar, and the leap one has the number 6."

	| comparison |
	comparison := MFCalendarComparison new.
	comparison compareLine: '{"calendar":"hebrew","start":"2024-02-10","era":"AM","year":"5784","number":"6","day":1,"days":30}'.
	self assertEmpty: comparison differences.
	self assert: comparison counts size equals: 30.
	comparison compareLine: '{"calendar":"hebrew","start":"2024-02-10","era":"AM","year":"5784","number":"7","day":1,"days":30}'.
	self assert: comparison differences size equals: 30.
	comparison compareLine: '{"calendar":"hebrew","start":"2024-02-10","era":"AM","year":"5784","number":"6","day":1,"days":31}'.
	self assert: comparison differences size equals: 31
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
MFRandomComparisonTest >> testIntlReasons [
	"Three answers of Node with a known reason, and three wrong ones that look like them."

	| comparison caseOf |
	comparison := MFIntlComparison new
		              data: MFAllLanguages current data;
		              yourself.
	caseOf := [ :kind :locale :value :options :text |
		          Dictionary newFromPairs: {
				          'kind'.
				          kind.
				          'locale'.
				          locale.
				          'value'.
				          value.
				          'options'.
				          (Dictionary newFromPairs: options).
				          'text'.
				          text } ].
	{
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
			#( 'unit' 'second' 'unitDisplay' 'long' 'pharo:notation' 'compact' ).
			'762 hilj. sekunde' }.
		{
			'currency'.
			'zh'.
			'2'.
			#( 'currency' 'EUR' 'currencyDisplay' 'name' 'fractionDigits' 0 'pharo:numberingSystem' 'talu' ).
			(String withAll: {
					 (Character value: 16r19D2).
					 (Character value: 16r6B27).
					 (Character value: 16r5143) }) } } do: [ :each | comparison compare: (caseOf valueWithArguments: each) ].
	self assertEmpty: comparison differences.
	self assert: comparison explained size equals: 3.
	{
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
			#( 'unit' 'second' 'unitDisplay' 'long' 'pharo:notation' 'compact' ).
			'762 hilj. sekunda' }.
		{
			'number'.
			'en'.
			'1234.5'.
			#( 'pharo:numberingSystem' 'arab' ).
			'١,٢٣٤.٥' } } do: [ :each | comparison compare: (caseOf valueWithArguments: each) ].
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
