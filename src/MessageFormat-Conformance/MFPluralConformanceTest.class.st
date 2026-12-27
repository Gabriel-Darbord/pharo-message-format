"
I compare the plural rules with the samples of the Unicode project for ICU 78, in `plurals.xml` and `ordinals.xml`. Each rule there has sample numbers for its category.
"
Class {
	#name : 'MFPluralConformanceTest',
	#superclass : 'MFConformanceTest',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'private' }
MFPluralConformanceTest >> attribute: aName in: aString [

	| mark |
	mark := aName , '="'.
	^ (aString allButFirst: (aString findString: mark) + mark size - 1) copyUpTo: $"
]

{ #category : 'private' }
MFPluralConformanceTest >> check: rules samples: samples category: aCategory locale: aName [

	samples do: [ :each |
			self
				compare: (rules categoryOf: (MFPluralOperands from: each))
				with: aCategory
				for: aName
				in: [ each ] ]
]

{ #category : 'private' }
MFPluralConformanceTest >> checkFile: aName rules: aSelector [
	"The files hold one rule on a line, inside an element that names the locales."

	| names |
	(self testData / 'conformance' / 'icu78' / aName) contents linesDo: [ :line |
			(line includesSubstring: '<pluralRules ') ifTrue: [ names := (self attribute: 'locales' in: line) substrings: ' ' ].
			(line includesSubstring: '<pluralRule ') ifTrue: [
					| samples category |
					samples := self samplesIn: ((line copyAfter: $>) copyUpTo: $<).
					category := self attribute: 'count' in: line.
					names do: [ :each |
							self
								check: ((self locale: each) perform: aSelector)
								samples: samples
								category: category
								locale: each ] ] ].
	self assertNoDifferences
]

{ #category : 'private' }
MFPluralConformanceTest >> samplesFrom: aStart to: anEnd [

	| digits first last |
	digits := (aStart includes: $.)
		          ifTrue: [ (aStart copyAfter: $.) size ]
		          ifFalse: [ 0 ].
	first := (aStart copyWithout: $.) asInteger.
	last := (anEnd copyWithout: $.) asInteger.
	^ (first to: last) collect: [ :each |
			  digits = 0
				  ifTrue: [ each printString ]
				  ifFalse: [
						  '{1}.{2}' format: {
								  (each // (10 raisedTo: digits)).
								  (each \\ (10 raisedTo: digits) printPaddedWith: $0 to: digits) } ] ]
]

{ #category : 'private' }
MFPluralConformanceTest >> samplesIn: aString [
	"The numbers after @integer and @decimal. `0~3` stands for 0, 1, 2 and 3, and `0.0~0.2` for 0.0, 0.1 and 0.2."

	| result |
	result := OrderedCollection new.
	((aString copyFrom: (aString indexOf: $@ ifAbsent: [ aString size + 1 ]) to: aString size) substrings: ' ,') do: [ :each |
			| ends |
			ends := each substrings: '~'.
			ends size = 2
				ifTrue: [ result addAll: (self samplesFrom: ends first to: ends second) ]
				ifFalse: [ each first isDigit ifTrue: [ result add: each ] ] ].
	^ result
]

{ #category : 'tests' }
MFPluralConformanceTest >> testCardinals [
	"The samples are of CLDR 48. With the data of CLDR 48 there is no difference."

	self
		explain: 'vi' because: 'CLDR 48 had only `other`. CLDR 49 has `one` too: i = 0 or n = 1.';
		explain: 'gl' because: 'CLDR 49 has the category `many`, as Spanish: 1000000 is `many`.';
		checkFile: 'plurals.xml' rules: #cardinalRules
]

{ #category : 'tests' }
MFPluralConformanceTest >> testOrdinals [
	"The samples are of CLDR 48. With the data of CLDR 48 there is no difference."

	self
		explain: 'af' because: 'CLDR 48 had only `other`. CLDR 49 has `few`.';
		explain: 'bg' because: 'CLDR 48 had only `other`. CLDR 49 has `one`, `two` and `few`.';
		explain: 'es' because: 'CLDR 48 had only `other`. CLDR 49 has `one`.';
		checkFile: 'ordinals.xml' rules: #ordinalRules
]

{ #category : 'tests' }
MFPluralConformanceTest >> testRanges [
	"The samples are of CLDR 48. The library has the rules of CLDR 49."

	| names |
	(self testData / 'conformance' / 'icu78' / 'pluralRanges.xml') contents linesDo: [ :line |
			(line includesSubstring: '<pluralRanges ') ifTrue: [ names := (self attribute: 'locales' in: line) substrings: ' ' ].
			(line includesSubstring: '<pluralRange ') ifTrue: [
					| start end |
					start := self attribute: 'start' in: line.
					end := self attribute: 'end' in: line.
					names do: [ :each |
							self
								compare: ((self locale: each) rangeCategoryFrom: start to: end)
								with: (self attribute: 'result' in: line)
								for: each
								in: [ start , ' to ' , end ] ] ] ].
	self assertNoDifferences
]
