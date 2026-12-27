"
I format a message once, for one set of values. I walk through the chosen pattern and collect its parts and errors.

A variable gets its value when it is read the first time. A declaration that nothing reads costs nothing and gives no error, as the standard allows.
"
Class {
	#name : 'MFFormatting',
	#superclass : 'MFNodeVisitor',
	#instVars : [
		'context',
		'source',
		'declarations',
		'input',
		'values',
		'parts',
		'errors'
	],
	#category : 'MessageFormat-Core-Formatting',
	#package : 'MessageFormat-Core',
	#tag : 'Formatting'
}

{ #category : 'private' }
MFFormatting >> addMark: aCharacter [

	parts add: (MFPart type: #bidiIsolation value: aCharacter asString)
]

{ #category : 'options' }
MFFormatting >> addOption: anOption to: aCall [
	"The options of the namespace `u:` are for me and not for the function."

	| value |
	(anOption name beginsWith: 'u:') ifTrue: [ ^ self ].
	value := self visit: anOption value.
	value isFallback ifTrue: [ ^ self reportOption: anOption because: 'the value is missing' ].
	aCall setOption: anOption name value: value isLiteral: anOption value isLiteral
]

{ #category : 'private' }
MFFormatting >> addPart: aPart for: aValue [
	"The marks around the part keep a text of another direction from moving its neighbours."

	(aValue isFallback or: [ aPart locale isNotNil ]) ifFalse: [ aPart locale: context locale name ].
	(context isolationMarkFor: aValue) ifNil: [ parts add: aPart ] ifNotNil: [ :mark |
			self addMark: mark.
			parts add: aPart.
			self addMark: (Character codePoint: 16r2069) ]
]

{ #category : 'resolving' }
MFFormatting >> call: aFunction on: anOperand for: anExpression [

	| call reference |
	reference := anExpression function.
	call := MFFunctionCall new
		        setReference: reference operand: anOperand formatting: self;
		        yourself.
	reference options do: [ :each | self addOption: each to: call ].
	^ [ self decorate: (aFunction resolve: call) from: reference options ]
		  on: Error
		  do: [ :error | self fail: error at: anExpression ]
]

{ #category : 'accessing' }
MFFormatting >> context [

	^ context
]

{ #category : 'options' }
MFFormatting >> decorate: aValue from: options [
	"Apply `u:dir` and `u:id`, which every function has."

	| result |
	result := aValue.
	options do: [ :each |
			each name = 'u:dir' ifTrue: [ result := self direct: result with: each ].
			each name = 'u:id' ifTrue: [ (self idFrom: each) ifNotNil: [ :id | result := result withId: id ] ] ].
	^ result
]

{ #category : 'options' }
MFFormatting >> direct: aValue with: anOption [

	| direction |
	direction := (self visit: anOption value) optionText.
	(#( 'ltr' 'rtl' ) includes: direction) ifTrue: [ ^ aValue withDirection: direction asSymbol ].
	direction = 'auto' ifTrue: [ ^ aValue withDirection: nil ].
	direction = 'inherit' ifFalse: [ self reportOption: anOption because: 'the value must be ltr, rtl, auto or inherit' ].
	^ aValue
]

{ #category : 'accessing' }
MFFormatting >> errors [

	^ errors
]

{ #category : 'errors' }
MFFormatting >> fail: anError at: anExpression [
	"Report the error, and answer what is written in the place of the value."

	self report: anError asMessageError at: anExpression.
	^ MFFallbackValue source: anExpression fallbackSource
]

{ #category : 'resolving' }
MFFormatting >> fail: anError toRead: aVariable [

	self report: anError at: aVariable.
	^ MFFallbackValue source: aVariable fallbackSource
]

{ #category : 'options' }
MFFormatting >> idFrom: anOption [

	| id |
	id := (self visit: anOption value) optionText.
	id ifNil: [ self reportOption: anOption because: 'the value must be a text' ].
	^ id
]

{ #category : 'initialization' }
MFFormatting >> initialize [

	super initialize.
	values := Dictionary new.
	parts := OrderedCollection new.
	errors := OrderedCollection new
]

{ #category : 'private' }
MFFormatting >> normalizedKeyFor: aName [
	"The names in a message are in the normal form C. The ones of the program may not be."

	(aName allSatisfy: [ :each | each asInteger < 128 ]) ifTrue: [ ^ nil ].
	^ input keys detect: [ :each | (UnicodeNormalizationForm nfc normalize: each asString) = aName ] ifNone: [ nil ]
]

{ #category : 'accessing' }
MFFormatting >> parts [

	^ parts
]

{ #category : 'resolving' }
MFFormatting >> readInput: aVariable [
	"The value that the program gives."

	| value |
	value := input at: aVariable name ifAbsent: [
			         | key |
			         key := (self normalizedKeyFor: aVariable name) ifNil: [
				                ^ self
					                  fail: (MFUnresolvedVariable reason: ('There is no value for ${1}' format: { aVariable name }))
					                  toRead: aVariable ].
			         input at: key ifAbsent: [ nil ] ].
	^ [ value asMessageValueIn: context ]
		  on: MFBadOperand
		  do: [ :error | self fail: error toRead: aVariable ]
]

{ #category : 'errors' }
MFFormatting >> report: anError [

	errors add: anError
]

{ #category : 'errors' }
MFFormatting >> report: anError at: aNode [

	anError placeAt: aNode in: source.
	self report: anError
]

{ #category : 'errors' }
MFFormatting >> reportOption: anOption because: aString [

	self
		report: (MFBadOption reason: ('{1}: {2}' format: {
						  anOption name.
						  aString }))
		at: anOption
]

{ #category : 'resolving' }
MFFormatting >> resolve: anExpression operand: aValue [
	"The value of an expression whose operand has the given value, or nil without an operand."

	| name function |
	anExpression function ifNil: [ ^ aValue ].
	name := anExpression function name.
	function := context functions at: name.
	function ifNil: [ ^ self fail: (MFUnknownFunction reason: ('There is no function :{1}' format: { name })) at: anExpression ].
	(aValue isNotNil and: [ aValue isFallback and: [ function acceptsFallback not ] ]) ifTrue: [
		^ self fail: (MFBadOperand reason: 'The value is missing') at: anExpression ].
	^ self call: function on: aValue for: anExpression
]

{ #category : 'initialization' }
MFFormatting >> setContext: aContext source: aString declarations: aDictionary input: anInput [

	context := aContext.
	source := aString.
	declarations := aDictionary.
	input := anInput
]

{ #category : 'resolving' }
MFFormatting >> valueOf: anExpression [

	^ self resolve: anExpression operand: (anExpression operand ifNotNil: [ :operand | self visit: operand ])
]

{ #category : 'visiting' }
MFFormatting >> visitExpression: anExpression [

	| value part |
	value := self valueOf: anExpression.
	part := [ value asPart ]
		        on: Error
		        do: [ :error |
				        value := self fail: error at: anExpression.
				        value asPart ].
	"A value can be written more than once, and each error has its own place."
	value problems do: [ :each | self report: each copy at: anExpression ].
	self addPart: part for: value
]

{ #category : 'visiting' }
MFFormatting >> visitInputDeclaration: aDeclaration [

	^ self resolve: aDeclaration expression operand: (self readInput: aDeclaration variable)
]

{ #category : 'visiting' }
MFFormatting >> visitLiteral: aLiteral [

	^ MFStringValue string: aLiteral value
]

{ #category : 'visiting' }
MFFormatting >> visitLocalDeclaration: aDeclaration [

	^ self valueOf: aDeclaration expression
]

{ #category : 'visiting' }
MFFormatting >> visitMarkup: aMarkup [
	"Markup adds nothing to the text. Its direction would have no meaning."

	| part call |
	call := MFFunctionCall new.
	aMarkup options do: [ :each | self addOption: each to: call ].
	part := MFMarkupPart new
		        kind: aMarkup kind;
		        name: aMarkup name;
		        options: (call options collect: [ :each | each unwrap ]);
		        yourself.
	aMarkup options do: [ :each |
			each name = 'u:id' ifTrue: [ part id: (self idFrom: each) ].
			each name = 'u:dir' ifTrue: [ self reportOption: each because: 'markup has no direction' ] ].
	parts add: part
]

{ #category : 'visiting' }
MFFormatting >> visitPatternMessage: aMessage [

	^ self visit: aMessage pattern
]

{ #category : 'visiting' }
MFFormatting >> visitSelectMessage: aMessage [

	| selection |
	selection := MFVariantSelection new
		             setSelectors: (aMessage selectors collect: [ :each | self visitSelector: each ]) formatting: self;
		             yourself.
	^ self visit: (selection bestOf: aMessage variants) pattern
]

{ #category : 'visiting' }
MFFormatting >> visitSelector: aVariable [

	| value |
	value := self visit: aVariable.
	value isSelectable ifFalse: [
		self report: (MFBadSelector reason: ('The value of ${1} cannot choose a variant' format: { aVariable name })) at: aVariable ].
	^ value
]

{ #category : 'visiting' }
MFFormatting >> visitText: aText [

	parts add: (MFPart type: #text value: aText value)
]

{ #category : 'visiting' }
MFFormatting >> visitVariable: aVariable [
	"A missing value takes the name under which it is read."

	^ values at: aVariable name ifAbsentPut: [
			  | value |
			  value := declarations
				           at: aVariable name
				           ifPresent: [ :declaration | self visit: declaration ]
				           ifAbsent: [ self readInput: aVariable ].
			  value isFallback
				  ifTrue: [ value withSource: aVariable fallbackSource ]
				  ifFalse: [ value ] ]
]
