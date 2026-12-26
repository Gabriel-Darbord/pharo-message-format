"
I test how the files of the data are made, with a small release in memory.
"
Class {
	#name : 'MFDataBuilderTest',
	#superclass : 'TestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'running' }
MFDataBuilderTest >> section: aDictionary [
	"The sections of a file that has one line."

	^ Dictionary new
		  at: 'numbers' put: (MFDataSection text: (STONJSON toString: (Dictionary new
								     at: 'numbers' put: aDictionary;
								     yourself)));
		  yourself
]

{ #category : 'tests' }
MFDataBuilderTest >> testDifferenceHoldsOnlyChanges [

	| difference |
	difference := (MFSectionDifference removal: nil)
		              from: (Dictionary newFromPairs: #( 'a' 1 'b' 1 'c' 1 ))
		              to: (Dictionary newFromPairs: #( 'a' 1 'b' 2 )).
	self assert: difference equals: (Dictionary newFromPairs: #( 'b' 2 'c' nil ))
]

{ #category : 'tests' }
MFDataBuilderTest >> testDifferenceIsMergedAgain [

	| parent child record |
	parent := Dictionary new
		          at: 'same' put: 'a';
		          at: 'changed' put: 'b';
		          at: 'removed' put: 'c';
		          at: 'nested' put: (Dictionary new
				           at: 'x' put: 1;
				           at: 'y' put: 2;
				           yourself);
		          yourself.
	child := Dictionary new
		         at: 'same' put: 'a';
		         at: 'changed' put: 'B';
		         at: 'nested' put: (Dictionary new
				          at: 'x' put: 1;
				          at: 'z' put: 3;
				          yourself);
		         yourself.
	record := MFLocaleRecord
		          name: 'child'
		          parent: (MFLocaleRecord name: 'parent' parent: nil sections: (self section: parent))
		          sections: (self section: ((MFSectionDifference removal: nil) from: parent to: child)).
	self assert: (record sectionAt: 'numbers') equals: child
]

{ #category : 'tests' }
MFDataBuilderTest >> testFilesHaveOneSortedLineForEachSection [

	| directory |
	directory := FileSystem memory root.
	MFDataBuilder new
		target: directory;
		write: (Dictionary newFromPairs: {
						 'units'.
						 (Dictionary newFromPairs: #( 'b' 1 'a' 2 )).
						 'dates'.
						 #( 1 nil ) })
		to: 'xx'.
	self assert: (directory / 'xx.jsonl') contents lines equals: #( '{"dates":[1,null]}' '{"units":{"a":2,"b":1}}' )
]

{ #category : 'tests' }
MFDataBuilderTest >> testNameOfACalendar [
	"CLDR calls it `ethiopic-amete-alem`, and languages have a shorter name in their extension."

	| types |
	types := Dictionary newFromPairs: {
			         '_description'.
			         'Calendar algorithm key'.
			         'ethioaa'.
			         (Dictionary newFromPairs: #( '_alias' 'ethiopic-amete-alem' )).
			         'hebrew'.
			         (Dictionary newFromPairs: #( '_description' 'Hebrew' )) }.
	self assert: (MFSupplementalDataReader new calendarWithAlias: 'ethiopic-amete-alem' in: types) equals: 'ethioaa'
]

{ #category : 'tests' }
MFDataBuilderTest >> testNameOfAnXMLFile [
	"A disk of Linux tells capitals apart."

	| builder |
	builder := MFDataBuilder new.
	#( 'en' 'en' 'zh-Hant-HK' 'zh_Hant_HK' 'es-419' 'es_419' 'be-tarask' 'be_TARASK' 'ca-ES-valencia' 'ca_ES_VALENCIA' ) pairsDo: [
		:name
		:file | self assert: (builder xmlNameOf: name) equals: file ]
]

{ #category : 'tests' }
MFDataBuilderTest >> testNumberingSystems [
	"Arrows stand for the value of the parent. A value that nobody confirmed is not in the JSON of CLDR, nor in ICU."

	| systems |
	systems := MFNumberSystemsReader new
		           source: ('<ldml><numbers>
	<!-- <symbols numberSystem="arab"><decimal>x</decimal></symbols> -->
	<symbols numberSystem="latn"><decimal>.</decimal></symbols>
	<symbols numberSystem="arab">
		<decimal>,</decimal>
		<group draft="unconfirmed">_</group>
		<percentSign>^^^</percentSign>
		<timeSeparator>:</timeSeparator>
	</symbols>
	<symbols numberSystem="deva">
		<alias source="locale" path="../symbols[@numberSystem=''latn'']"/>
	</symbols>
	<decimalFormats numberSystem="laoo">
		<decimalFormatLength type="short"><decimalFormat><pattern type="1000" count="other">0K</pattern></decimalFormat></decimalFormatLength>
	</decimalFormats>
	<currencyFormats numberSystem="arab"><currencyFormatLength>
		<currencyFormat type="standard"><pattern>$0</pattern><pattern alt="noCurrency">#</pattern></currencyFormat>
		<currencyFormat type="accounting"><alias source="locale" path="../currencyFormat[@type=''standard'']"/></currencyFormat>
	</currencyFormatLength></currencyFormats>
	<miscPatterns numberSystem="beng"><pattern type="range">{0}~{1}</pattern><pattern type="atLeast">{0}+</pattern></miscPatterns>
</numbers></ldml>' copyReplaceAll: '^^^' with: (String new: 3 withAll: (Character value: 16r2191)));
		           systems.
	self assertCollection: systems keys hasSameElements: #( 'arab' 'laoo' 'beng' ).
	self assert: ((systems at: 'arab') at: 'symbols') equals: { ('decimal' -> ',') } asDictionary.
	self assert: ((systems at: 'arab') at: 'currency' at: 'standard') equals: '$0'.
	self assert: ((systems at: 'arab') at: 'currency' at: 'standard-none') equals: '#'.
	self assert: (((systems at: 'arab') at: 'currency') includesKey: 'accountingIsStandard').
	self assert: ((systems at: 'laoo') at: 'short') equals: { ('1000-other' -> '0K') } asDictionary.
	self assert: (systems at: 'beng') equals: { ('range' -> '{0}~{1}') } asDictionary
]

{ #category : 'tests' }
MFDataBuilderTest >> testOtherSystemHasOnlyDifferences [
	"What is the same as for the digits 0 to 9 is not written, and the pattern of accountants is the usual one of the same digits."

	| latin own |
	latin := {
		         ('symbols' -> {
			          ('decimal' -> '.').
			          ('group' -> ',') } asDictionary).
		         ('percent' -> '0%').
		         ('currency' -> {
			          ('standard' -> '$0').
			          ('accounting' -> '($0)').
			          ('names' -> {
				           ('one' -> '{0} {1}').
				           ('other' -> '{0} {1}') } asDictionary) } asDictionary) } asDictionary.
	own := MFLocaleDataReader new
		       otherSystem: {
				       ('symbols' -> {
					        ('decimal' -> '.').
					        ('group' -> '_') } asDictionary).
				       ('percent' -> '0%').
				       ('currency' -> {
					        ('standard' -> '0$').
					        ('accountingIsStandard' -> '').
					        ('names' -> { ('other' -> '{0}{1}') } asDictionary) } asDictionary) } asDictionary
		       beside: latin.
	self assertCollection: own keys hasSameElements: #( 'symbols' 'currency' ).
	self assert: (own at: 'symbols') equals: { ('group' -> '_') } asDictionary.
	self assert: (own at: 'currency' at: 'accounting') equals: '0$'.
	self assert: (own at: 'currency' at: 'names') equals: {
			('one' -> '{0} {1}').
			('other' -> '{0}{1}') } asDictionary
]

{ #category : 'tests' }
MFDataBuilderTest >> testOwnPatternsOfACalendarStay [
	"The pattern for `yM` is the shared one, and the calendar has it itself. The one for `y` is only shared."

	| patterns difference |
	patterns := { ('dates' -> { ('available' -> {
		              ('yM' -> 'M y').
		              ('y' -> 'y') } asDictionary) } asDictionary) } asDictionary.
	difference := Dictionary new.
	MFLocaleDataReader new
		skeletons: { ('hebrew' -> #( 'yM' 'yQ' ) asSet) } asDictionary;
		addOwnPatternsOf: 'hebrew' from: patterns to: difference;
		addOwnPatternsOf: 'indian' from: patterns to: difference.
	self assert: difference equals: { ('dates' -> { ('available' -> { ('yM' -> 'M y') } asDictionary) } asDictionary) } asDictionary
]

{ #category : 'tests' }
MFDataBuilderTest >> testSkeletonsOfCalendars [
	"Neither a pattern of the parent nor one that nobody confirmed is there."

	| skeletons |
	skeletons := MFCalendarSkeletonsReader new
		             source: ('<dates><calendars>
	<calendar type="hebrew"><dateTimeFormats><availableFormats>
		<dateFormatItem id="yM">M y</dateFormatItem>
		<dateFormatItem id="yMd">^^^</dateFormatItem>
		<dateFormatItem id="y" draft="unconfirmed">y</dateFormatItem>
	</availableFormats></dateTimeFormats></calendar>
	<calendar type="roc"><dateTimeFormats><availableFormats><alias source="locale" path="x"/></availableFormats></dateTimeFormats></calendar>
</calendars></dates>' copyReplaceAll: '^^^' with: (String new: 3 withAll: (Character value: 16r2191)));
		             skeletons.
	self assert: skeletons equals: { ('hebrew' -> #( 'yM' ) asSet) } asDictionary
]

{ #category : 'tests' }
MFDataBuilderTest >> testTableAfterCommentsWithBraces [
	"The source of ICU has the bits of the last years in a comment, with the brace that ends the table."

	| directory table |
	directory := FileSystem memory root.
	directory / 'islamcal.cpp' writeStreamDo: [ :stream |
			stream nextPutAll: 'UMALQURA_YEAR_START = 1300;
static const int32_t UMALQURA_MONTHLENGTH[] = {
    //* 1300 */ "0101 0101 0110",
    0x0AAA,
    //* 1301 */ "1101 0101 0100", };
    0x0D54
};
CIVIL_EPOC = 1948440;
(354.36720 * static_cast<double>(year)) + 460322.05' ].
	table := MFSupplementalDataReader new
		         source: directory;
		         monthsOfUmmAlQura.
	self assert: (table at: 'years') equals: #( 16rAAA 16rD54 ).
	self assert: (table at: 'firstDay') equals: 2408762
]
