"
I read the signs and patterns that a language has for the digits of a numbering system, from its file in the XML of CLDR. cldr-json gives a language only the systems that it uses, so there nobody finds how Persian writes an amount with the digits `arab`.

My answer has only what the file says itself. MFLocaleDataReader adds the rest.

```
(MFNumberSystemsReader new
	source: '<numbers><percentFormats numberSystem=""arab""><percentFormatLength><percentFormat><pattern>#,##0%</pattern></percentFormat></percentFormatLength></percentFormats></numbers>';
	systems) at: 'arab'
"">>> { 'percent' -> '#,##0%' } asDictionary""
```
"
Class {
	#name : 'MFNumberSystemsReader',
	#superclass : 'MFLocaleXMLReader',
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'private' }
MFNumberSystemsReader >> compactKeyOf: attributes [
	"Such as `1000-one`, with the attributes of a pattern."

	^ '{1}-{2}{3}' format: {
			  (attributes at: 'type').
			  (attributes at: 'count').
			  (self variantOf: attributes) }
]

{ #category : 'private' }
MFNumberSystemsReader >> currencyPathOf: elements [
	"The root says for `arab` that the pattern of accountants is the usual one: the key `accountingIsStandard` keeps this, because the usual one can be of another language."

	| last type |
	last := elements last.
	last key = 'unitPattern' ifTrue: [
			^ {
				  'currency'.
				  'names'.
				  (last value at: 'count') } ].
	(elements size > 2 and: [ elements second key = 'currencyFormatLength' ]) ifFalse: [ ^ nil ].
	type := elements third value at: 'type'.
	last key = 'alias' ifTrue: [
			^ type = 'accounting'
				  ifTrue: [ #( 'currency' 'accountingIsStandard' ) ]
				  ifFalse: [ nil ] ].
	^ elements second value
		  at: 'type'
		  ifPresent: [ :width |
				  {
					  'currency'.
					  width.
					  (self compactKeyOf: last value) } ]
		  ifAbsent: [
				  {
					  'currency'.
					  (type , (self variantOf: last value)) } ]
]

{ #category : 'private' }
MFNumberSystemsReader >> decimalPathOf: elements [
	"The patterns for large numbers have a width, `short` or `long`."

	^ elements second value
		  at: 'type'
		  ifPresent: [ :width |
				  {
					  width.
					  (self compactKeyOf: elements last value) } ]
		  ifAbsent: [ #( 'decimal' ) ]
]

{ #category : 'accessing' }
MFNumberSystemsReader >> partName [

	^ 'numbers'
]

{ #category : 'private' }
MFNumberSystemsReader >> pathOf: elements [
	"Where the value goes in the section of a language, or nil when no function of a message needs it."

	| kind last |
	kind := elements first key.
	last := elements last.
	kind = 'currencyFormats' ifTrue: [ ^ self currencyPathOf: elements ].
	last key = 'alias' ifTrue: [ ^ nil ].
	kind = 'symbols' ifTrue: [ ^ self symbolPathOf: last key ].
	kind = 'decimalFormats' ifTrue: [ ^ self decimalPathOf: elements ].
	^ (Dictionary newFromPairs: #( 'percentFormats' 'percent' 'scientificFormats' 'scientific' 'range' 'range' ))
		  at: (last value at: 'type' ifAbsent: [ kind ])
		  ifPresent: [ :key | { key } ]
		  ifAbsent: [ nil ]
]

{ #category : 'private' }
MFNumberSystemsReader >> put: aString at: aPath in: aDictionary [

	| last |
	last := aPath allButLast inject: aDictionary into: [ :dictionary :key | dictionary at: key ifAbsentPut: [ Dictionary new ] ].
	last at: aPath last put: aString
]

{ #category : 'private' }
MFNumberSystemsReader >> symbolPathOf: aName [

	^ (#( 'list' 'timeSeparator' ) includes: aName)
		  ifTrue: [ nil ]
		  ifFalse: [
				  {
					  'symbols'.
					  aName } ]
]

{ #category : 'reading' }
MFNumberSystemsReader >> systems [
	"For each numbering system what the file has for it, with the names that MFLocaleDataReader gives to the parts."

	| result |
	result := Dictionary new.
	self elementsDo: [ :elements :text |
			| system |
			system := elements first value at: 'numberSystem' ifAbsent: [ 'latn' ].
			(system = 'latn' or: [ text = self inheritedMark or: [ (self isInReleases: elements) not ] ]) ifFalse: [
				(self pathOf: elements) ifNotNil: [ :path | self put: text at: path in: (result at: system ifAbsentPut: [ Dictionary new ]) ] ] ].
	^ result reject: [ :each | each isEmpty ]
]

{ #category : 'private' }
MFNumberSystemsReader >> variantOf: attributes [
	"What the name of a pattern ends with, for the attribute `alt`."

	^ (Dictionary newFromPairs: #( 'alphaNextToNumber' '-alpha' 'noCurrency' '-none' )) at: (attributes at: 'alt' ifAbsent: [ ^ '' ])
]
