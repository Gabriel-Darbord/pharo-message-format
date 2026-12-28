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
MFReadConformanceTest >> case: aKind of: aString in: aName reading: aDictionaryOrNil [
	"A random text that ICU4J refuses in the strict mode, and reads so in the lenient mode."

	^ self
		  case: aKind
		  of: aString
		  in: aName
		  strict: nil
		  lenient: aDictionaryOrNil
]

{ #category : 'private' }
MFReadConformanceTest >> case: aKind of: aString in: aName strict: aDictionaryOrNil lenient: anotherOrNil [
	"A random text with what the two modes of ICU4J read, or nil."

	| locale format |
	locale := MFLocale named: aName.
	format := MFNumberFormat locale: locale.
	^ MFRandomReadingCase new
		  settings: {
				  ('locale' -> aName).
				  ('kind' -> aKind).
				  ('text' -> aString).
				  ('strict' -> aDictionaryOrNil).
				  ('lenient' -> anotherOrNil).
				  ('digits' -> nil).
				  ('decimal' -> format decimalSign).
				  ('group' -> format groupSign) } asDictionary
		  locale: locale;
		  yourself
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

{ #category : 'private' }
MFReadConformanceTest >> explanationWithAnyGroupsOf: aCase [
	"With a fault in the reader: no group is wrong."

	MFPlantedFault
		in: MFNumberScanner
		at: #wrongGroupIn:
		answering: [ :right | 0 ]
		during: [
				self assert: aCase isRead.
				^ aCase explanation ]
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
MFReadConformanceTest >> testReasonOfAsciiDigits [
	"Bengali writes the same groups with both kinds of digits. The number must be the one that the text says. For the own digits, the reason is only for the comma that ICU takes as a decimal sign."

	| caseOf own reading |
	caseOf := [ :text |
		          self
			          case: 'number'
			          of: text
			          in: 'bn'
			          reading: nil ].
	self assert: (caseOf value: '-3,63,263.5') explanation isNotNil.
	self assert: (self explanationWithAnyGroupsOf: (caseOf value: '-3,63,26.5')) isNil.
	own := caseOf value: (self unescaped: '\u09E7,\u09E8\u09E9\u09EA.\u09EB').
	self assert: own isRead.
	self assert: own explanation isNil.
	reading := Dictionary newFromPairs: #( 'number' '1234' 'rest' 0 ).
	own := self
		       case: 'number'
		       of: (self unescaped: '\u0661\u066C\u0662\u0663\u0664,')
		       in: 'ar-LB'
		       strict: reading
		       lenient: reading.
	self deny: own isRead.
	self assert: own explanation isNotNil.
	MFPlantedFault
		in: MFNumberShape
		at: #decimalFor:
		answering: [ :right | right * 2 ]
		during: [ #( '-3,63,263.5' '12.5' ) do: [ :text | self assert: (caseOf value: text) explanation isNil ] ]
]

{ #category : 'tests' }
MFReadConformanceTest >> testReasonOfLatinExponent [
	"The E of a currency is no exponent, and a wrong group before an exponent is no habit of ICU. The Northern Sami of Norway has spaces between groups, and its own sign for the exponent."

	#( '5E3' '1 234,5e-3' ',5E3' ) do: [ :text |
			| case |
			case := self
				        case: 'number'
				        of: text
				        in: 'se'
				        reading: nil.
			self assert: case isRead.
			self assert: case explanation isNotNil ].
	#( 'currency' '23 99,00 SEK' 'number' '23 99E3' ) pairsDo: [ :kind :text |
			self assert: (self explanationWithAnyGroupsOf: (self
						  case: kind
						  of: text
						  in: 'se'
						  reading: nil)) isNil ]
]

{ #category : 'tests' }
MFReadConformanceTest >> testReasonOfOtherRupee [
	"A code says which rupee it is. The symbol of India is no symbol of Pakistan."

	| explanationOf rupee |
	explanationOf := [ :text |
		                 (self
			                  case: 'currency'
			                  of: text
			                  in: 'en'
			                  reading: (Dictionary newFromPairs: #( 'number' '5' 'currency' 'INR' 'rest' 0 ))) explanation ].
	rupee := (Character codePoint: 16r20B9) asString.
	MFPlantedFault
		in: MFNumberReader
		at: #nearestOf:
		answering: [ :right |
				right collect: [ :each |
						MFNumberMeaning
							decimal: each decimal
							name: 'PKR'
							rank: 1
							place: 1 ] ]
		during: [
				{
					'INR 5'.
					(rupee , '5').
					'5 Indian rupees' } do: [ :text | self assert: (explanationOf value: text) isNil ] ].
	self assert: (explanationOf value: 'Rs 5') isNotNil
]

{ #category : 'tests' }
MFReadConformanceTest >> testReasonOfTwoSpaces [
	"The space before the percent sign is not one between groups."

	self assert: (self explanationWithAnyGroupsOf: (self
				  case: 'percent'
				  of: (self unescaped: '9 00\u00A0%')
				  in: 'fr'
				  reading: nil)) isNil
]

{ #category : 'tests' }
MFReadConformanceTest >> testReasonOfUnknownName [
	"ICU does not know the name, but the currency must be one that the text says."

	| caseOf |
	caseOf := [ :text |
		          self
			          case: 'currency'
			          of: text
			          in: 'en'
			          reading: nil ].
	self assert: (caseOf value: '5 usd') isRead.
	self assert: (caseOf value: '5 usd') hasCurrencyOfAnswer.
	self assert: (caseOf value: '5 us dollars') hasCurrencyOfAnswer.
	MFPlantedFault
		in: MFNumberReader
		at: #nearestOf:
		answering: [ :right |
				right collect: [ :each |
						MFNumberMeaning
							decimal: each decimal
							name: 'PKR'
							rank: 1
							place: 1 ] ]
		during: [
				#( '$5' '5 usd' '5 US dollars' ) do: [ :text |
						self assert: (caseOf value: text) isRead.
						self assert: (caseOf value: text) explanation isNil ] ]
]
