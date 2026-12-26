"
I am the pattern of two dates. My first half writes one date and my second half the other one, so what both dates share stands in one half only: `MMM d` and ` – d, y` write `Jan 10 – 12, 2026`.

A language that writes the later date first says so in the way it joins two dates.
"
Class {
	#name : 'MFDateRangePattern',
	#superclass : 'Object',
	#instVars : [
		'first',
		'second',
		'isLaterFirst'
	],
	#category : 'MessageFormat-Dates-Ranges',
	#package : 'MessageFormat-Dates',
	#tag : 'Ranges'
}

{ #category : 'instance creation' }
MFDateRangePattern class >> first: aDatePattern second: anotherDatePattern isLaterFirst: aBoolean [

	^ self new
		  setFirst: aDatePattern second: anotherDatePattern isLaterFirst: aBoolean;
		  yourself
]

{ #category : 'instance creation' }
MFDateRangePattern class >> from: aDatePattern isLaterFirst: aBoolean [
	"CLDR writes both halves as one pattern. The second one starts at the first field that comes again. The letters can differ: in `LLL - MMM y` both are months."

	| symbols items index |
	symbols := Set new.
	items := aDatePattern items.
	index := items findFirst: [ :each |
			         each isField and: [
					         | symbol |
					         symbol := each rangeSymbol ifNil: [ each symbol ].
					         (symbols includes: symbol) or: [
							         symbols add: symbol.
							         false ] ] ].
	index = 0 ifTrue: [ index := items size + 1 ].
	^ self
		  first: (MFDatePattern items: (items first: index - 1))
		  second: (MFDatePattern items: (items allButFirst: index - 1))
		  isLaterFirst: aBoolean
]

{ #category : 'testing' }
MFDateRangePattern class >> isLaterFirstIn: aJoinPattern [

	^ (aJoinPattern indexOfPlaceholder: 1) < (aJoinPattern indexOfPlaceholder: 0)
]

{ #category : 'instance creation' }
MFDateRangePattern class >> repeating: aDatePattern in: aJoinPattern [
	"Both dates have all fields. aJoinPattern has the place `{0}` for the first date and `{1}` for the later one."

	| isLaterFirst places halves |
	isLaterFirst := self isLaterFirstIn: aJoinPattern.
	places := isLaterFirst
		          ifTrue: [ #( 1 0 ) ]
		          ifFalse: [ #( 0 1 ) ].
	halves := aJoinPattern splitAt: places second.
	^ self
		  first: (halves first with: {
					   aDatePattern.
					   aDatePattern })
		  second: aDatePattern , halves second
		  isLaterFirst: isLaterFirst
]

{ #category : 'converting' }
MFDateRangePattern >> after: aDatePattern in: aJoinPattern [
	"The range of two times of one day, with the date of this day. In aJoinPattern the time has the place `{0}` and the date the place `{1}`."

	| halves |
	halves := (aJoinPattern splitAt: 0) collect: [ :each |
			          each with: {
					          nil.
					          aDatePattern } ].
	^ self class first: halves first , first second: second , halves second isLaterFirst: isLaterFirst
]

{ #category : 'accessing' }
MFDateRangePattern >> first [

	^ first
]

{ #category : 'formatting' }
MFDateRangePattern >> partsFrom: aMoment to: anotherMoment in: aLocale calendar: aCalendar [

	| moments |
	moments := {
		           aMoment.
		           anotherMoment }.
	isLaterFirst ifTrue: [ moments := moments reversed ].
	^ ((MFDateFormat locale: aLocale pattern: first calendar: aCalendar) partsFor: moments first)
	  , ((MFDateFormat locale: aLocale pattern: second calendar: aCalendar) partsFor: moments last)
]

{ #category : 'accessing' }
MFDateRangePattern >> second [

	^ second
]

{ #category : 'initialization' }
MFDateRangePattern >> setFirst: aDatePattern second: anotherDatePattern isLaterFirst: aBoolean [

	first := aDatePattern.
	second := anotherDatePattern.
	isLaterFirst := aBoolean
]
