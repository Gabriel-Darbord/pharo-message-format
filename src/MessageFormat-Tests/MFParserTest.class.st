"
I test how the source of a message becomes nodes, how nodes become source again, and the places of the mistakes. MFOfficialSyntaxTest adds the cases of the standard.
"
Class {
	#name : 'MFParserTest',
	#superclass : 'TestCase',
	#category : 'MessageFormat-Tests-Core',
	#package : 'MessageFormat-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
MFParserTest >> assertRoundTrip: aString [

	self assert: (self parse: aString) asMessageSource equals: aString
]

{ #category : 'running' }
MFParserTest >> assertSource: aString failsWith: anErrorClass at: aColumn [
	"A data model error is found after the parsing, a syntax error stops it."

	| error |
	error := [ (self parse: aString) validationErrorsIn: aString ]
		         on: MFSyntaxError
		         do: [ :signal | { signal } ].
	self assert: (error collect: [ :each | each class ] as: Array) equals: { anErrorClass }.
	self assert: error first column equals: aColumn
]

{ #category : 'running' }
MFParserTest >> parse: aString [

	^ MFParser parse: aString
]

{ #category : 'tests - errors' }
MFParserTest >> testAllDataModelErrorsAreFound [

	self assert: (self parse: '.input {$n :f a=1 a=1} .match $n 1 {{}} 1 {{}}') validationErrors size equals: 3
]

{ #category : 'tests - model' }
MFParserTest >> testDataModel [

	self
		assert: (STONJSON toString: (self parse: '{$n :number style=percent @a}') asDataModel)
		equals:
		'{"type":"message","declarations":[],"pattern":[{"type":"expression","arg":{"type":"variable","name":"n"},"function":{"type":"function","name":"number","options":{"style":{"type":"literal","value":"percent"}}},"attributes":{"a":true}}]}'
]

{ #category : 'tests - model' }
MFParserTest >> testEmptyMessage [

	self assertEmpty: (self parse: '') pattern parts
]

{ #category : 'tests - model' }
MFParserTest >> testEscapes [

	self assert: (self parse: 'a \\ \{ \| \} b') pattern parts first value equals: 'a \ { | } b'
]

{ #category : 'tests - model' }
MFParserTest >> testExternalVariables [

	| message |
	message := self parse: '.input {$a :number} .local $b = {$c :f option=$d} {{{$a} {$b} {$e}}}'.
	self assertCollection: message externalVariables hasSameElements: #( 'a' 'c' 'd' 'e' ).
	self assertCollection: message functionNames hasSameElements: #( 'number' 'f' )
]

{ #category : 'tests - errors' }
MFParserTest >> testLinesAndExcerpt [

	| error |
	error := [ self parse: (String cr join: { 'first'. (String lf , 'second {'). 'third' }) ]
		         on: MFSyntaxError
		         do: [ :signal | signal ].
	self assert: error line equals: 3.
	self assert: error column equals: 6.
	self assert: error excerpt lines equals: #( 'third' '     ^' ).
	self assert: (error description beginsWith: 'syntax-error at line 3, column 6: ')
]

{ #category : 'tests - errors' }
MFParserTest >> testLongNestingIsNoProblem [
	"The grammar has no nesting: a long message only takes time."

	| source |
	source := String streamContents: [ :stream | 5000 timesRepeat: [ stream nextPutAll: '{$x} ' ] ].
	self assert: (self parse: source) pattern parts size equals: 10000
]

{ #category : 'tests - model' }
MFParserTest >> testMarkupKinds [

	self assert: ((self parse: '{#b}{/b}{#br /}') pattern parts collect: [ :each | each kind ]) equals: #( #open #close #standalone )
]

{ #category : 'tests - model' }
MFParserTest >> testNodesKnowTheirPlace [

	| source expression |
	source := 'Hello { $name :string }!'.
	expression := (self parse: source) pattern parts second.
	self assert: (source copyFrom: expression start to: expression stop) equals: '{ $name :string }'.
	self assert: (source copyFrom: expression operand start to: expression operand stop) equals: '$name'.
	self assert: (source copyFrom: expression function start to: expression function stop) equals: ':string'
]

{ #category : 'tests - errors' }
MFParserTest >> testPlaceOfDataModelErrors [

	self assertSource: '.input {$n :number} .input {$n} {{}}' failsWith: MFDuplicateDeclaration at: 29.
	self assertSource: '.input {$n} .match $n * {{}}' failsWith: MFMissingSelectorAnnotation at: 20.
	self assertSource: '.input {$n :number} .match $n 1 {{}}' failsWith: MFMissingFallbackVariant at: 31.
	self assertSource: '.input {$n :number} .match $n 1 2 {{}} * {{}}' failsWith: MFVariantKeyMismatch at: 31.
	self assertSource: '.input {$n :number} .match $n 1 {{}} |1| {{}} * {{}}' failsWith: MFDuplicateVariant at: 38.
	self assertSource: '{:f a=1 a=2}' failsWith: MFDuplicateOptionName at: 9
]

{ #category : 'tests - errors' }
MFParserTest >> testPlaceOfSyntaxErrors [

	self assertSource: 'Hello {$name' failsWith: MFSyntaxError at: 13.
	self assertSource: 'Hello } you' failsWith: MFSyntaxError at: 7.
	self assertSource: 'a \n b' failsWith: MFSyntaxError at: 3.
	self assertSource: '{$x :f a}' failsWith: MFSyntaxError at: 9.
	self assertSource: '{$x:f}' failsWith: MFSyntaxError at: 4.
	self assertSource: '{|open}' failsWith: MFSyntaxError at: 2.
	self assertSource: '.input {1 :number} {{}}' failsWith: MFSyntaxError at: 8.
	self assertSource: '.other {$x} {{}}' failsWith: MFSyntaxError at: 1.
	self assertSource: '{{done}} more' failsWith: MFSyntaxError at: 10
]

{ #category : 'tests - model' }
MFParserTest >> testPlaceholder [

	| expression |
	expression := (self parse: 'Hello {$name :string style=|two words| @note}!') pattern parts second.
	self assert: expression operand name equals: 'name'.
	self assert: expression function name equals: 'string'.
	self assert: (expression function optionAt: 'style') value equals: 'two words'.
	self assert: expression attributes first name equals: 'note'.
	self assert: expression attributes first value isNil
]

{ #category : 'tests - model' }
MFParserTest >> testSelectMessage [

	| message |
	message := self parse: '.input {$n :number} .match $n one {{One}} * {{Many}}'.
	self assert: message hasSelectors.
	self assert: message variants size equals: 2.
	self assert: message variants first keys first value equals: 'one'.
	self assert: message variants last isCatchall
]

{ #category : 'tests - model' }
MFParserTest >> testSimpleMessageKeepsItsSpaces [

	self assert: (self parse: '  Hello  ') pattern parts first value equals: '  Hello  '
]

{ #category : 'tests - source' }
MFParserTest >> testSourceOfImpossibleName [

	self should: [ (MFVariable name: 'two words') asMessageSource ] raise: MFSyntaxError
]

{ #category : 'tests - source' }
MFParserTest >> testSourceOfPatternThatLooksLikeDeclaration [

	self assertRoundTrip: '{{ .local}}'.
	self assertRoundTrip: 'not .local'
]

{ #category : 'tests - source' }
MFParserTest >> testSourceOfSelectMessage [

	self assertRoundTrip: '.input {$n :number}
.local $x = {$n :integer}
.match $n $x
1 one {{One}}
* * {{Many {$n}}}' withUnixLineEndings
]

{ #category : 'tests - source' }
MFParserTest >> testSourceOfSimpleMessage [

	self assertRoundTrip: 'Hello {$name :string u:dir=rtl @note=|a b|}, \{ {|two words|} {#b a=$c}x{/b}{#br /}'
]
