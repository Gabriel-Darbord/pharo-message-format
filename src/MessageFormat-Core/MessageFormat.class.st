"
I am a message in one language. I am given values and write the text as the language does. My source is in the syntax of Unicode MessageFormat 2.

```
| message |
message := MessageFormat locale: 'en' source: '.input {$count :number}
.match $count
0   {{You have no new messages.}}
one {{You have {$count} new message.}}
*   {{You have {$count} new messages.}}'.
message format: { 'count' -> 1200 } asDictionary
"""""">>> 'You have 1,200 new messages.'""""""
```

A source with a mistake signals an error that shows the place. `locale:source:onError:` gives the errors to a block instead, and answers a message that writes `{�}`. A mistake with a value never stops the program: the message writes `{$name}` in its place, and `format:onError:` and `resultFor:` tell what was wrong.

The values come from a dictionary, or from an object with `format:reading:`.

Languages must be loaded first: `MFLocaleData current load: 'fr'`.
"
Class {
	#name : 'MessageFormat',
	#superclass : 'Object',
	#instVars : [
		'message',
		'source',
		'context',
		'fallbackText',
		'errors',
		'declarations'
	],
	#category : 'MessageFormat-Core-Formatting',
	#package : 'MessageFormat-Core',
	#tag : 'Formatting'
}

{ #category : 'instance creation' }
MessageFormat class >> locale: aNameOrLocale message: aMessage [
	"A message that a program made as a tree of nodes."

	| instance |
	instance := self new.
	instance
		setLocale: aNameOrLocale;
		setMessage: aMessage.
	instance errors ifNotEmpty: [ :errors | errors first signal ].
	^ instance
]

{ #category : 'instance creation' }
MessageFormat class >> locale: aNameOrLocale source: aString [
	"Signal the first error of the source: a MFSyntaxError or a MFDataModelError."

	^ self locale: aNameOrLocale source: aString onError: [ :error | error signal ]
]

{ #category : 'instance creation' }
MessageFormat class >> locale: aNameOrLocale source: aString onError: aBlock [
	"Give each error of the source to the block. A message with errors writes only its fallback text."

	| instance |
	instance := self new.
	instance
		setLocale: aNameOrLocale;
		readSource: aString.
	instance errors do: [ :each | aBlock cull: each ].
	^ instance
]

{ #category : 'accessing' }
MessageFormat >> context [

	^ context
]

{ #category : 'accessing' }
MessageFormat >> direction: aSymbol [
	"Say that the message is written in another direction than its language, #ltr or #rtl."

	context direction: aSymbol
]

{ #category : 'accessing' }
MessageFormat >> errors [
	"The errors of the source. Empty for a message that can be formatted."

	^ errors
]

{ #category : 'accessing' }
MessageFormat >> fallbackText: aString [
	"What a message with a wrong source writes, in braces."

	fallbackText := aString
]

{ #category : 'formatting' }
MessageFormat >> format [
	"The text of a message without values."

	^ self format: Dictionary new
]

{ #category : 'formatting' }
MessageFormat >> format: values [
	"The text. The values are a dictionary, or associations in an array. To learn what was wrong, use `format:onError:` or `resultFor:`."

	^ (self resultFor: values) text
]

{ #category : 'formatting' }
MessageFormat >> format: values onError: aBlock [
	"The text. The block is given each error."

	| result |
	result := self resultFor: values.
	result errors do: [ :each | aBlock cull: each ].
	^ result text
]

{ #category : 'formatting' }
MessageFormat >> format: anObject reading: aCollection [
	"The text with values of an object. The collection lists what the message can read: selectors, or the name of a variable with a selector or block. See MFObjectInput."

	^ self format: (MFObjectInput on: anObject reading: aCollection)
]

{ #category : 'accessing' }
MessageFormat >> functions [

	^ context functions
]

{ #category : 'accessing' }
MessageFormat >> functions: aFunctionRegistry [

	context functions: aFunctionRegistry
]

{ #category : 'converting' }
MessageFormat >> inLanguage: aNameOrLocale [
	"The same message with the numbers, dates and plural forms of another language. The words stay as they are."

	^ self copy
		  setLocale: aNameOrLocale;
		  yourself
]

{ #category : 'initialization' }
MessageFormat >> initialize [

	super initialize.
	context := MFContext new.
	errors := #(  ).
	fallbackText := (Character codePoint: 16rFFFD) asString
]

{ #category : 'testing' }
MessageFormat >> isValid [
	"Whether my source has no error."

	^ errors isEmpty
]

{ #category : 'accessing' }
MessageFormat >> isolatesDirections: aBoolean [
	"Whether marks of the writing direction stand around values, true at first. Say false only when the text goes to a place that handles the directions itself."

	context isolatesDirections: aBoolean
]

{ #category : 'accessing' }
MessageFormat >> locale [

	^ context locale
]

{ #category : 'accessing' }
MessageFormat >> message [
	"The tree of my source, a MFMessage, or nil when the source is wrong."

	^ message
]

{ #category : 'copying' }
MessageFormat >> postCopy [

	super postCopy.
	context := context copy
]

{ #category : 'printing' }
MessageFormat >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: context locale name;
		space;
		print: source;
		nextPut: $)
]

{ #category : 'initialization' }
MessageFormat >> readSource: aString [
	"Keep all errors. A syntax error stops the reading, so it stands alone."

	source := aString.
	[ message := MFParser parse: aString ]
		on: MFSyntaxError
		do: [ :error | ^ errors := { error } ].
	self validate
]

{ #category : 'formatting' }
MessageFormat >> resultFor: values [
	"The text with its parts and errors."

	| formatting |
	self isValid ifFalse: [ ^ MFResult parts: { (MFPart fallback: fallbackText) } errors: errors ].
	formatting := MFFormatting new
		              setContext: context
		              source: source
		              declarations: declarations
		              input: values asMessageInput;
		              yourself.
	formatting visit: message.
	^ MFResult parts: formatting parts errors: formatting errors
]

{ #category : 'initialization' }
MessageFormat >> setLocale: aNameOrLocale [

	context locale: (aNameOrLocale isString
			 ifTrue: [ MFLocale named: aNameOrLocale ]
			 ifFalse: [ aNameOrLocale ])
]

{ #category : 'initialization' }
MessageFormat >> setMessage: aMessage [

	message := aMessage.
	self validate
]

{ #category : 'accessing' }
MessageFormat >> source [
	"The text that I was read from. A message that a program made as a tree is written first."

	^ source ifNil: [ message asMessageSource ]
]

{ #category : 'accessing' }
MessageFormat >> timeZone: aNameOrTimeZone [
	"The time zone that dates are written in: a name such as `Europe/Paris`, a Duration as the offset from UTC, or a MFTimeZone. Without one a date is written in its own zone. Signal MFMissingData when there is no such zone."

	context timeZone: aNameOrTimeZone asMessageTimeZone
]

{ #category : 'initialization' }
MessageFormat >> validate [

	errors := message validationErrorsIn: source.
	errors ifNotEmpty: [
			message := nil.
			^ self ].
	declarations := Dictionary new.
	message declarations do: [ :each | declarations at: each variable name put: each ]
]
