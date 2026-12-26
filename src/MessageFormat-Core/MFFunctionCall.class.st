"
I am one use of a function in a message: the operand, the options, and the language. A function reads me, and cannot reach the message or its other values.

A mistake that leaves a text, such as an option with a wrong value, is reported with `badOption:reason:`, and the function goes on. For a value that the function cannot use it signals MFBadOperand.

```
| functions |
functions := MFFunctionRegistry standard copy.
functions at: 'my:pad' put: [ :value :call | value padLeftTo: (call integerAt: 'size' ifAbsent: [ 5 ]) with: $. ].
(MessageFormat locale: 'en' source: '{$name :my:pad size=6}')
	functions: functions;
	isolatesDirections: false;
	format: { 'name' -> 'Ada' } asDictionary
"">>> '...Ada'""
```
"
Class {
	#name : 'MFFunctionCall',
	#superclass : 'Object',
	#instVars : [
		'operand',
		'options',
		'literalNames',
		'formatting',
		'reference'
	],
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'reporting' }
MFFunctionCall >> badOption: aName reason: aString [
	"Tell that an option has a wrong value. The function goes on without it."

	formatting
		report: (MFBadOption reason: ('{1}: {2}' format: {
						  aName.
						  aString }))
		at: (reference options detect: [ :each | each name = aName ] ifNone: [ reference ])
]

{ #category : 'accessing' }
MFFunctionCall >> context [
	"The language, the time zone and the functions."

	^ formatting context
]

{ #category : 'options' }
MFFunctionCall >> hasOption: aName [

	^ options includesKey: aName
]

{ #category : 'initialization' }
MFFunctionCall >> initialize [

	super initialize.
	options := Dictionary new.
	literalNames := Set new
]

{ #category : 'options' }
MFFunctionCall >> integerAt: aName ifAbsent: aBlock [
	"The value of an option as an integer. A wrong one is reported, and the block gives the value."

	| text |
	(self hasOption: aName) ifFalse: [ ^ aBlock value ].
	text := self textAt: aName ifAbsent: [ '' ].
	^ (MFDecimal readFrom: text)
		  ifNotNil: [ :number |
				  number isInteger
					  ifTrue: [ number asNumber ]
					  ifFalse: [ self wrongInteger: aName ifAbsent: aBlock ] ]
		  ifNil: [ self wrongInteger: aName ifAbsent: aBlock ]
]

{ #category : 'options' }
MFFunctionCall >> isLiteral: aName [
	"Whether the value of the option stands in the message, and does not come from a variable."

	^ literalNames includes: aName
]

{ #category : 'accessing' }
MFFunctionCall >> locale [

	^ self context locale
]

{ #category : 'accessing' }
MFFunctionCall >> name [
	"The name of the function in the message, without the colon."

	^ reference name
]

{ #category : 'accessing' }
MFFunctionCall >> numberOperand [
	"The operand as a MFNumberValue. A text such as `-1.5` is one too."

	operand ifNil: [ ^ MFBadOperand signal: 'The function needs a number' ].
	^ operand asNumberValue
]

{ #category : 'options' }
MFFunctionCall >> numberingSystemIfAbsent: aBlock [
	"The option `pharo:numberingSystem`, which the functions for numbers have. A name that the data does not know is reported."

	| system |
	system := self textAt: 'pharo:numberingSystem' ifAbsent: [ ^ aBlock value ].
	(self locale data digitsOf: system) ifNotNil: [ ^ system ].
	self badOption: 'pharo:numberingSystem' reason: ('`{1}` is not known' format: { system }).
	^ aBlock value
]

{ #category : 'accessing' }
MFFunctionCall >> operand [
	"The MFValue before the function, or nil in `{:my:now}`."

	^ operand
]

{ #category : 'options' }
MFFunctionCall >> options [
	"The options as MFValues, by name. The ones of the namespace `u:` are not here."

	^ options
]

{ #category : 'reporting' }
MFFunctionCall >> report: anError [
	"Tell of a mistake that leaves a text."

	formatting report: anError at: reference
]

{ #category : 'initialization' }
MFFunctionCall >> setOption: aName value: aValue isLiteral: aBoolean [

	options at: aName put: aValue.
	aBoolean ifTrue: [ literalNames add: aName ]
]

{ #category : 'initialization' }
MFFunctionCall >> setReference: aFunctionReference operand: aValue formatting: aFormatting [

	reference := aFunctionReference.
	operand := aValue.
	formatting := aFormatting
]

{ #category : 'options' }
MFFunctionCall >> textAt: aName among: allowed ifAbsent: aBlock [
	"The value of an option that is one of the allowed texts. Another one is reported, and the block gives the value."

	| text |
	text := self textAt: aName ifAbsent: [ ^ aBlock value ].
	(allowed includes: text) ifTrue: [ ^ text ].
	self badOption: aName reason: ('`{1}` is not allowed' format: { text }).
	^ aBlock value
]

{ #category : 'options' }
MFFunctionCall >> textAt: aName ifAbsent: aBlock [
	"The value of an option as a text. An option whose value has no text is reported, and the block gives the value."

	| value |
	value := options at: aName ifAbsent: [ ^ aBlock value ].
	^ value optionText ifNil: [
			  self badOption: aName reason: 'the value is neither a text nor a number'.
			  aBlock value ]
]

{ #category : 'accessing' }
MFFunctionCall >> value [
	"The object before the function, or nil when there is none."

	^ operand ifNotNil: [ operand unwrap ]
]

{ #category : 'options' }
MFFunctionCall >> valueAt: aName ifAbsent: aBlock [
	"The object that an option stands for, of any class."

	^ options at: aName ifPresent: [ :value | value unwrap ] ifAbsent: aBlock
]

{ #category : 'private' }
MFFunctionCall >> wrongInteger: aName ifAbsent: aBlock [

	self badOption: aName reason: 'the value is not an integer'.
	^ aBlock value
]
