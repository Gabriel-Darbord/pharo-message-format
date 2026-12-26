"
I know the patterns of a language for ranges of dates and times. When CLDR has none for the fields that are asked for, I take the one with the same fields in other lengths. A range of 1 January to 1 February shows more fields than the skeleton `d` has, so I also look for the skeleton `Md` then.

I am the section `intervalFormats` of CLDR. The steps are the ones of LDML, and in detail the ones of ICU.
"
Class {
	#name : 'MFDateRangePatterns',
	#superclass : 'Object',
	#instVars : [
		'entries',
		'fallback'
	],
	#category : 'MessageFormat-Dates-Ranges',
	#package : 'MessageFormat-Dates',
	#tag : 'Ranges'
}

{ #category : 'instance creation' }
MFDateRangePatterns class >> for: aLocale calendar: aCalendar [
	"The ones of the locale, which keeps them."

	^ aLocale
		  at: {
				  #dateRangePatterns.
				  aCalendar name }
		  ifAbsentPut: [
				  self new
					  setSection: (aCalendar sectionAt: 'dateRanges' in: aLocale);
					  yourself ]
]

{ #category : 'accessing' }
MFDateRangePatterns >> entryFor: aSkeleton [
	"The nearest entry, or nil. CLDR has no ranges with the finer parts of the day and a time zone: the ones with AM and PM serve then."

	| lengths |
	lengths := aSkeleton rangeLengths.
	^ (self nearestTo: lengths) ifNil: [
			  lengths removeKey: $B ifAbsent: [ ^ nil ].
			  self nearestTo: lengths ]
]

{ #category : 'testing' }
MFDateRangePatterns >> hasLongerSkeletonWith: aLetter than: aSkeleton [
	"Whether the skeleton that is the nearest to aSkeleton is also there with one more letter, as `GyMMM` is for `yMMM`."

	| lengths |
	lengths := (self entryFor: aSkeleton) lengths copy.
	lengths at: aLetter put: 1.
	^ entries anySatisfy: [ :each | each lengths = lengths ]
]

{ #category : 'accessing' }
MFDateRangePatterns >> nearestTo: someLengths [
	"The entry with the same fields whose lengths are the nearest, or nil."

	^ (entries select: [ :each | each hasFieldsOf: someLengths ]) detectMin: [ :each | each distanceTo: someLengths ]
]

{ #category : 'accessing' }
MFDateRangePatterns >> patternAt: aLetter for: aSkeleton [
	"The pattern for two dates or two times with this greatest difference, or nil when the language has none."

	| entry pattern |
	entry := (self entryFor: aSkeleton) ifNil: [ ^ nil ].
	pattern := entry patternAt: aLetter for: aSkeleton.
	(pattern isNil and: [ 'GyM' includes: aLetter ]) ifTrue: [
		pattern := self widerPatternAt: aLetter for: aSkeleton lengths: entry lengths ].
	^ pattern ifNotNil: [ MFDateRangePattern from: pattern isLaterFirst: (MFDateRangePattern isLaterFirstIn: fallback) ]
]

{ #category : 'accessing' }
MFDateRangePatterns >> repeating: aDatePattern [

	^ MFDateRangePattern repeating: aDatePattern in: fallback
]

{ #category : 'initialization' }
MFDateRangePatterns >> setSection: aDictionary [

	| texts |
	fallback := MFDatePattern joining: (aDictionary at: 'fallback').
	texts := aDictionary at: 'patterns'.
	entries := texts keys sorted collect: [ :key | MFDateRangeEntry skeleton: key patterns: (texts at: key) ]
]

{ #category : 'accessing' }
MFDateRangePatterns >> widerPatternAt: aLetter for: aSkeleton lengths: someLengths [
	"The days 10 and 12 of two months need the month too, the ones of two years also the year, and the ones of two eras all three. Two years of different eras need only the era."

	| wider |
	wider := someLengths copy.
	(someLengths includesKey: $d) ifTrue: [ wider at: $M ifAbsentPut: [ 1 ] ].
	aLetter = $G ifTrue: [ wider at: $y ifAbsentPut: [ 1 ] ].
	wider at: aLetter ifAbsentPut: [ 1 ].
	^ (self nearestTo: wider) ifNotNil: [ :entry | entry patternAt: aLetter for: aSkeleton ]
]
