"
I write dates and times of the Gregorian calendar in one language. I am made for a skeleton, the fields to show with their lengths, see MFDateSkeleton. MFDateOptions makes the skeleton from words such as #long.

```
(MFDateFormat locale: (MFLocale named: 'en') skeleton: 'yMMMMd') textFor: (MFMoment readFrom: '2026-01-02')
"">>> 'January 2, 2026'""
```
"
Class {
	#name : 'MFDateFormat',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'pattern',
		'symbols'
	],
	#category : 'MessageFormat-Dates-Formats',
	#package : 'MessageFormat-Dates',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
MFDateFormat class >> locale: aLocale pattern: aDatePattern [

	^ self new
		  setLocale: aLocale pattern: aDatePattern;
		  yourself
]

{ #category : 'instance creation' }
MFDateFormat class >> locale: aLocale skeleton: aString [
	"The nearest pattern of the language for the fields of the skeleton."

	^ self locale: aLocale pattern: ((MFDatePatternFinder for: aLocale) patternFor: aString)
]

{ #category : 'accessing' }
MFDateFormat >> dayPeriods [

	^ MFDayPeriods for: locale
]

{ #category : 'writing' }
MFDateFormat >> digits: anInteger width: aSize [
	"The digits of the language, with zeros in front up to the size."

	^ symbols digitsFor: anInteger width: aSize
]

{ #category : 'writing' }
MFDateFormat >> nameAt: aPath index: anInteger [
	"A name of a month, a weekday or an era."

	^ (aPath inject: (locale sectionAt: 'dates') into: [ :names :key | names at: key ]) at: anInteger
]

{ #category : 'formatting' }
MFDateFormat >> partsFor: aMoment [
	"Associations of a kind, such as #month or #literal, and a text."

	^ pattern partsFor: aMoment in: self
]

{ #category : 'accessing' }
MFDateFormat >> pattern [

	^ pattern
]

{ #category : 'initialization' }
MFDateFormat >> setLocale: aLocale pattern: aDatePattern [

	locale := aLocale.
	pattern := aDatePattern.
	symbols := MFNumberSymbols locale: locale system: nil
]

{ #category : 'writing' }
MFDateFormat >> showsWholeHour: aMoment [
	"Whether the minutes and seconds that the reader sees are zero."

	^ (aMoment minute = 0 or: [ (pattern hasFieldOfKind: #minute) not ]) and: [
		  aMoment second = 0 or: [ (pattern hasFieldOfKind: #second) not ] ]
]

{ #category : 'formatting' }
MFDateFormat >> textFor: aMoment [

	^ String streamContents: [ :stream | (self partsFor: aMoment) do: [ :each | stream nextPutAll: each value ] ]
]

{ #category : 'accessing' }
MFDateFormat >> zoneNames [

	^ MFZoneNames for: locale
]
