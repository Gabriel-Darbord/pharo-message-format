"
I read the source of a message and answer a MFMessage. My methods follow the rules of `message.abnf` of LDML 48.2, one for each rule that needs a decision.

I stop at the first mistake with a MFSyntaxError, which knows its place. I do not look for the mistakes between the parts of a message, such as two equal variants: `MFMessage>>validationErrors` does.

```
(MFParser parse: 'Hello {$name}!') pattern parts size
"">>> 3""
```
"
Class {
	#name : 'MFParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position'
	],
	#category : 'MessageFormat-Core-Parsing',
	#package : 'MessageFormat-Core',
	#tag : 'Parsing'
}

{ #category : 'testing' }
MFParser class >> isDirectionMark: aCharacter [
	"The rule `bidi`: marks that show a source with several writing directions well, and mean nothing."

	| code |
	code := aCharacter asInteger.
	^ code = 16r61C or: [ (code between: 16r200E and: 16r200F) or: [ code between: 16r2066 and: 16r2069 ] ]
]

{ #category : 'testing' }
MFParser class >> isIdentifier: aString [
	"Whether a text can be the name of a function, an option or a markup: a name, or two with a colon between them."

	| parts |
	parts := aString splitOn: $:.
	^ parts size <= 2 and: [ parts allSatisfy: [ :each | self isName: each ] ]
]

{ #category : 'testing' }
MFParser class >> isName: aString [

	^ aString isNotEmpty and: [ (self isNameStart: aString first) and: [ self isUnquotedLiteral: aString ] ]
]

{ #category : 'testing' }
MFParser class >> isNameCharacter: aCharacter [
	"The rule `name-char`."

	^ (self isNameStart: aCharacter) or: [ '0123456789-.' includes: aCharacter ]
]

{ #category : 'testing' }
MFParser class >> isNameStart: aCharacter [
	"The rule `name-start`: most of Unicode, without spaces, controls, marks of direction, punctuation of the grammar and code points that are no character."

	| code |
	code := aCharacter asInteger.
	code < 128 ifTrue: [ ^ aCharacter isLetter or: [ aCharacter = $_ or: [ aCharacter = $+ ] ] ].
	code > 16rFFFF ifTrue: [ ^ (code bitAnd: 16rFFFE) ~= 16rFFFE ].
	^ self nameRanges anySatisfy: [ :range | code between: range first and: range last ]
]

{ #category : 'testing' }
MFParser class >> isUnquotedLiteral: aString [
	"Whether a value can be written without bars."

	^ aString isNotEmpty and: [ aString allSatisfy: [ :each | self isNameCharacter: each ] ]
]

{ #category : 'testing' }
MFParser class >> isWhitespace: aCharacter [
	"The rule `ws`."

	^ #( 32 9 13 10 16r3000 ) includes: aCharacter asInteger
]

{ #category : 'private' }
MFParser class >> nameRanges [

	^ #( #( 16rA1 16r61B ) #( 16r61D 16r167F ) #( 16r1681 16r1FFF ) #( 16r200B 16r200D ) #( 16r2010 16r2027 ) #( 16r2030 16r205E )
	     #( 16r2060 16r2065 ) #( 16r206A 16r2FFF ) #( 16r3001 16rD7FF ) #( 16rE000 16rFDCF ) #( 16rFDF0 16rFFFD ) )
]

{ #category : 'parsing' }
MFParser class >> parse: aString [
	"Answer the message, or signal MFSyntaxError at the first mistake."

	^ self new parse: aString
]

{ #category : 'reading' }
MFParser >> atEnd [

	^ position > source size
]

{ #category : 'reading' }
MFParser >> expect: aCharacter [

	self peek = aCharacter ifFalse: [ self fail: 'Expected ' , aCharacter asString ].
	self skip: 1
]

{ #category : 'errors' }
MFParser >> fail: aString [
	"Something is wrong at the next character."

	self fail: aString from: position to: (position min: source size)
]

{ #category : 'errors' }
MFParser >> fail: aString from: aStart to: aStop [

	(MFSyntaxError reason: aString)
		source: source start: aStart stop: aStop;
		signal
]

{ #category : 'reading' }
MFParser >> looksAt: aString [

	^ position + aString size - 1 <= source size and: [
		  (1 to: aString size) allSatisfy: [ :index | (source at: position + index - 1) = (aString at: index) ] ]
]

{ #category : 'parsing' }
MFParser >> parse: aString [

	| message |
	source := aString.
	position := 1.
	self skipSpace.
	message := (self peek = $. or: [ self looksAt: '{{' ])
		           ifTrue: [ self parseComplexMessage ]
		           ifFalse: [ self parseSimpleMessage ].
	^ message
		  from: 1 to: source size;
		  yourself
]

{ #category : 'parsing - placeholders' }
MFParser >> parseAttribute [

	| start name value afterName |
	start := position.
	self skip: 1.
	name := self parseIdentifier.
	afterName := position.
	self skipSpace.
	self peek = $=
		ifTrue: [
				self
					skip: 1;
					skipSpace.
				value := self parseLiteral: 'Expected the value of the attribute' ]
		ifFalse: [ position := afterName ].
	^ (self place: MFAttribute new from: start)
		  name: name;
		  value: value;
		  yourself
]

{ #category : 'parsing - placeholders' }
MFParser >> parseAttributes [
	"Read the attributes and the space after them."

	^ Array streamContents: [ :stream |
			  | hasSpace |
			  [
				  hasSpace := self skipSpace.
				  self peek = $@ ] whileTrue: [
					  hasSpace ifFalse: [ self fail: 'Expected a space before the attribute' ].
					  stream nextPut: self parseAttribute ] ]
]

{ #category : 'parsing - messages' }
MFParser >> parseComplexMessage [

	| declarations message |
	declarations := self parseDeclarations.
	message := (self looksAt: '.match')
		           ifTrue: [ self parseMatcher ]
		           ifFalse: [ self parseQuotedMessage ].
	self skipSpace.
	self atEnd ifFalse: [ self fail: 'Nothing can follow the pattern of the message' ].
	^ message
		  declarations: declarations;
		  yourself
]

{ #category : 'parsing - messages' }
MFParser >> parseDeclaration [
	"Answer a declaration, or nil when none starts here."

	(self looksAt: '.input') ifTrue: [ ^ self parseInputDeclaration ].
	(self looksAt: '.local') ifTrue: [ ^ self parseLocalDeclaration ].
	^ nil
]

{ #category : 'parsing - messages' }
MFParser >> parseDeclarations [

	^ Array streamContents: [ :stream |
			  | declaration |
			  [
				  self skipSpace.
				  (declaration := self parseDeclaration) isNotNil ] whileTrue: [ stream nextPut: declaration ] ]
]

{ #category : 'parsing - patterns' }
MFParser >> parseEscapedUntil: endCharacters [
	"Read characters up to one of endCharacters or the end, without the backslashes."

	^ String streamContents: [ :stream |
			  | character |
			  [ (character := self peek) isNil or: [ endCharacters includes: character ] ] whileFalse: [
					  character = $\ ifTrue: [
							  self skip: 1.
							  character := self peek.
							  (character isNotNil and: [ '\{|}' includes: character ]) ifFalse: [
								  self fail: 'After a \ only \ { | and } can stand' from: position - 1 to: position - 1 ] ].
					  character asInteger = 0 ifTrue: [ self fail: 'The character with the code 0 is not allowed' ].
					  stream nextPut: character.
					  self skip: 1 ] ]
]

{ #category : 'parsing - placeholders' }
MFParser >> parseExpression [

	| start operand function attributes afterOperand hasSpace |
	start := position.
	self
		skip: 1;
		skipSpace.
	hasSpace := true.
	self peek = $: ifFalse: [
			operand := self parseOperand.
			afterOperand := position.
			hasSpace := self skipSpace ].
	self peek = $:
		ifTrue: [
				hasSpace ifFalse: [ self fail: 'Expected a space before the function' ].
				function := self parseFunction ]
		ifFalse: [ position := afterOperand ].
	attributes := self parseAttributes.
	self expect: $}.
	^ (self place: MFExpression new from: start)
		  operand: operand;
		  function: function;
		  attributes: attributes;
		  yourself
]

{ #category : 'parsing - placeholders' }
MFParser >> parseFunction [

	| start name options |
	start := position.
	self skip: 1.
	name := self parseIdentifier.
	options := self parseOptions.
	^ (self place: MFFunctionReference new from: start)
		  name: name;
		  options: options;
		  yourself
]

{ #category : 'parsing - names' }
MFParser >> parseIdentifier [
	"A name, or a namespace and a name with a colon between them."

	| first |
	first := self parseName.
	self peek = $: ifFalse: [ ^ first ].
	self skip: 1.
	^ (':' join: { first. self parseName })
]

{ #category : 'parsing - messages' }
MFParser >> parseInputDeclaration [

	| start expression |
	start := position.
	self
		skip: 6;
		skipSpace.
	self peek = ${ ifFalse: [ self fail: 'Expected { and a variable after .input' ].
	expression := self parseExpression.
	(expression operand isNotNil and: [ expression operand isVariable ]) ifFalse: [
		self fail: 'The placeholder of .input must start with a variable' from: expression start to: expression stop ].
	^ (self place: MFInputDeclaration new from: start)
		  variable: expression operand;
		  expression: expression;
		  yourself
]

{ #category : 'parsing - messages' }
MFParser >> parseKey [

	| start |
	self peek = $* ifFalse: [ ^ self parseLiteral: 'Expected a key: a literal or *' ].
	start := position.
	self skip: 1.
	^ self place: MFCatchallKey new from: start
]

{ #category : 'parsing - messages' }
MFParser >> parseKeys [

	^ Array streamContents: [ :stream |
			  | hasSpace |
			  [
				  stream nextPut: self parseKey.
				  hasSpace := self skipSpace.
				  self peek = ${ ] whileFalse: [
					  self atEnd ifTrue: [ self fail: 'Expected {{ and the pattern of the variant' ].
					  hasSpace ifFalse: [ self fail: 'Expected a space between two keys' ] ] ]
]

{ #category : 'parsing - names' }
MFParser >> parseLiteral: anExpectation [

	| start value |
	start := position.
	value := self peek = $|
		         ifTrue: [ self parseQuotedLiteral ]
		         ifFalse: [
				         self skipNameCharacters.
				         position = start ifTrue: [ self fail: anExpectation ].
				         source copyFrom: start to: position - 1 ].
	^ (self place: MFLiteral new from: start)
		  value: value;
		  yourself
]

{ #category : 'parsing - messages' }
MFParser >> parseLocalDeclaration [

	| start variable expression |
	start := position.
	self
		skip: 6;
		requireSpace: 'Expected a space after .local'.
	self peek = $$ ifFalse: [ self fail: 'Expected a variable after .local' ].
	variable := self parseVariable.
	self
		skipSpace;
		expect: $=;
		skipSpace.
	self peek = ${ ifFalse: [ self fail: 'Expected { and the value of the variable' ].
	expression := self parseExpression.
	^ (self place: MFLocalDeclaration new from: start)
		  variable: variable;
		  expression: expression;
		  yourself
]

{ #category : 'parsing - placeholders' }
MFParser >> parseMarkupFrom: aStart [

	| kind name options attributes |
	kind := self peek = $/
		        ifTrue: [ #close ]
		        ifFalse: [ #open ].
	self skip: 1.
	name := self parseIdentifier.
	options := self parseOptions.
	attributes := self parseAttributes.
	(kind = #open and: [ self peek = $/ ]) ifTrue: [
			kind := #standalone.
			self skip: 1 ].
	self expect: $}.
	^ (self place: MFMarkup new from: aStart)
		  kind: kind;
		  name: name;
		  options: options;
		  attributes: attributes;
		  yourself
]

{ #category : 'parsing - messages' }
MFParser >> parseMatcher [

	| selectors variants |
	self skip: 6.
	self requireSpace: 'Expected a space after .match'.
	self peek = $$ ifFalse: [ self fail: 'Expected a variable after .match' ].
	selectors := Array streamContents: [ :stream |
			             [ self peek = $$ ] whileTrue: [
					             stream nextPut: self parseVariable.
					             self requireSpace: 'Expected a space after the variable' ] ].
	variants := Array streamContents: [ :stream |
			            [
				            stream nextPut: self parseVariant.
				            self skipSpace.
				            self atEnd ] whileFalse ].
	^ MFSelectMessage new
		  selectors: selectors;
		  variants: variants;
		  yourself
]

{ #category : 'parsing - names' }
MFParser >> parseName [
	"A name can have one mark of direction on each side, which is not a part of it."

	| start name |
	self skipDirectionMark.
	start := position.
	(self peek isNotNil and: [ self class isNameStart: self peek ]) ifFalse: [ self fail: 'Expected a name' ].
	self skipNameCharacters.
	name := UnicodeNormalizationForm nfc normalize: (source copyFrom: start to: position - 1).
	self skipDirectionMark.
	^ name
]

{ #category : 'parsing - placeholders' }
MFParser >> parseOperand [

	^ self peek = $$
		  ifTrue: [ self parseVariable ]
		  ifFalse: [ self parseLiteral: 'Expected a variable, a literal, a function or a markup' ]
]

{ #category : 'parsing - placeholders' }
MFParser >> parseOption [

	| start name value |
	start := position.
	name := self parseIdentifier.
	self
		skipSpace;
		expect: $=;
		skipSpace.
	value := self peek = $$
		         ifTrue: [ self parseVariable ]
		         ifFalse: [ self parseLiteral: 'Expected the value of the option' ].
	^ (self place: MFOption new from: start)
		  name: name;
		  value: value;
		  yourself
]

{ #category : 'parsing - placeholders' }
MFParser >> parseOptions [
	"Read options as long as names follow. The space after the last one stays unread, for the attributes."

	^ Array streamContents: [ :stream |
			  | before hasSpace |
			  [
				  before := position.
				  hasSpace := self skipSpace.
				  self atEnd or: [ '@/}' includes: self peek ] ] whileFalse: [
					  hasSpace ifFalse: [ self fail: 'Expected a space or }' ].
					  stream nextPut: self parseOption ].
			  position := before ]
]

{ #category : 'parsing - patterns' }
MFParser >> parsePattern [
	"Read texts and placeholders, up to a } or the end."

	| start parts |
	start := position.
	parts := Array streamContents: [ :stream |
			         [ self atEnd or: [ self peek = $} ] ] whileFalse: [
					         stream nextPut: (self peek = ${
							          ifTrue: [ self parsePlaceholder ]
							          ifFalse: [ self parseText ]) ] ].
	^ (self place: MFPattern new from: start)
		  parts: parts;
		  yourself
]

{ #category : 'parsing - placeholders' }
MFParser >> parsePlaceholder [

	| start |
	start := position.
	self
		skip: 1;
		skipSpace.
	(self peek = $# or: [ self peek = $/ ]) ifTrue: [ ^ self parseMarkupFrom: start ].
	position := start.
	^ self parseExpression
]

{ #category : 'parsing - names' }
MFParser >> parseQuotedLiteral [

	| start value |
	start := position.
	self skip: 1.
	value := self parseEscapedUntil: '|'.
	self atEnd ifTrue: [ self fail: 'Expected | at the end of this literal' from: start to: position - 1 ].
	self skip: 1.
	^ value
]

{ #category : 'parsing - messages' }
MFParser >> parseQuotedMessage [

	(self looksAt: '{{') ifFalse: [
			self fail: (self peek = $.
					 ifTrue: [ 'Only .input, .local and .match can stand here' ]
					 ifFalse: [ 'Expected {{ and the pattern of the message' ]) ].
	^ MFPatternMessage new
		  pattern: self parseQuotedPattern;
		  yourself
]

{ #category : 'parsing - patterns' }
MFParser >> parseQuotedPattern [

	| pattern |
	self skip: 2.
	pattern := self parsePattern.
	(self looksAt: '}}') ifFalse: [
			self fail: (self atEnd
					 ifTrue: [ 'Expected }} at the end of the pattern' ]
					 ifFalse: [ 'A } needs a \ before it to be a part of the text' ]) ].
	self skip: 2.
	^ pattern
]

{ #category : 'parsing - messages' }
MFParser >> parseSimpleMessage [
	"The whole source is the pattern, with the spaces around it."

	| pattern |
	position := 1.
	pattern := self parsePattern.
	self atEnd ifFalse: [ self fail: 'A } needs a \ before it to be a part of the text' ].
	^ MFPatternMessage new
		  pattern: pattern;
		  yourself
]

{ #category : 'parsing - patterns' }
MFParser >> parseText [

	| start value |
	start := position.
	value := self parseEscapedUntil: '{}'.
	^ (self place: MFText new from: start)
		  value: value;
		  yourself
]

{ #category : 'parsing - names' }
MFParser >> parseVariable [

	| start name |
	start := position.
	self skip: 1.
	name := self parseName.
	^ (self place: MFVariable new from: start)
		  name: name;
		  yourself
]

{ #category : 'parsing - messages' }
MFParser >> parseVariant [

	| start keys pattern |
	start := position.
	keys := self parseKeys.
	(self looksAt: '{{') ifFalse: [ self fail: 'The pattern of a variant starts with {{' ].
	pattern := self parseQuotedPattern.
	^ (self place: MFVariant new from: start)
		  keys: keys;
		  pattern: pattern;
		  yourself
]

{ #category : 'reading' }
MFParser >> peek [
	"The next character, or nil at the end."

	^ source at: position ifAbsent: [ nil ]
]

{ #category : 'private' }
MFParser >> place: aNode from: aStart [
	"The node ends before the next character. A subclass can place its nodes in another way."

	^ aNode
		  from: aStart to: position - 1;
		  yourself
]

{ #category : 'reading' }
MFParser >> requireSpace: anExpectation [

	self skipSpace ifFalse: [ self fail: anExpectation ]
]

{ #category : 'reading' }
MFParser >> skip: aNumber [

	position := position + aNumber
]

{ #category : 'reading' }
MFParser >> skipDirectionMark [

	(self atEnd not and: [ self class isDirectionMark: self peek ]) ifTrue: [ self skip: 1 ]
]

{ #category : 'reading' }
MFParser >> skipNameCharacters [

	[ self atEnd not and: [ self class isNameCharacter: self peek ] ] whileTrue: [ self skip: 1 ]
]

{ #category : 'reading' }
MFParser >> skipSpace [
	"Skip spaces and marks of direction. Answer whether there was a space: a mark alone does not separate two parts."

	| hasSpace |
	hasSpace := false.
	[ self atEnd ] whileFalse: [
			(self class isWhitespace: self peek)
				ifTrue: [ hasSpace := true ]
				ifFalse: [ (self class isDirectionMark: self peek) ifFalse: [ ^ hasSpace ] ].
			self skip: 1 ].
	^ hasSpace
]
