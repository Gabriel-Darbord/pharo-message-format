"
I know which plural forms the keys of a selector need in a language. I try some numbers: a form is missing when one of them has it, and no key fits that number. So `1` stands for `one` in English, and does not in French, where 0 is `one` too.
"
Class {
	#name : 'MFPluralKeys',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'functionName'
	],
	#category : 'MessageFormat-Catalogs-Checking',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
MFPluralKeys class >> function: aFunctionReference locale: aLocale [
	"Nil for a function that does not choose by the plural form."

	| select |
	(#( 'number' 'integer' 'offset' 'percent' ) includes: aFunctionReference name) ifFalse: [ ^ nil ].
	select := (aFunctionReference optionAt: 'select') ifNil: [ 'plural' ] ifNotNil: [ :node | node isLiteral ifTrue: [ node value ] ].
	select = 'plural' ifTrue: [ ^ self new setRules: aLocale cardinalRules functionName: aFunctionReference name ].
	select = 'ordinal' ifTrue: [ ^ self new setRules: aLocale ordinalRules functionName: aFunctionReference name ].
	^ nil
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

{ #category : 'accessing' }
MFPluralKeys >> missingIn: keys [
	"Associations from each form that has no key to a number that needs it. `other` is not one: every message has `*`."

	| missing |
	missing := OrderedDictionary new.
	self samples do: [ :each |
			| form |
			form := rules categoryOf: (MFPluralOperands from: each).
			(form = 'other' or: [ (keys includes: form) or: [ (keys includes: each) or: [ missing includesKey: form ] ] ]) ifFalse: [
				missing at: form put: each ] ].
	^ missing associations
]

{ #category : 'private' }
MFPluralKeys >> samples [
	"Integers first, because they make better examples. Some rules look at the last two digits, and some at a million."

	| integers |
	integers := ((0 to: 120) collect: [ :each | each printString ] as: Array) , #( '1000000' ).
	^ functionName = 'integer'
		  ifTrue: [ integers ]
		  ifFalse: [ integers , #( '0.1' '0.5' '1.5' '2.1' ) ]
]

{ #category : 'initialization' }
MFPluralKeys >> setRules: aPluralRules functionName: aString [

	rules := aPluralRules.
	functionName := aString
]

{ #category : 'accessing' }
MFPluralKeys >> unusedIn: keys [
	"The keys that name a plural form which the language does not have."

	^ self forms select: [ :each | (keys includes: each) and: [ (rules categories includes: each) not ] ]
]
