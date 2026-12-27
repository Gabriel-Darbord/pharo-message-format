"
I test the class that my name starts with. `docs/conformance.md` says how the texts are compared with Intl in all languages.
"
Class {
	#name : 'MFListJoinerTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'tests' }
MFListJoinerTest >> testHebrew [
	"A hyphen stands before all that is no Hebrew letter. A pattern that has one already gets no second one."

	| format |
	format := MFListFormat locale: 'he'.
	self
		assert: (format format: {
					 'a'.
					 (self unescaped: '\u05D3\u05E7\u05D5\u05EA') })
		equals: (self unescaped: 'a \u05D5\u05D3\u05E7\u05D5\u05EA').
	self assert: (format format: #( 'a' '9' )) equals: (self unescaped: 'a \u05D5-9').
	self assert: (format format: #( 'a' 'b' 'c' )) equals: (self unescaped: 'a, b \u05D5-c').
	self assert: (format format: #( 'a' '' )) equals: (self unescaped: 'a \u05D5').
	self assert: (MFHebrewListJoiner new join: (self unescaped: ' \u05D5-') before: '9') equals: (self unescaped: ' \u05D5-')
]

{ #category : 'tests' }
MFListJoinerTest >> testLanguageWithoutRules [

	self assert: (MFListJoiner for: 'fr') class equals: MFListJoiner.
	self assert: ((MFListJoiner for: 'fr') join: ' et ' before: 'Irma') equals: ' et '
]

{ #category : 'tests' }
MFListJoinerTest >> testSpanishAnd [

	| format |
	format := MFListFormat locale: 'es-MX'.
	#( 'iglesia' 'Irene' 'hijo' 'HIPO' 'hi' ) do: [ :each |
			self
				assert: (format format: {
							 'a'.
							 each })
				equals: 'a e ' , each ].
	#( 'hielo' 'Hiato' 'yate' 'orca' '1' '' ) do: [ :each |
			self
				assert: (format format: {
							 'a'.
							 each })
				equals: 'a y ' , each ].
	self assert: (format format: #( 'Irma' 'Irene' 'Ignacio' )) equals: 'Irma, Irene e Ignacio'
]

{ #category : 'tests' }
MFListJoinerTest >> testSpanishOr [

	| format |
	format := (MFListFormat locale: 'es')
		          type: 'or';
		          yourself.
	#( 'orca' 'Oslo' 'hoy' '8' '80' '11' '11 km' '11.000' '11000' '11,5' ) do: [ :each |
			self
				assert: (format format: {
							 'a'.
							 each })
				equals: 'a u ' , each ].
	#( 'hijo' 'uva' '110' '1100' '1' '18' '' ) do: [ :each |
			self
				assert: (format format: {
							 'a'.
							 each })
				equals: 'a o ' , each ]
]
