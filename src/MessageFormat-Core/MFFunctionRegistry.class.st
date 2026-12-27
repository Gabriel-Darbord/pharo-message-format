"
I keep the functions that messages can use, by name. `standard` has the ones of the standard; it is shared by all messages, so add your functions to a copy.

The name of your function has a namespace before a colon, as the standard asks. The function is a block or a MFFunction. A block is given the value and, if it takes two arguments, the MFFunctionCall. It answers a string, a number, a date or a MFValue.

```
| functions |
functions := MFFunctionRegistry standard copy.
functions at: 'my:shout' put: [ :value | value asUppercase ].
(MessageFormat locale: 'en' source: 'He said {$word :my:shout}.')
	functions: functions;
	isolatesDirections: false;
	format: { 'word' -> 'no' } asDictionary
"">>> 'He said NO.'""
```

A translation chooses the function and the options, and nothing more: only what is in here can run.
"
Class {
	#name : 'MFFunctionRegistry',
	#superclass : 'Object',
	#instVars : [
		'functions'
	],
	#classInstVars : [
		'standard'
	],
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'private' }
MFFunctionRegistry class >> newStandard [

	| registry |
	registry := self new.
	{
		MFStringFunction.
		MFNumberFunction.
		MFIntegerFunction.
		MFPercentFunction.
		MFCurrencyFunction.
		MFUnitFunction.
		MFOffsetFunction.
		MFDateTimeFunction.
		MFDateFunction.
		MFTimeFunction.
		MFListFunction.
		MFRelativeTimeFunction } do: [ :each | registry basicAt: each standardName put: each new ].
	^ registry
]

{ #category : 'class initialization' }
MFFunctionRegistry class >> reset [
	"Look for the functions of the standard again."

	standard := nil
]

{ #category : 'accessing' }
MFFunctionRegistry class >> standard [
	"The functions of the standard. Copy me before you add yours."

	^ standard ifNil: [ standard := self newStandard ]
]

{ #category : 'accessing' }
MFFunctionRegistry >> at: aName [
	"The function, or nil."

	^ functions at: aName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MFFunctionRegistry >> at: aName put: aBlockOrFunction [
	"Add a function of a program. Its name has a namespace, such as `my:shout`: a later version of the standard can then not take the same name."

	| index |
	index := aName indexOf: $:.
	(index between: 2 and: aName size - 1) ifFalse: [
		MFError signal: ('A function of a program needs a name with a namespace, such as my:{1}' format: { aName }) ].
	(aName beginsWith: 'u:') ifTrue: [ MFError signal: 'The namespace u: belongs to the standard' ].
	self basicAt: aName put: aBlockOrFunction asMessageFunction.
	^ aBlockOrFunction
]

{ #category : 'private' }
MFFunctionRegistry >> basicAt: aName put: aFunction [

	functions at: aName put: aFunction
]

{ #category : 'testing' }
MFFunctionRegistry >> includes: aName [

	^ functions includesKey: aName
]

{ #category : 'initialization' }
MFFunctionRegistry >> initialize [

	super initialize.
	functions := Dictionary new
]

{ #category : 'accessing' }
MFFunctionRegistry >> names [

	^ functions keys sorted
]

{ #category : 'copying' }
MFFunctionRegistry >> postCopy [

	super postCopy.
	functions := functions copy
]
