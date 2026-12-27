"
I am what a part of a message is worth while it is formatted: the *resolved value* of the standard. Every function of a message is given one of me and answers one of me, so that `{$price :currency currency=EUR}` can be the operand of the next function.

I know my text, the object that I stand for (`unwrap`), and the options that the next function takes over (`settings`). My subclasses for numbers and texts can also choose a variant: `isSelectable`, `matches:` and `is:betterThan:`.

`direction` is #ltr, #rtl, or nil when only the text can tell.
"
Class {
	#name : 'MFValue',
	#superclass : 'Object',
	#instVars : [
		'direction',
		'isIsolated',
		'id',
		'isSelectable'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'converting' }
MFValue >> asDateValueIn: aContext [
	"The date that a function for dates works with."

	^ MFBadOperand signal: 'This value is no date'
]

{ #category : 'converting' }
MFValue >> asMessageValueIn: aContext [
	"A program can also give a value that a function made before."

	^ self
]

{ #category : 'converting' }
MFValue >> asNumberValue [
	"The number that a function for numbers works with."

	^ MFBadOperand signal: 'This value is not a number'
]

{ #category : 'converting' }
MFValue >> asPart [
	"The piece of the result that shows me."

	^ self subclassResponsibility
]

{ #category : 'copying' }
MFValue >> asSelector [
	"A copy that can choose a variant."

	^ self copy
		  isSelectable: true;
		  yourself
]

{ #category : 'accessing' }
MFValue >> direction [
	"#ltr, #rtl, or nil when only the text can tell."

	^ direction
]

{ #category : 'converting' }
MFValue >> elementsIn: aContext [
	"The values that a function for lists works with."

	^ MFBadOperand signal: 'This value is no list'
]

{ #category : 'accessing' }
MFValue >> id [
	"The option `u:id`, or nil."

	^ id
]

{ #category : 'initialization' }
MFValue >> initialize [

	super initialize.
	isIsolated := false.
	isSelectable := false
]

{ #category : 'selecting' }
MFValue >> is: aKey betterThan: anotherKey [
	"Both keys fit me. Whether the first one says it more exactly."

	^ false
]

{ #category : 'testing' }
MFValue >> isFallback [
	"Whether I stand for a value that is missing."

	^ false
]

{ #category : 'testing' }
MFValue >> isIsolated [
	"Whether marks of the writing direction must stand around my text, because the message says my direction."

	^ isIsolated
]

{ #category : 'testing' }
MFValue >> isSelectable [
	"Whether I can choose a variant."

	^ isSelectable
]

{ #category : 'initialization' }
MFValue >> isSelectable: aBoolean [

	isSelectable := aBoolean
]

{ #category : 'selecting' }
MFValue >> matches: aKey [
	"Whether the key of a variant fits me. Signal MFBadVariantKey for a key that can never fit."

	^ false
]

{ #category : 'accessing' }
MFValue >> optionText [
	"What I say as the value of an option, or nil when I say nothing that an option can use."

	^ nil
]

{ #category : 'private' }
MFValue >> part: aPart [

	^ aPart
		  direction: self direction;
		  id: id;
		  yourself
]

{ #category : 'accessing' }
MFValue >> problems [
	"The errors to report when I am written without a function, although I have a text. A function reports its own at once."

	^ #(  )
]

{ #category : 'converting' }
MFValue >> rangeTo: aValue [
	"The range that starts with me."

	^ MFBadOperand signal: 'Only numbers, dates and times can be a range'
]

{ #category : 'initialization' }
MFValue >> setDirection: aSymbol isIsolated: aBoolean [

	direction := aSymbol.
	isIsolated := aBoolean
]

{ #category : 'initialization' }
MFValue >> setId: aString [

	id := aString
]

{ #category : 'accessing' }
MFValue >> settings [
	"The options that the next function takes over, by name."

	^ Dictionary new
]

{ #category : 'accessing' }
MFValue >> text [

	^ self asPart text
]

{ #category : 'accessing' }
MFValue >> unwrap [
	"The object that I stand for."

	^ self subclassResponsibility
]

{ #category : 'copying' }
MFValue >> withDirection: aSymbol [
	"A copy with the direction that the message says. nil lets the text decide."

	^ self copy
		  setDirection: aSymbol isIsolated: true;
		  yourself
]

{ #category : 'copying' }
MFValue >> withId: aString [

	^ self copy
		  setId: aString;
		  yourself
]
