"
I am a language as a message needs it: the name that the program asked for, and the data that serves it best.

```
(MFLocale named: 'en-GB') isLeftToRight.
"">>> true""

(MFLocale named: 'en-US') dataName.
"">>> 'en'""
```
"
Class {
	#name : 'MFLocale',
	#superclass : 'Object',
	#instVars : [
		'id',
		'record',
		'data',
		'values'
	],
	#category : 'MessageFormat-Locales-Locales',
	#package : 'MessageFormat-Locales',
	#tag : 'Locales'
}

{ #category : 'instance creation' }
MFLocale class >> named: aString [
	"The language of the current data. Signal MFMissingData when it is not loaded."

	^ MFLocaleData current localeNamed: aString
]

{ #category : 'caching' }
MFLocale >> at: aKey ifAbsentPut: aBlock [
	"Keep what is slow to make from the data, such as a number pattern."

	^ values at: aKey ifAbsentPut: aBlock
]

{ #category : 'plurals' }
MFLocale >> cardinalRules [
	"The rules for quantities: 1 file, 2 files."

	^ self rulesIn: 'plurals'
]

{ #category : 'accessing' }
MFLocale >> data [

	^ data
]

{ #category : 'accessing' }
MFLocale >> dataName [
	"The name of the locale that gives the values."

	^ record name
]

{ #category : 'accessing' }
MFLocale >> fullId [
	"My name with its script and region, the likely ones when the name has none."

	^ self at: #fullId ifAbsentPut: [ data tree maximize: (data tree canonicalize: id) ]
]

{ #category : 'accessing' }
MFLocale >> id [

	^ id
]

{ #category : 'testing' }
MFLocale >> isLeftToRight [

	^ self isRightToLeft not
]

{ #category : 'testing' }
MFLocale >> isRightToLeft [

	^ (data supplementalAt: 'rightToLeft') includes: self fullId script
]

{ #category : 'accessing' }
MFLocale >> name [
	"The name that the program asked for."

	^ id name
]

{ #category : 'plurals' }
MFLocale >> ordinalRules [
	"The rules for places in an order: 1st, 2nd."

	^ self rulesIn: 'ordinals'
]

{ #category : 'accessing' }
MFLocale >> parentNames [
	"The names of the locales that my values can come from, the nearest first."

	^ data tree chainOf: record name
]

{ #category : 'plurals' }
MFLocale >> pluralRanges [
	"The plural categories of ranges that CLDR names, by a key such as `one-two`."

	^ self at: 'pluralRanges' ifAbsentPut: [ self sharedAt: 'pluralRanges' ]
]

{ #category : 'printing' }
MFLocale >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: id name;
		nextPut: $)
]

{ #category : 'plurals' }
MFLocale >> rangeCategoryFrom: aCategory to: anotherCategory [
	"The plural category of a range such as `1-2 days`, for the ones of its two numbers. LDML takes the one of the second number when CLDR names none."

	^ self pluralRanges
		  at: ('{1}-{2}' format: {
					   aCategory.
					   anotherCategory })
		  ifAbsent: [ anotherCategory ]
]

{ #category : 'private' }
MFLocale >> record [

	^ record
]

{ #category : 'private' }
MFLocale >> rulesIn: aSection [
	"Few locales have rules of their own, as `pt-PT` has. A language can have rules and no other data."

	^ self at: aSection ifAbsentPut: [ MFPluralRules from: (self sharedAt: aSection) ]
]

{ #category : 'accessing' }
MFLocale >> sectionAt: aName [
	"A section of the data: `numbers`, `currencies`, `dates`, `zones` or `units`."

	^ record sectionAt: aName
]

{ #category : 'accessing' }
MFLocale >> sectionAt: aName in: aCalendar [
	"The section `dates` or `dateRanges` for a calendar, such as `hebrew`. All calendars but the Gregorian one share the changes of the calendar that CLDR calls generic."

	aCalendar = 'gregorian' ifTrue: [ ^ self sectionAt: aName ].
	^ self
		  at: {
				  #calendar.
				  aCalendar.
				  aName }
		  ifAbsentPut: [
				  data checkCalendar: aCalendar.
				  #( 'generic' ) , { aCalendar } inject: (self sectionAt: aName) into: [ :section :each |
					  record merge: ((self sectionAt: 'calendar-' , each) at: aName ifAbsent: [ Dictionary new ]) into: section removal: false ] ]
]

{ #category : 'initialization' }
MFLocale >> setId: aLocaleId record: aRecord data: aLocaleData [

	id := aLocaleId.
	record := aRecord.
	data := aLocaleData.
	values := Dictionary new
]

{ #category : 'private' }
MFLocale >> sharedAt: aSection [
	"What a section for all languages says about me, the nearest of my parents or my language. A dictionary, which is empty when it says nothing."

	| all name |
	all := data supplementalAt: aSection.
	name := self parentNames , {
		        (data tree canonicalize: id) language.
		        'root' } detect: [ :each | each ~= 'root' and: [ all includesKey: each ] ] ifNone: [ 'root' ].
	^ all at: name ifAbsent: [ Dictionary new ]
]
