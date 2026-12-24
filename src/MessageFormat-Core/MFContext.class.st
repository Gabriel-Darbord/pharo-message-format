"
I am what a message is formatted with, apart from its values: the language, the functions, the time zone, and how to treat text of another writing direction. This is the *formatting context* of the standard, without the input mapping.

I also keep the number and date formats that were made for the options of a message, because making one costs more than using it.
"
Class {
	#name : 'MFContext',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'functions',
		'timeZone',
		'direction',
		'isolatesDirections',
		'formats'
	],
	#category : 'MessageFormat-Core-Formatting',
	#package : 'MessageFormat-Core',
	#tag : 'Formatting'
}

{ #category : 'accessing' }
MFContext >> direction [
	"The writing direction of the message: #ltr or #rtl. The language says it, unless the program does."

	^ direction ifNil: [ self localeDirection ]
]

{ #category : 'accessing' }
MFContext >> direction: aSymbol [

	direction := aSymbol
]

{ #category : 'caching' }
MFContext >> formatFor: aKey ifAbsentPut: aBlock [
	"The options can come from variables, so their number has no limit. I start again before I keep too many."

	^ formats at: aKey ifAbsent: [
			  | format |
			  format := aBlock value.
			  formats size >= self maximumFormats ifTrue: [ formats := Dictionary new ].
			  formats at: aKey put: format ]
]

{ #category : 'accessing' }
MFContext >> functions [

	^ functions
]

{ #category : 'accessing' }
MFContext >> functions: aFunctionRegistry [

	functions := aFunctionRegistry
]

{ #category : 'initialization' }
MFContext >> initialize [

	super initialize.
	functions := MFFunctionRegistry standard.
	isolatesDirections := true.
	formats := Dictionary new
]

{ #category : 'accessing' }
MFContext >> isolatesDirections: aBoolean [

	isolatesDirections := aBoolean
]

{ #category : 'accessing' }
MFContext >> isolationMarkFor: aValue [
	"The character that starts the isolation of a value, or nil when it needs none. This is the default strategy of the standard: only text that surely runs from left to right in a message of the same direction stands without marks."

	isolatesDirections ifFalse: [ ^ nil ].
	aValue direction = #ltr ifTrue: [
			(self direction = #ltr and: [ aValue isIsolated not ]) ifTrue: [ ^ nil ].
			^ Character codePoint: 16r2066 ].
	^ Character codePoint: (aValue direction = #rtl
			   ifTrue: [ 16r2067 ]
			   ifFalse: [ 16r2068 ])
]

{ #category : 'accessing' }
MFContext >> locale [

	^ locale
]

{ #category : 'accessing' }
MFContext >> locale: aLocale [

	locale := aLocale
]

{ #category : 'accessing' }
MFContext >> localeDirection [

	^ locale isRightToLeft
		  ifTrue: [ #rtl ]
		  ifFalse: [ #ltr ]
]

{ #category : 'private' }
MFContext >> maximumFormats [

	^ 200
]

{ #category : 'accessing' }
MFContext >> numberFunction [
	"What writes a number that has no function."

	^ MFFunctionRegistry standard at: 'number'
]

{ #category : 'copying' }
MFContext >> postCopy [
	"The formats belong to the language that I had."

	super postCopy.
	formats := Dictionary new
]

{ #category : 'accessing' }
MFContext >> timeZone [

	^ timeZone
]

{ #category : 'accessing' }
MFContext >> timeZone: aTimeZone [

	timeZone := aTimeZone
]
