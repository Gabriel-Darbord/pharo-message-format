"
I make the interchange data model of the standard from a message: dictionaries, arrays and strings, ready for STONJSON.

```
(MFParser parse: '{$n}') asDataModel at: 'type'
"">>> 'message'""
```
"
Class {
	#name : 'MFDataModelWriter',
	#superclass : 'MFNodeVisitor',
	#category : 'MessageFormat-Core-Visitors',
	#package : 'MessageFormat-Core',
	#tag : 'Visitors'
}

{ #category : 'private' }
MFDataModelWriter >> collect: aCollection [

	^ aCollection collect: [ :each | self visit: each ] as: Array
]

{ #category : 'private' }
MFDataModelWriter >> declaration: aDeclaration type: aString [

	^ OrderedDictionary new
		  at: 'type' put: aString;
		  at: 'name' put: aDeclaration variable name;
		  at: 'value' put: (self visit: aDeclaration expression);
		  yourself
]

{ #category : 'visiting' }
MFDataModelWriter >> visitAttribute: anAttribute [
	"The standard writes `true` for an attribute without a value."

	^ anAttribute value
		  ifNil: [ true ]
		  ifNotNil: [ :value | self visit: value ]
]

{ #category : 'visiting' }
MFDataModelWriter >> visitCatchallKey: aKey [

	^ OrderedDictionary new
		  at: 'type' put: '*';
		  yourself
]

{ #category : 'visiting' }
MFDataModelWriter >> visitExpression: anExpression [

	| model |
	model := OrderedDictionary new.
	model at: 'type' put: 'expression'.
	anExpression operand ifNotNil: [ :operand |
		model at: 'arg' put: (self visit: operand) ].
	anExpression function ifNotNil: [ :function |
		model at: 'function' put: (self visit: function) ].
	self write: anExpression attributes at: 'attributes' in: model.
	^ model
]

{ #category : 'visiting' }
MFDataModelWriter >> visitFunctionReference: aFunctionReference [

	| model |
	model := OrderedDictionary new.
	model
		at: 'type' put: 'function';
		at: 'name' put: aFunctionReference name.
	self write: aFunctionReference options at: 'options' in: model.
	^ model
]

{ #category : 'visiting' }
MFDataModelWriter >> visitInputDeclaration: aDeclaration [

	^ self declaration: aDeclaration type: 'input'
]

{ #category : 'visiting' }
MFDataModelWriter >> visitLiteral: aLiteral [

	^ OrderedDictionary new
		  at: 'type' put: 'literal';
		  at: 'value' put: aLiteral value;
		  yourself
]

{ #category : 'visiting' }
MFDataModelWriter >> visitLocalDeclaration: aDeclaration [

	^ self declaration: aDeclaration type: 'local'
]

{ #category : 'visiting' }
MFDataModelWriter >> visitMarkup: aMarkup [

	| model |
	model := OrderedDictionary new.
	model
		at: 'type' put: 'markup';
		at: 'kind' put: aMarkup kind asString;
		at: 'name' put: aMarkup name.
	self write: aMarkup options at: 'options' in: model.
	self write: aMarkup attributes at: 'attributes' in: model.
	^ model
]

{ #category : 'visiting' }
MFDataModelWriter >> visitPattern: aPattern [

	^ self collect: aPattern parts
]

{ #category : 'visiting' }
MFDataModelWriter >> visitPatternMessage: aMessage [

	^ OrderedDictionary new
		  at: 'type' put: 'message';
		  at: 'declarations' put: (self collect: aMessage declarations);
		  at: 'pattern' put: (self visit: aMessage pattern);
		  yourself
]

{ #category : 'visiting' }
MFDataModelWriter >> visitSelectMessage: aMessage [

	^ OrderedDictionary new
		  at: 'type' put: 'select';
		  at: 'declarations' put: (self collect: aMessage declarations);
		  at: 'selectors' put: (self collect: aMessage selectors);
		  at: 'variants' put: (self collect: aMessage variants);
		  yourself
]

{ #category : 'visiting' }
MFDataModelWriter >> visitText: aText [

	^ aText value
]

{ #category : 'visiting' }
MFDataModelWriter >> visitVariable: aVariable [

	^ OrderedDictionary new
		  at: 'type' put: 'variable';
		  at: 'name' put: aVariable name;
		  yourself
]

{ #category : 'visiting' }
MFDataModelWriter >> visitVariant: aVariant [

	^ OrderedDictionary new
		  at: 'keys' put: (self collect: aVariant keys);
		  at: 'value' put: (self visit: aVariant pattern);
		  yourself
]

{ #category : 'private' }
MFDataModelWriter >> write: aCollection at: aKey in: aDictionary [
	"Options and attributes are left out when there are none, as the standard allows."

	| model |
	aCollection ifEmpty: [ ^ self ].
	model := OrderedDictionary new.
	aCollection do: [ :each | model at: each name put: (self visit: each) ].
	aDictionary at: aKey put: model
]
