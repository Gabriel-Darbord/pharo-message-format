"
I write a number with a unit of CLDR, such as `kilometer`, `degree`, or `liter-per-hour`. The display is `long`, `short` or `narrow`.

```
(MFUnitFormat locale: 'en') unit: 'kilometer'; display: 'long'; format: 3
"""">>> '3 kilometers'""""
```

I do not convert between units.
"
Class {
	#name : 'MFUnitFormat',
	#superclass : 'MFNumberFormat',
	#instVars : [
		'unit',
		'display',
		'wrappers'
	],
	#category : 'MessageFormat-Numbers-Formatting',
	#package : 'MessageFormat-Numbers',
	#tag : 'Formatting'
}

{ #category : 'settings' }
MFUnitFormat >> display: aString [

	display := aString.
	self forgetPattern
]

{ #category : 'private' }
MFUnitFormat >> forgetPattern [

	super forgetPattern.
	wrappers := Dictionary new
]

{ #category : 'private' }
MFUnitFormat >> form: aCategory of: aDictionary [

	^ aDictionary at: aCategory ifAbsent: [ aDictionary at: 'other' ]
]

{ #category : 'private' }
MFUnitFormat >> formsOf: aUnit [
	"The names by plural category, or nil when the unit has none."

	| forms |
	forms := self textAt: aUnit.
	(forms isDictionary and: [ forms includesKey: 'other' ]) ifFalse: [ ^ nil ].
	^ forms
]

{ #category : 'initialization' }
MFUnitFormat >> initialize [

	super initialize.
	display := 'short'.
	wrappers := Dictionary new
]

{ #category : 'testing' }
MFUnitFormat >> isKnown [
	"Whether the language or its parents have a name for the unit."

	^ (self formsOf: unit) isNotNil or: [ self perParts isNotNil ]
]

{ #category : 'private' }
MFUnitFormat >> makeWrapperFor: aCategory [
	"A unit such as `liter-per-hour` often has no name of its own. The names of both parts are then put together."

	| parts top bottom per |
	(self formsOf: unit) ifNotNil: [ :forms | ^ self form: aCategory of: forms ].
	parts := self perParts ifNil: [ MFError signal: ('The unit {1} is not known' format: { unit }) ].
	top := self form: aCategory of: parts first.
	bottom := parts second.
	bottom at: 'per' ifPresent: [ :text | ^ text copyReplaceAll: '{0}' with: top ].
	per := self textAt: 'per'.
	^ (per copyReplaceAll: '{1}' with: ((self form: 'one' of: bottom) copyReplaceAll: '{0}' with: '') trim)
		  copyReplaceAll: '{0}'
		  with: top
]

{ #category : 'private' }
MFUnitFormat >> perParts [
	"The forms of both units of `a-per-b`, or nil."

	| index top bottom |
	index := unit findString: '-per-'.
	index = 0 ifTrue: [ ^ nil ].
	top := (self formsOf: (unit first: index - 1)) ifNil: [ ^ nil ].
	bottom := (self formsOf: (unit allButFirst: index + 4)) ifNil: [ ^ nil ].
	^ {
		  top.
		  bottom }
]

{ #category : 'private' }
MFUnitFormat >> textAt: aName [
	"A wider form takes the place of one that is missing."

	| section |
	section := locale sectionAt: 'units'.
	(#( 'narrow' 'short' 'long' ) copyFrom: (#( 'narrow' 'short' 'long' ) indexOf: display) to: 3) do: [ :width |
		(section at: width ifAbsent: [ Dictionary new ]) at: aName ifPresent: [ :found | ^ found ] ].
	^ nil
]

{ #category : 'settings' }
MFUnitFormat >> unit: aString [
	"The name of CLDR without its category: `meter`, not `length-meter`."

	unit := aString.
	self forgetPattern
]

{ #category : 'private' }
MFUnitFormat >> wrapperFor: aCategory [

	^ wrappers at: aCategory ifAbsentPut: [ self makeWrapperFor: aCategory ]
]

{ #category : 'private' }
MFUnitFormat >> wrapperKind [

	^ #unit
]
