"
I test the messages themselves: the values, the choice of a variant, what a mistake writes, and the parts of a result.
"
Class {
	#name : 'MFMessageFormatTest',
	#superclass : 'MFFormattingTestCase',
	#category : 'MessageFormat-Tests-Formatting',
	#package : 'MessageFormat-Tests',
	#tag : 'Formatting'
}

{ #category : 'tests' }
MFMessageFormatTest >> testDictionaries [
	"The ordered and the small one are no subclasses of Dictionary."

	{
		Dictionary.
		OrderedDictionary.
		SmallDictionary } do: [ :each |
			| values |
			values := each new.
			values at: 'name' put: 'Ada'.
			self assert: ((self message: 'Hello {$name}') format: values) equals: 'Hello Ada' ]
]

{ #category : 'tests' }
MFMessageFormatTest >> testErrorsShowThePlace [

	| error |
	error := (self
		          resultOf: 'Hello
{$name}'
		          with: #(  )) errors first.
	self assert: error line equals: 2.
	self assert: error column equals: 2
]

{ #category : 'tests' }
MFMessageFormatTest >> testExactKeyIsStrongerThanCategory [

	self assert: '.local $n = {1 :number} .match $n one {{category}} 1 {{exact}} * {{other}}' writes: 'exact'
]

{ #category : 'tests' }
MFMessageFormatTest >> testFirstSelectorDecides [

	| source |
	source := '.input {$a :string} .input {$b :number} .match $a $b * 1 {{b}} x * {{a}} * * {{none}}'.
	self
		assert: source
		with: {
				('a' -> 'x').
				('b' -> 1) }
		writes: 'a'.
	self
		assert: source
		with: {
				('a' -> 'y').
				('b' -> 1) }
		writes: 'b'.
	self
		assert: source
		with: {
				('a' -> 'y').
				('b' -> 2) }
		writes: 'none'
]

{ #category : 'tests' }
MFMessageFormatTest >> testFormatOnError [

	| errors |
	errors := OrderedCollection new.
	self assert: ((self message: '{$a} {$b}') format: #(  ) onError: [ :error | errors add: error type ]) equals: '{$a} {$b}'.
	self assert: errors asArray equals: #( 'unresolved-variable' 'unresolved-variable' )
]

{ #category : 'tests' }
MFMessageFormatTest >> testLanguageThatIsNotLoaded [

	MFLocaleData current: (MFLocaleData on: MFLocaleData defaultDirectory).
	self should: [ MessageFormat locale: 'fr' source: 'Bonjour' ] raise: MFMissingData
]

{ #category : 'tests' }
MFMessageFormatTest >> testMarkup [

	| result part |
	result := self resultOf: 'Go {#link to=$where @x}home{/link}.{#br /}' with: { ('where' -> 'http://example.org') }.
	self assert: result text equals: 'Go home.'.
	self assertEmpty: result errors.
	part := result parts second.
	self assert: part isMarkup.
	self assert: part kind equals: #open.
	self assert: part name equals: 'link'.
	self assert: part options equals: { ('to' -> 'http://example.org') } asDictionary.
	self
		assert: (result parts select: [ :each | each isMarkup ] thenCollect: [ :each | each kind ]) asArray
		equals: #( #open #close #standalone )
]

{ #category : 'tests' }
MFMessageFormatTest >> testMessageAsTree [

	| tree |
	tree := MFParser parse: 'Hello {$name}!'.
	self
		assert: ((MessageFormat locale: 'en' message: tree)
				 isolatesDirections: false;
				 format: { ('name' -> 'Ada') })
		equals: 'Hello Ada!'
]

{ #category : 'tests' }
MFMessageFormatTest >> testMissingValue [

	self
		assert: 'Hello {$name}!'
		with: #(  )
		writes: 'Hello {$name}!'
		errors: #( 'unresolved-variable' ).
	self
		assert: '.local $x = {$name} {{Hello {$x}!}}'
		with: #(  )
		writes: 'Hello {$x}!'
		errors: #( 'unresolved-variable' )
]

{ #category : 'tests' }
MFMessageFormatTest >> testNamesInAnotherNormalForm [
	"The name of the program is e and an accent of its own; the one of the message is one character."

	self assert: '{$é}' with: { ('e' , (Character codePoint: 16r301) asString -> 'yes') } writes: 'yes'
]

{ #category : 'tests' }
MFMessageFormatTest >> testObjectIsNotPrinted [

	self
		assert: 'It is {$it}.'
		with: { ('it' -> Object new) }
		writes: 'It is {$it}.'
		errors: #( 'bad-operand' ).
	self
		assert: 'It is {$it}.'
		with: { ('it' -> nil) }
		writes: 'It is {$it}.'
		errors: #( 'bad-operand' )
]

{ #category : 'tests' }
MFMessageFormatTest >> testObjectWithReaders [

	| message |
	message := self message: '{$numerator} over {$below}, {$printString}'.
	self
		assert: (message format: 3 / 4 reading: {
					 #numerator.
					 ('below' -> #denominator) })
		equals: '3 over 4, {$printString}'.
	self assert: ((self message: '{$sum}') format: 3 @ 4 reading: { ('sum' -> [ :point | point x + point y ]) }) equals: '7'
]

{ #category : 'tests' }
MFMessageFormatTest >> testPartsOfNumber [

	| part |
	part := (self resultOf: '{-12.5 :number u:id=total}' with: #(  )) parts first.
	self assert: part type equals: #number.
	self assert: part id equals: 'total'.
	self assert: part locale equals: 'en'.
	self assert: (part parts collect: [ :each | each type -> each text ]) equals: {
			(#minusSign -> '-').
			(#integer -> '12').
			(#decimal -> '.').
			(#fraction -> '5') }
]

{ #category : 'tests' }
MFMessageFormatTest >> testUnusedDeclarationIsNotEvaluated [

	| count |
	count := 0.
	functions at: 'my:count' put: [ :value | count := count + 1 ].
	self assert: '.local $x = {:my:count} {{Hello}}' writes: 'Hello'.
	self assert: count equals: 0.
	self assert: '.local $x = {:my:count} {{{$x}{$x}}}' writes: '11'.
	self assert: count equals: 1
]

{ #category : 'tests' }
MFMessageFormatTest >> testValuesFromDictionaryOrAssociations [

	self assert: '{$a}' with: { ('a' -> 'x') } writes: 'x'.
	self assert: '{$a}' with: { ('a' -> 'x') } asDictionary writes: 'x'.
	self assert: '{$a}' with: { (#a -> 'x') } asDictionary writes: 'x'
]

{ #category : 'tests' }
MFMessageFormatTest >> testValuesOfTheProgram [

	| values |
	values := {
		          ('text' -> 'a').
		          ('symbol' -> #b).
		          ('character' -> $c).
		          ('styled' -> 'd' asText).
		          ('boolean' -> true).
		          ('number' -> 1234.5).
		          ('fraction' -> (1 / 3)) }.
	self
		assert: '{$text}{$symbol}{$character}{$styled} {$boolean} {$number} {$fraction}'
		with: values
		writes: 'abcd true 1,234.5 0.333'
]

{ #category : 'tests' }
MFMessageFormatTest >> testVariants [

	#( 0 'No messages.' 1 'One message.' 2 '2 messages.' 1200 '1,200 messages.' ) pairsDo: [ :count :text |
			self
				assert: '.input {$count :number} .match $count 0 {{No messages.}} one {{One message.}} * {{{$count} messages.}}'
				with: { ('count' -> count) }
				writes: text ]
]

{ #category : 'tests' }
MFMessageFormatTest >> testWrongSource [

	| message errors |
	self should: [ self message: 'Hello {$name' ] raise: MFSyntaxError.
	errors := OrderedCollection new.
	message := MessageFormat locale: 'en' source: 'Hello {$name' onError: [ :error | errors add: error ].
	self assert: errors size equals: 1.
	self deny: message isValid.
	self assert: message format equals: '{�}'.
	self assert: (message resultFor: #(  )) errors asArray equals: errors asArray.
	message fallbackText: 'greeting'.
	self assert: message format equals: '{greeting}'
]
