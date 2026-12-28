"
I find the data model errors of the standard in a message that was read: variables declared twice, variants with the wrong number of keys, and so on. I find all of them, not only the first.

```
(MFParser parse: '{$n :number style=a style=b}') validationErrors size
"">>> 1""
```
"
Class {
	#name : 'MFValidator',
	#superclass : 'Object',
	#instVars : [
		'message',
		'source',
		'errors'
	],
	#category : 'MessageFormat-Core-Parsing',
	#package : 'MessageFormat-Core',
	#tag : 'Parsing'
}

{ #category : 'validating' }
MFValidator >> add: anErrorClass at: aNode reason: aString [

	errors add: (anErrorClass reason: aString at: aNode in: source)
]

{ #category : 'validating' }
MFValidator >> checkDeclarations [
	"A name can be declared once, and before anything reads it."

	| used |
	used := Set new.
	message declarations do: [ :each | | name references |
		name := each variable name.
		references := each namesReadBeforeBinding.
		((used includes: name) or: [ references includes: name ]) ifTrue: [
			self
				add: MFDuplicateDeclaration
				at: each variable
				reason: ('${1} is already declared or used before this declaration' format: { name }) ].
		used
			add: name;
			addAll: references ]
]

{ #category : 'validating' }
MFValidator >> checkOptionNames [

	(MFOptionListCollector on: message) optionLists do: [ :options | | names |
		names := Set new.
		options do: [ :each |
			(names includes: each name) ifTrue: [
				self
					add: MFDuplicateOptionName
					at: each
					reason: ('The option {1} is written twice' format: { each name }) ].
			names add: each name ] ]
]

{ #category : 'validating' }
MFValidator >> checkSelectors [

	| annotated |
	annotated := Set new.
	message declarations do: [ :each | | operand |
		operand := each expression operand.
		(each expression function isNotNil or: [
			 operand isNotNil and: [
				 operand isVariable and: [ annotated includes: operand name ] ] ])
			ifTrue: [ annotated add: each variable name ] ].
	message selectors do: [ :each |
		(annotated includes: each name) ifFalse: [
			self
				add: MFMissingSelectorAnnotation
				at: each
				reason: ('No declaration gives ${1} a function that can choose a variant' format: { each name }) ] ]
]

{ #category : 'validating' }
MFValidator >> checkVariants [

	| known |
	known := Set new.
	message variants do: [ :each |
			| keys |
			each keys size = message selectors size ifFalse: [
					self add: MFVariantKeyMismatch at: each reason: (String streamContents: [ :stream |
								 stream
									 nextPutAll: 'The number of keys is ';
									 print: each keys size;
									 nextPutAll: ', the number of selectors is ';
									 print: message selectors size ]) ].
			keys := each keys
				        collect: [ :key |
						        key isCatchall
							        ifTrue: [ nil ]
							        ifFalse: [ UnicodeNormalizationForm nfc normalize: key value ] ]
				        as: Array.
			(known includes: keys) ifTrue: [ self add: MFDuplicateVariant at: each reason: 'Another variant has the same keys' ].
			known add: keys ].
	(message variants anySatisfy: [ :each | each isCatchall ]) ifFalse: [
			self
				add: MFMissingFallbackVariant
				at: (message variants ifEmpty: [ message ] ifNotEmpty: [ :all | all last ])
				reason: 'One variant must have * for each selector' ]
]

{ #category : 'validating' }
MFValidator >> errorsOf: aMessage in: aString [

	message := aMessage.
	source := aString.
	errors := OrderedCollection new.
	self
		checkDeclarations;
		checkOptionNames.
	message hasSelectors ifTrue: [
		self
			checkSelectors;
			checkVariants ].
	^ errors sort: [ :a :b | (a start ifNil: [ 0 ]) <= (b start ifNil: [ 0 ]) ]
]
