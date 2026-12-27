"
I am a language as ICU 78 sees it. The files of ICU are made from CLDR, but ICU reads some of them in another way, and some of CLDR does not reach them. MFIntlComparison writes a case with me, and a difference has a reason only when my text is the one of `Intl`, sign by sign. A habit must not hide a fault of the library, so where it takes the place of a method I ask this method too, and differ only where CLDR has a gap. My habits are:

- `ranges`: ICU takes `other` for a pair that `pluralRanges` does not name. LDML says to take the category of the second number then. When the library answers something else than LDML, I keep its answer.
- `cut`: ICU searches plural rules by cutting the name, `pt-AO` and then `pt`, where the parent in CLDR is `pt-PT`. It reads `pluralRanges` with the language alone. When the library does not find the entry of the nearest parent, I keep what it finds.
- `many`: ICU tries the rule of `many` before the one of `one`.
- `large`: ICU chooses the category of a number over 2^53 from a Float.
- `signs`: a currency can have a pattern, a decimal sign and a group sign of its own. ICU takes all three as soon as there is one, and the missing ones from the digits `latn` of the locale that has the entry. It writes the symbol then also beside the name of the currency.
- `regionSigns`: when the currency has none, ICU keeps the ones of the currency of the region: of the euro in `en-DE`, and of the escudo in `pt-CV`.
- `latinPattern`: ICU has one `unitPattern` of `currencyFormats` for all numbering systems of a language, the one of `latn`.
- `rootPattern`: ICU takes the `unitPattern` of the root in Burmese.
- `latinNames`: ICU takes the names of `sr-Cyrl-ME` from `sr-Latn-ME`.
- `longForms`: the files of ICU lack the long compact forms that a language gets from the root.
- `amount` with a pattern: the currency has a pattern of its own, and ICU writes the amount with it also when the name of the currency stands beside it.
- `oldZones`: ICU has no names of zones before 1970, see MFIntlZoneNames.
- `parentJoins`: the files of ICU for `fr-ML` lack its `dateTimeFormats`, so the ones of `fr` join a date and a time.
- a category such as `few` after the key `word`: the names of units and currencies have only this form.

```smalltalk
((MFIntlLocale of: (MFLocale named: 'en') habits: #( ranges )) rangeCategoryFrom: 'few' to: 'few')
"">>> 'other'""
```
"
Class {
	#name : 'MFIntlLocale',
	#superclass : 'MFLocale',
	#instVars : [
		'habits'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIntlLocale class >> habits [
	"The ones that need nothing more than their name."

	^ #( ranges cut many large signs latinPattern rootPattern latinNames longForms oldZones parentJoins )
]

{ #category : 'instance creation' }
MFIntlLocale class >> of: aLocale habits: symbols [

	^ self new
		  setId: aLocale id record: aLocale record data: aLocale data;
		  habits: symbols;
		  yourself
]

{ #category : 'private' }
MFIntlLocale >> canonicalId [

	^ data tree canonicalize: id
]

{ #category : 'private' }
MFIntlLocale >> cutNames [
	"My name, then the same without its last part, and so on: `pt-Latn-AO`, `pt-Latn`, `pt`."

	| parts |
	parts := self canonicalId name splitOn: $-.
	^ (parts size to: 1 by: -1) collect: [ :each | '-' join: (parts first: each) ]
]

{ #category : 'private' }
MFIntlLocale >> cutNamesFor: aSection [

	^ aSection = 'pluralRanges'
		  ifTrue: [ { self canonicalId language } ]
		  ifFalse: [ self cutNames ]
]

{ #category : 'private' }
MFIntlLocale >> entryOf: aSection [
	"What ICU finds with the habit `cut`, and else what CLDR says."

	^ (habits includes: #cut)
		  ifTrue: [ self entryOf: aSection in: (self cutNamesFor: aSection) ]
		  ifFalse: [ self entryOf: aSection in: self namesOfRules ]
]

{ #category : 'private' }
MFIntlLocale >> entryOf: aSection in: names [
	"The entry of the first name that has one, else of the root."

	| all name |
	all := data supplementalAt: aSection.
	name := names detect: [ :each | each ~= 'root' and: [ all includesKey: each ] ] ifNone: [ 'root' ].
	^ all at: name ifAbsent: [ Dictionary new ]
]

{ #category : 'accessing' }
MFIntlLocale >> habitAt: aSymbol [
	"What comes with a habit, such as the code of a currency with `regionSigns`, or nil."

	^ habits detect: [ :each | each isAssociation and: [ each key = aSymbol ] ] ifFound: [ :each | each value ] ifNone: [ nil ]
]

{ #category : 'accessing' }
MFIntlLocale >> habits: symbols [

	habits := symbols.
	(habits includes: #oldZones) ifTrue: [
			self at: #zoneNames ifAbsentPut: [
					MFIntlZoneNames new
						setLocale: self;
						yourself ] ]
]

{ #category : 'testing' }
MFIntlLocale >> hasSigns: aCurrency [
	"Whether the language gives the currency a pattern or a sign of its own."

	^ #( 'pattern' 'decimal' 'group' ) anySatisfy: [ :each | aCurrency includesKey: each ]
]

{ #category : 'private' }
MFIntlLocale >> namesAt: aName [

	^ ((habits includes: #latinNames) and: [ #( 'units' 'currencies' 'zones' ) includes: aName ])
		  ifTrue: [ (data localeNamed: 'sr-Latn-ME') sectionAt: aName ]
		  ifFalse: [ super sectionAt: aName ]
]

{ #category : 'private' }
MFIntlLocale >> namesOfRules [
	"The parents of CLDR, then the language. The library must find the same entry without me."

	^ self parentNames copyWith: self canonicalId language
]

{ #category : 'private' }
MFIntlLocale >> ownSignsOf: aCode in: aLocale [

	^ ((aLocale sectionAt: 'currencies') at: aCode ifAbsent: [ Dictionary new ]) associations
		  select: [ :each | #( 'pattern' 'decimal' 'group' ) includes: each key ]
		 
]

{ #category : 'private' }
MFIntlLocale >> powerOf: anAssociation [
	"How many digits the numbers have for a compact form such as `10000-one`."

	^ (anAssociation key copyUpTo: $-) size
]

{ #category : 'plurals' }
MFIntlLocale >> rangeCategoryFrom: aCategory to: anotherCategory [
	"Only the pair that CLDR does not name has two answers. The library must have the one of LDML for it, because a fault must stay in the text."

	| category pair |
	category := super rangeCategoryFrom: aCategory to: anotherCategory.
	(habits includes: #ranges) ifFalse: [ ^ category ].
	pair := '{1}-{2}' format: {
			        aCategory.
			        anotherCategory }.
	^ (category = anotherCategory and: [ ((self entryOf: 'pluralRanges') includesKey: pair) not ])
		  ifTrue: [ 'other' ]
		  ifFalse: [ category ]
]

{ #category : 'private' }
MFIntlLocale >> rulesIn: aSection [

	(habits includesAny: #( many large )) ifFalse: [ ^ super rulesIn: aSection ].
	^ self at: aSection ifAbsentPut: [
			  MFIntlPluralRules new
				  habits: habits;
				  readRules: (self sharedAt: aSection);
				  yourself ]
]

{ #category : 'accessing' }
MFIntlLocale >> sectionAt: aName [
	"The sections that no habit changes stay the ones of CLDR."

	^ self
		  at: {
				  #section.
				  aName }
		  ifAbsentPut: [
				  | section |
				  section := self namesAt: aName.
				  aName = 'currencies' ifTrue: [ section := self withSigns: section ].
				  aName = 'numbers' ifTrue: [ section := self withPatterns: section ].
				  (aName = 'dates' and: [ habits includes: #parentJoins ]) ifTrue: [ section := self withJoinsOfParent: section ].
				  (self habitAt: #word) ifNil: [ section ] ifNotNil: [ :word | self with: word in: section named: aName ] ]
]

{ #category : 'private' }
MFIntlLocale >> sharedAt: aSection [
	"What the library finds, also when it is wrong. ICU has something else only where cutting the name gives another entry than the parents of CLDR."

	| found |
	found := super sharedAt: aSection.
	^ ((habits includes: #cut) and: [ found = (self entryOf: aSection in: self namesOfRules) ])
		  ifTrue: [ self entryOf: aSection ]
		  ifFalse: [ found ]
]

{ #category : 'private' }
MFIntlLocale >> signsOf: aCode in: currencies [
	"The pattern and the signs of a currency. The missing ones come from the locale where the entry of the currency stands."

	| latin currency symbols |
	currency := currencies at: aCode.
	latin := ((self sourceOf: aCode) sectionAt: 'numbers') at: 'latn'.
	symbols := latin at: 'symbols'.
	^ Dictionary new
		  at: 'pattern' put: (currency at: 'pattern' ifAbsent: [ latin at: 'currency' at: 'standard' ]);
		  at: 'decimal' put: (currency at: 'decimal' ifAbsent: [ symbols at: 'currencyDecimal' ifAbsent: [ symbols at: 'decimal' ] ]);
		  at: 'group' put: (currency at: 'group' ifAbsent: [ symbols at: 'currencyGroup' ifAbsent: [ symbols at: 'group' ] ]);
		  yourself
]

{ #category : 'private' }
MFIntlLocale >> sourceOf: aCode [
	"The farthest of my parents that gives the currency the same pattern and signs as I do."

	| own source |
	own := self ownSignsOf: aCode in: record.
	source := self name.
	self parentNames do: [ :each |
			| parent |
			parent := data localeNamed: each.
			(self ownSignsOf: aCode in: parent) = own ifFalse: [ ^ data localeNamed: source ].
			source := each ].
	^ data localeNamed: source
]

{ #category : 'private' }
MFIntlLocale >> with: anObject at: aPath in: numbers [
	"The numbers section with the same object for all numbering systems."

	^ numbers collect: [ :each |
			  (each isDictionary and: [ each includesKey: aPath first ])
				  ifTrue: [ self with: anObject atPath: aPath of: each ]
				  ifFalse: [ each ] ]
]

{ #category : 'private' }
MFIntlLocale >> with: anObject atPath: aPath of: aDictionary [

	| result |
	result := aDictionary copy.
	aPath size = 1
		ifTrue: [ result at: aPath first put: anObject ]
		ifFalse: [
				result
					at: aPath first
					put: (self with: anObject atPath: aPath allButFirst of: (aDictionary at: aPath first ifAbsent: [ Dictionary new ])) ].
	^ result
]

{ #category : 'private' }
MFIntlLocale >> with: aCategory in: forms [

	(forms isDictionary and: [ forms includesKey: 'other' ]) ifFalse: [ ^ forms ].
	^ forms associations
		  collect: [ :each |
				  each key -> ((#( 'zero' 'one' 'two' 'few' 'many' 'other' ) includes: each key)
					   ifTrue: [ forms at: aCategory ifAbsent: [ forms at: 'other' ] ]
					   ifFalse: [ each value ]) ]
		  as: Dictionary
]

{ #category : 'private' }
MFIntlLocale >> with: aCategory in: aSection named: aName [
	"The forms of units and names of currencies for all categories are the ones for this category."

	aName = 'units' ifTrue: [ ^ aSection collect: [ :units | units collect: [ :forms | self with: aCategory in: forms ] ] ].
	aName = 'currencies' ifTrue: [ ^ aSection collect: [ :names | self with: aCategory in: names ] ].
	aName = 'numbers' ifTrue: [
			^ aSection collect: [ :each |
					  | names |
					  names := each isDictionary ifTrue: [ (each at: 'currency' ifAbsent: [ Dictionary new ]) at: 'names' ifAbsent: [ nil ] ].
					  names ifNil: [ each ] ifNotNil: [ self with: (self with: aCategory in: names) atPath: #( 'currency' 'names' ) of: each ] ] ].
	^ aSection
]

{ #category : 'habits' }
MFIntlLocale >> withJoinsOfParent: dates [

	| parent |
	parent := (data localeNamed: self parentNames second) sectionAt: 'dates'.
	^ dates copy
		  at: 'both' put: (parent at: 'both');
		  at: 'atTime' put: (parent at: 'atTime');
		  yourself
]

{ #category : 'private' }
MFIntlLocale >> withPatterns: numbers [

	| result latin |
	result := numbers.
	(self habitAt: #amount) ifNotNil: [ :text | result := self with: text at: #( 'decimal' ) in: result ].
	latin := numbers at: 'latn'.
	(habits includes: #latinPattern) ifTrue: [
		result := self with: ((latin at: 'currency') at: 'names') at: #( 'currency' 'names' ) in: result ].
	(habits includes: #rootPattern) ifTrue: [
		result := self with: (Dictionary with: 'other' -> '{0} {1}') at: #( 'currency' 'names' ) in: result ].
	(habits includes: #longForms) ifTrue: [
		result := self with: (self withoutRootForms: (latin at: 'long')) at: #( 'long' ) in: result ].
	^ result
]

{ #category : 'private' }
MFIntlLocale >> withSigns: currencies [
	"Each currency that has a pattern or a sign of its own has all of them."

	| signs |
	(habits includes: #signs) | (self habitAt: #regionSigns) isNotNil ifFalse: [ ^ currencies ].
	signs := (self habitAt: #regionSigns) ifNil: [ #(  ) ] ifNotNil: [ :code | self signsOf: code in: currencies ].
	^ currencies collect: [ :each |
			  each copy
				  addAll: ((self hasSigns: each)
						   ifTrue: [ self signsOf: (currencies keyAtIdentityValue: each) in: currencies ]
						   ifFalse: [ signs ]);
				  yourself ]
]

{ #category : 'private' }
MFIntlLocale >> withoutRootForms: forms [
	"Without the powers of ten below the first and above the last one for which the language has a form of its own."

	| root own |
	root := (((data localeNamed: 'root') sectionAt: 'numbers') at: 'latn') at: 'long'.
	own := forms associations
		       select: [ :each | (root at: each key ifAbsent: [ nil ]) ~= each value ]
		       thenCollect: [ :each | self powerOf: each ].
	own ifEmpty: [ ^ Dictionary new ].
	^ (forms associations select: [ :each | (self powerOf: each) between: own min and: own max ]) asDictionary
]
