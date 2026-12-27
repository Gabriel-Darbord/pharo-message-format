"
I read for which skeletons a language has a pattern of a calendar itself, from its file in the XML of CLDR. cldr-json does not tell them from the ones that the calendar gets from the generic calendar. The difference counts when two patterns are equally near to what was asked for: then the one of the calendar wins.

```
(MFCalendarSkeletonsReader new
	source: '<calendars><calendar type=""hebrew""><dateTimeFormats><availableFormats><dateFormatItem id=""yyyyM"">M y</dateFormatItem></availableFormats></dateTimeFormats></calendar></calendars>';
	skeletons) at: 'hebrew'
"">>> #( 'yyyyM' ) asSet""
```
"
Class {
	#name : 'MFCalendarSkeletonsReader',
	#superclass : 'MFLocaleXMLReader',
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'accessing' }
MFCalendarSkeletonsReader >> partName [

	^ 'calendars'
]

{ #category : 'reading' }
MFCalendarSkeletonsReader >> skeletons [
	"For each calendar a set."

	| result |
	result := Dictionary new.
	self elementsDo: [ :elements :text |
			(elements last key = 'dateFormatItem' and: [ text ~= self inheritedMark and: [ self isInReleases: elements ] ]) ifTrue: [
				(result at: (elements first value at: 'type') ifAbsentPut: [ Set new ]) add: (elements last value at: 'id') ] ].
	^ result
]
