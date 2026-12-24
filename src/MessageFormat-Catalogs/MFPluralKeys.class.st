"
I know which plural forms the keys of a selector need in a language. I give the message some numbers, and look at the values that its declarations make of them: a form is missing when one of the values has it, and no key fits that value. So `1` stands for `one` in English, and does not in French, where 0 is `one` too.

The options of the functions count: with `minimumFractionDigits=2` Polish writes 2.00, and needs only `other`. An option whose value comes from a variable is not known here, and I go on without it.
"
Class {
	#name : 'MFPluralKeys',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'selector',
		'declarations',
		'context',
		'inputName',
		'isPercent'
	],
	#category : 'MessageFormat-Catalogs-Checking',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Checking'
}

{ #category : 'accessing' }
MFPluralKeys class >> functionNames [
	"The functions whose values have a plural form."

	^ #( 'number' 'integer' 'offset' 'percent' )
]

{ #category : 'instance creation' }
MFPluralKeys class >> selector: aVariable of: aMessage locale: aLocale [
	"Nil for a selector that does not choose by the plural form."

	| function select rules |
	function := aMessage functionOf: aVariable.
	(function isNotNil and: [ self functionNames includes: function name ]) ifFalse: [ ^ nil ].
	select := (function optionAt: 'select') ifNil: [ 'plural' ] ifNotNil: [ :node | node isLiteral ifTrue: [ node value ] ].
	select = 'plural' ifTrue: [ rules := aLocale cardinalRules ].
	select = 'ordinal' ifTrue: [ rules := aLocale ordinalRules ].
	^ rules ifNotNil: [
			  self new
				  setRules: rules locale: aLocale;
				  setSelector: aVariable message: aMessage;
				  yourself ]
]

{ #category : 'private' }
MFPluralKeys >> forms [
	"`other` is not here, because every message has `*` for it."

	^ #( 'zero' 'one' 'two' 'few' 'many' )
]

{ #category : 'testing' }
MFPluralKeys >> hasFormsIn: keys [

	^ self forms anySatisfy: [ :each | keys includes: each ]
]

{ #category : 'private' }
MFPluralKeys >> inputNameOf: aVariable [
	"The variable whose value the program gives, or nil when the message has the number itself."

	| declaration operand |
	declaration := declarations at: aVariable name ifAbsent: [ ^ aVariable name ].
	operand := declaration expression operand.
	(operand isNotNil and: [ operand isVariable ]) ifFalse: [ ^ nil ].
	^ operand name = aVariable name
		  ifTrue: [ operand name ]
		  ifFalse: [ self inputNameOf: operand ]
]

{ #category : 'accessing' }
MFPluralKeys >> missingIn: keys [
	"Associations from each form that has no key to a number that needs it. `other` is not one: every message has `*`."

	| missing |
	missing := OrderedDictionary new.
	self samples do: [ :each |
			(self valueFor: each) ifNotNil: [ :value |
					| form |
					form := value category.
					(form = 'other' or: [ (keys includes: form) or: [ (keys includes: value exactKey) or: [ missing includesKey: form ] ] ])
						ifFalse: [ missing at: form put: value exactKey ] ] ].
	^ missing associations
]

{ #category : 'private' }
MFPluralKeys >> samples [
	"Integers first, because they make better examples. Some rules look at the last two digits, and some at a million. A percent is a hundred times the number of the program."

	| texts |
	texts := ((0 to: 120) collect: [ :each | each printString ] as: Array) , #( '1000000' '0.1' '0.5' '1.5' '2.1' ).
	^ isPercent
		  ifTrue: [ texts collect: [ :each | ((MFDecimal readFrom: each) * (1 / 100)) plainText ] ]
		  ifFalse: [ texts ]
]

{ #category : 'initialization' }
MFPluralKeys >> setRules: aPluralRules locale: aLocale [

	rules := aPluralRules.
	context := MFContext new
		           locale: aLocale;
		           yourself
]

{ #category : 'initialization' }
MFPluralKeys >> setSelector: aVariable message: aMessage [
	"I read a variable with another function, such as one of the program, as if the program gave its value."

	selector := aVariable.
	isPercent := (aMessage functionOf: aVariable) name = 'percent'.
	declarations := Dictionary new.
	aMessage declarations do: [ :each |
			| function |
			function := each expression function.
			(function isNil or: [ self class functionNames includes: function name ]) ifTrue: [
				declarations at: each variable name put: each ] ].
	inputName := self inputNameOf: aVariable
]

{ #category : 'accessing' }
MFPluralKeys >> unusedIn: keys [
	"The keys that name a plural form which the language does not have."

	^ self forms select: [ :each | (keys includes: each) and: [ (rules categories includes: each) not ] ]
]

{ #category : 'private' }
MFPluralKeys >> valueFor: aText [
	"What the selector makes of this number, or nil when that cannot choose a variant. A number below zero, which `:offset` can give, is no good example of a form."

	| input value |
	input := Dictionary new.
	inputName ifNotNil: [ input at: inputName put: aText ].
	value := MFFormatting new
		         setContext: context
		         source: nil
		         declarations: declarations
		         input: input;
		         visit: selector.
	^ (value isFallback or: [ value isSelectable not or: [ value number isNegative ] ]) ifFalse: [ value ]
]
