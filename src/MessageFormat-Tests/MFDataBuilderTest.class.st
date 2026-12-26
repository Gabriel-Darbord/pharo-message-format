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
MFDataBuilderTest >> testNumberingSystemsOfTheRoot [
	"Only `arab` is read: `latn` is in the JSON of each language, and `deva` is written as `latn`."

	| systems |
	systems := (MFRootSystemsReader new
		            source: '<numbers>
	<symbols numberSystem="latn"><decimal>.</decimal></symbols>
	<symbols numberSystem="arab">
		<decimal>٫</decimal>
		<percentSign>٪</percentSign>
		<timeSeparator>:</timeSeparator>
	</symbols>
	<symbols numberSystem="deva">
		<alias source="locale" path="../symbols[@numberSystem=''latn'']"/>
	</symbols>
	<percentFormats numberSystem="arab">
		<percentFormatLength><percentFormat><pattern>#,##0%</pattern></percentFormat></percentFormatLength>
	</percentFormats>
</numbers>';
		            systems).
	self assert: systems keys asArray equals: #( 'arab' ).
	self assert: ((systems at: 'arab') at: 'percent') equals: '#,##0%'.
	self assert: ((systems at: 'arab') at: 'symbols') equals: (Dictionary newFromPairs: #( 'decimal' '٫' 'percentSign' '٪' ))
]
