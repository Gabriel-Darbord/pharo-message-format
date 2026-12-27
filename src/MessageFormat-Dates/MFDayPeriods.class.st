"
I know what a language says for the parts of the day: AM and PM, or finer ones such as ""in the morning"", which need rules for the hours.
"
Class {
	#name : 'MFDayPeriods',
	#superclass : 'Object',
	#instVars : [
		'names',
		'rules'
	],
	#category : 'MessageFormat-Dates-Formats',
	#package : 'MessageFormat-Dates',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
MFDayPeriods class >> for: aLocale [

	^ aLocale at: #dayPeriods ifAbsentPut: [
			  self new
				  setLocale: aLocale;
				  yourself ]
]

{ #category : 'private' }
MFDayPeriods >> is: aHour from: start before: end [
	"The night can go over midnight."

	^ start < end
		  ifTrue: [ aHour >= start and: [ aHour < end ] ]
		  ifFalse: [ aHour >= start or: [ aHour < end ] ]
]

{ #category : 'accessing' }
MFDayPeriods >> nameAt: aHour isExact: aBoolean [
	"The name of CLDR for the part of the day, such as `morning1`, or nil when the language has no rules. aBoolean says that no minute was lost, so that 12 is noon. ICU never writes midnight, because nobody knows to which day it belongs, and neither do I."

	(aBoolean and: [ aHour = 12 and: [ rules includesKey: 'noon' ] ]) ifTrue: [ ^ 'noon' ].
	rules keysAndValuesDo: [ :name :hours |
		(hours size = 2 and: [ self is: aHour from: hours first before: hours last ]) ifTrue: [ ^ name ] ].
	^ nil
]

{ #category : 'initialization' }
MFDayPeriods >> setLocale: aLocale [
	"The rules of a language serve all its scripts, so the language comes before the root."

	| all name |
	names := ((aLocale sectionAt: 'dates') at: 'periods') at: 'format'.
	all := aLocale data supplementalAt: 'periods'.
	name := ((aLocale parentNames copyWithout: 'root') copyWith: aLocale fullId language)
		        detect: [ :each | all includesKey: each ]
		        ifNone: [ 'root' ].
	rules := all at: name ifAbsent: [ Dictionary new ]
]

{ #category : 'accessing' }
MFDayPeriods >> textFor: aNameOrNil hour: aHour width: aWidth [
	"The words for the part of the day, or else the ones for before and after noon."

	| texts |
	texts := names at: aWidth.
	^ texts at: aNameOrNil ifAbsent: [
			  texts at: (aHour < 12
					   ifTrue: [ 'am' ]
					   ifFalse: [ 'pm' ]) ]
]
