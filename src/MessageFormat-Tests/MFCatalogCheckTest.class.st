"
I check that MFCatalogCheck finds each kind of problem, and nothing in a good translation.
"
Class {
	#name : 'MFCatalogCheckTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Catalogs',
	#package : 'MessageFormat-Tests',
	#tag : 'Catalogs'
}

{ #category : 'private' }
MFCatalogCheckTest >> assert: aSource in: aLanguage from: anEnglishSource has: descriptions [
	"One message with the key `a`. Each description is the kind and a part of the text."

	| translations problems |
	translations := MFTranslations sourceLanguage: 'en'.
	translations
		language: 'en' messages: { ('a' -> anEnglishSource) } asDictionary;
		language: aLanguage messages: { ('a' -> aSource) } asDictionary.
	problems := translations check reject: [ :each | each language = 'en' and: [ aLanguage ~= 'en' ] ].
	self assert: (problems collect: [ :each | each kind ] as: Array) equals: (descriptions collect: [ :each | each key ] as: Array).
	problems with: descriptions do: [ :problem :each | self assert: problem description includesSubstring: each value ].
	^ problems
]

{ #category : 'private' }
MFCatalogCheckTest >> assert: aString includesSubstring: anotherString [

	self assert: (aString includesSubstring: anotherString) description: [ aString , ' does not include ' , anotherString ]
]

{ #category : 'private' }
MFCatalogCheckTest >> plural: keys [

	^ String streamContents: [ :stream |
			  stream nextPutAll: '.input {$n :number} .match $n'.
			  keys do: [ :each |
					  stream
						  space;
						  nextPutAll: each;
						  nextPutAll: ' {{x}}' ] ]
]

{ #category : 'tests' }
MFCatalogCheckTest >> testBrokenMessage [

	| problem |
	problem := (self
		            assert: 'Bonjour {$name'
		            in: 'fr'
		            from: 'Hello {$name}'
		            has: { (#'broken-message' -> 'line 1, column 15') }) first.
	self assert: problem cause class equals: MFSyntaxError.
	self assert: problem printString includesSubstring: '
              ^' withInternalLineEndings.
	self deny: problem isHint
]

{ #category : 'tests' }
MFCatalogCheckTest >> testBrokenSource [
	"Nothing can be compared with it."

	self
		assert: 'Bonjour {$name}'
		in: 'fr'
		from: 'Hello {$name'
		has: #(  )
]

{ #category : 'tests' }
MFCatalogCheckTest >> testExactKeyForForm [
	"Only the number 1 has the form `one` in English. In French, 0 has it too."

	self
		assert: (self plural: #( '1' '*' ))
		in: 'en-GB'
		from: (self plural: #( 'one' '*' ))
		has: #(  ).
	self
		assert: (self plural: #( '1' 'many' '*' ))
		in: 'fr'
		from: (self plural: #( 'one' '*' ))
		has: { (#'missing-plural' -> 'one for $n, which fr needs for 0') }
]

{ #category : 'tests' }
MFCatalogCheckTest >> testFormsOfEachSelector [
	"Only the second selector uses plural forms, so the first one needs none."

	| source |
	source := '.input {$n :integer} .local $m = {$n :offset subtract=1} .match $n $m 1 * {{x}} * one {{x}} * * {{x}}'.
	self
		assert: source
		in: 'en'
		from: source
		has: #(  ).
	self
		assert: source
		in: 'pl'
		from: source
		has: {
				(#'missing-plural' -> 'many for $m').
				(#'missing-plural' -> 'few for $m') }
]

{ #category : 'tests' }
MFCatalogCheckTest >> testFormsOfOptions [
	"With two fraction digits Polish writes 1.00 and 2.00, which are only `other`. A percent is a hundred times its number, and an option from a variable is not known here."

	| simple check |
	simple := self plural: #( 'one' '*' ).
	check := [ :function :problems |
	         | source |
	         source := simple copyReplaceAll: ':number' with: function.
	         self
		         assert: source
		         in: 'pl'
		         from: source
		         has: problems ].
	check value: ':number minimumFractionDigits=2' value: {  }.
	check value: ':percent minimumFractionDigits=2' value: {  }.
	check value: ':percent' value: {
			(#'missing-plural' -> 'many for $n, which pl needs for 0').
			(#'missing-plural' -> 'few for $n, which pl needs for 2') }.
	check value: ':number minimumFractionDigits=$digits' value: {
			(#'missing-plural' -> 'many for $n, which pl needs for 0').
			(#'missing-plural' -> 'few for $n, which pl needs for 2') }.
	check value: ':offset add=1' value: {
			(#'missing-plural' -> 'few for $n, which pl needs for 2').
			(#'missing-plural' -> 'many for $n, which pl needs for 5') }
]

{ #category : 'tests' }
MFCatalogCheckTest >> testFunctions [

	self
		assert: '{$d :my:moon}'
		in: 'fr'
		from: '{$d}'
		has: { (#'unknown-function' -> ':my:moon') }
]

{ #category : 'tests' }
MFCatalogCheckTest >> testGoodTranslation [

	self
		assert: '.input {$n :number} .match $n one {{{$who} a {$n} chat}} many {{{$who} a {$n} de chats}} * {{{$who} a {$n} chats}}'
		in: 'fr'
		from: '.input {$n :number} .match $n one {{{$who} has {$n} cat}} * {{{$who} has {$n} cats}}'
		has: #(  )
]

{ #category : 'tests' }
MFCatalogCheckTest >> testIntegerNeedsNoFractionForm [
	"Czech has the form `many` for fractions only."

	| source |
	source := self plural: #( 'one' 'few' '*' ).
	self
		assert: source
		in: 'cs'
		from: source
		has: { (#'missing-plural' -> 'many for $n, which cs needs for 0.1') }.
	source := source copyReplaceAll: ':number' with: ':integer'.
	self
		assert: source
		in: 'cs'
		from: source
		has: #(  )
]

{ #category : 'tests' }
MFCatalogCheckTest >> testMarkup [

	self
		assert: 'Voir {#i}ici{/i}'
		in: 'fr'
		from: 'Look {#b}here{/b}'
		has: {
				(#'unknown-markup' -> 'markup i').
				(#'missing-markup' -> 'markup b') }
]

{ #category : 'tests' }
MFCatalogCheckTest >> testMissingAndExtraMessages [

	| translations |
	translations := MFTranslations sourceLanguage: 'en'.
	translations
		language: 'en' messages: { ('a' -> 'x') } asDictionary;
		language: 'fr' messages: { ('b' -> 'x') } asDictionary;
		language: 'fr-CA' messages: { ('b' -> 'y') } asDictionary;
		language: 'en-GB' messages: Dictionary new.
	self
		assert: (translations check
				 collect: [ :each |
						 ' ' join: {
								 each language.
								 each key.
								 each kind } ]
				 as: Array)
		equals: #( 'fr a missing-message' 'fr b extra-message' 'fr-CA a missing-message' 'fr-CA b extra-message' )
]

{ #category : 'tests' }
MFCatalogCheckTest >> testNumbersWithoutForms [
	"The message chooses between nothing and something, so it needs no forms."

	self
		assert: (self plural: #( '0' '*' ))
		in: 'pl'
		from: (self plural: #( '0' '*' ))
		has: #(  )
]

{ #category : 'tests' }
MFCatalogCheckTest >> testOrdinal [

	| source |
	source := '.input {$n :number select=ordinal} .match $n one {{x}} two {{x}} few {{x}} * {{x}}'.
	self
		assert: source
		in: 'en'
		from: source
		has: #(  ).
	self
		assert: '.input {$n :number select=ordinal} .match $n * {{x}}'
		in: 'de'
		from: source
		has: #(  )
]

{ #category : 'tests' }
MFCatalogCheckTest >> testPluralForms [

	| problems |
	problems := self
		            assert: (self plural: #( 'one' 'two' '*' ))
		            in: 'pl'
		            from: (self plural: #( 'one' '*' ))
		            has: {
				            (#'missing-plural' -> 'many for $n, which pl needs for 0').
				            (#'missing-plural' -> 'few for $n, which pl needs for 2').
				            (#'unused-plural' -> 'two in pl') }.
	problems do: [ :each | self assert: each isHint ]
]

{ #category : 'tests' }
MFCatalogCheckTest >> testSeveralSelectors [

	self
		assert: '.input {$a :string} .local $b = {$c :number} .local $d = {$b} .match $a $d x one {{x}} * * {{x}}'
		in: 'pl'
		from: '{$a} {$c}'
		has: {
				(#'missing-plural' -> 'many for $d').
				(#'missing-plural' -> 'few for $d') }
]

{ #category : 'tests' }
MFCatalogCheckTest >> testValueThatOnlyChooses [
	"Not every language needs the gender of a person. A value that is in the text is needed, also under a new name."

	self
		assert: '{$name}'
		in: 'fr'
		from: '.input {$gender :string} .match $gender female {{{$name}}} * {{{$name}}}'
		has: #(  ).
	self
		assert: 'x'
		in: 'fr'
		from: '.input {$n :number} .local $m = {$n} .match $n 1 {{x}} * {{{$m}}}'
		has: { (#'missing-variable' -> 'variable n') }
]

{ #category : 'tests' }
MFCatalogCheckTest >> testVariables [

	self
		assert: 'Bonjour {$nom}'
		in: 'fr'
		from: 'Hello {$name}'
		has: {
				(#'unknown-variable' -> 'variable nom').
				(#'missing-variable' -> 'variable name') }
]
