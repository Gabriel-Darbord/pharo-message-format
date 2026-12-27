"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFListFormatTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'tests' }
MFListFormatTest >> testOldNamesOfLanguages [
	"`spa` is `es`, and `iw` and `heb` are `he`: their lists follow the same rules."

	#( 'es-MX' 'spa-MX' ) do: [ :each | self assert: ((MFListFormat locale: each) format: #( 'Ana' 'Irene' )) equals: 'Ana e Irene' ].
	#( 'he' 'iw' 'heb' ) do: [ :each |
		self assert: ((MFListFormat locale: each) format: #( 'Ana' 'Irene' )) equals: (self unescaped: 'Ana \u05D5-Irene') ]
]

{ #category : 'tests' }
MFListFormatTest >> testParts [

	self assert: ((MFListFormat locale: 'en') partsFor: #( 'a' 'b' 'c' )) asArray equals: {
			(#element -> 'a').
			(#literal -> ', ').
			(#element -> 'b').
			(#literal -> ', and ').
			(#element -> 'c') }
]

{ #category : 'tests' }
MFListFormatTest >> testSizes [

	| format |
	format := MFListFormat locale: 'en'.
	self
		assert: (#( #(  ) #( 'a' ) #( 'a' 'b' ) #( 'a' 'b' 'c' ) #( 'a' 'b' 'c' 'd' 'e' ) ) collect: [ :each | format format: each ])
		equals: #( '' 'a' 'a and b' 'a, b, and c' 'a, b, c, d, and e' )
]

{ #category : 'tests' }
MFListFormatTest >> testTextAfterTheLastElement [
	"Tigrinya writes `and` after each of the last two elements."

	self assert: ((MFListFormat locale: 'ti') format: #( 'a' 'b' 'c' )) equals: (self unescaped: 'a\u1363 b\u1295 c\u1295')
]

{ #category : 'tests' }
MFListFormatTest >> testTypesAndWidths [

	| texts |
	texts := #( 'and' 'or' 'unit' ) collect: [ :type |
			         #( 'long' 'short' 'narrow' ) collect: [ :width |
					         (MFListFormat locale: 'en')
						         type: type;
						         width: width;
						         format: #( 'a' 'b' ) ] ].
	self assert: texts equals: #( #( 'a and b' 'a & b' 'a, b' ) #( 'a or b' 'a or b' 'a or b' ) #( 'a, b' 'a, b' 'a b' ) )
]

{ #category : 'tests' }
MFListFormatTest >> testUnknownType [

	self
		should: [
				(MFListFormat locale: 'en')
					type: 'xor';
					format: #( 'a' 'b' ) ]
		raise: MFError
		whoseDescriptionIncludes: 'xor'
		description: 'The error names the type'
]
