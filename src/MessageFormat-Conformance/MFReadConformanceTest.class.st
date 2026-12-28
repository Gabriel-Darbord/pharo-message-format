"
I read the texts of `numberformattestspecification.txt` of ICU 78.3, and compare the numbers. The suites of the file that only write numbers are not mine.
"
Class {
	#name : 'MFReadConformanceTest',
	#superclass : 'MFConformanceTest',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFReadConformanceTest >> addSetting: aLine to: aDictionary [
	"The value is all that follows the name, with the spaces at its end."

	| rest space |
	rest := aLine allButFirst: 4.
	space := rest indexOf: Character space ifAbsent: [ rest size + 1 ].
	aDictionary at: (rest first: space - 1) put: (self unescaped: (rest allButFirst: (space min: rest size)))
]

{ #category : 'private' }
MFReadConformanceTest >> caseFor: aLine names: names head: aDictionary [

	| settings |
	settings := aDictionary copy.
	(aLine splitOn: Character tab) withIndexDo: [ :cell :index | settings at: (names at: index) put: (self unescaped: cell) ].
	^ MFIcuParseCase new
		  settings: settings;
		  yourself
]

{ #category : 'private' }
MFReadConformanceTest >> cases [
	"A suite has a head of settings, then `begin`, the names of the columns, and a line for each case. An empty line ends it."

	| cases head names |
	cases := OrderedCollection new.
	head := Dictionary new.
	(self testData / 'icu' / 'numberformattestspecification.txt') contents linesDo: [ :line |
			(line beginsWith: '//') ifFalse: [
					line trimBoth
						ifEmpty: [
								head := Dictionary new.
								names := nil ]
						ifNotEmpty: [
								(line beginsWith: 'test ')
									ifTrue: [ head at: 'suite' put: (line allButFirst: 5) ]
									ifFalse: [
											(line beginsWith: 'set ')
												ifTrue: [ self addSetting: line to: head ]
												ifFalse: [
														line = 'begin' ifFalse: [
																names
																	ifNil: [ names := line splitOn: Character tab ]
																	ifNotNil: [ (names includes: 'parse') ifTrue: [ cases add: (self caseFor: line names: names head: head) ] ] ] ] ] ] ] ].
	^ cases
]

{ #category : 'private' }
MFReadConformanceTest >> compareCases [

	MFIcuParseCase reasons do: [ :pragma | self explain: (pragma argumentAt: 1) because: (pragma argumentAt: 1) ].
	self cases do: [ :each |
			| actual expected |
			actual := each actual.
			expected := each expected.
			self
				compare: actual
				with: expected
				for: (actual = expected
						 ifTrue: [ '' ]
						 ifFalse: [ each explanation ifNil: [ each at: 'suite' ] ])
				in: [ each text ] ]
]

{ #category : 'tests' }
MFReadConformanceTest >> testCases [

	self
		compareCases;
		assertNoDifferences
]

{ #category : 'tests' }
MFReadConformanceTest >> testPlantedFaults [
	"A reason must not hide a fault of the reader."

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
			MFNumberReader.
			#nearestOf:.
			[ :right |
				right collect: [ :each |
						MFNumberMeaning
							decimal: each decimal * 10
							name: each name
							rank: 1
							place: 1 ] ] } } do: [ :fault |
			self setUp.
			MFPlantedFault
				in: fault first
				at: fault second
				answering: fault third
				during: [ self compareCases ].
			self denyEmpty: self differences ]
]

{ #category : 'tests' }
MFReadConformanceTest >> testReasonOfLatinExponent [
	"The E of a currency is no exponent, and a wrong group before an exponent is no habit of ICU. The Northern Sami of Norway has spaces between groups, and its own sign for the exponent."

	| explanationOf |
	explanationOf := [ :kind :text |
		                 | case |
		                 case := MFRandomReadingCase new.
		                 case
			                 settings: {
					                 ('locale' -> 'se').
					                 ('kind' -> kind).
					                 ('text' -> text).
					                 ('strict' -> nil).
					                 ('lenient' -> nil).
					                 ('digits' -> nil).
					                 ('decimal' -> ',').
					                 ('group' -> Character nbsp asString) } asDictionary
			                 locale: (MFLocale named: 'se').
		                 self assert: case isRead.
		                 case explanation ].
	#( '5E3' '1 234,5e-3' ',5E3' ) do: [ :text | self assert: (explanationOf value: 'number' value: text) isNotNil ].
	MFPlantedFault
		in: MFNumberScanner
		at: #wrongGroupIn:
		answering: [ :right | 0 ]
		during: [
				self assert: (explanationOf value: 'currency' value: '23 99,00 SEK') isNil.
				self assert: (explanationOf value: 'number' value: '23 99E3') isNil ]
]
