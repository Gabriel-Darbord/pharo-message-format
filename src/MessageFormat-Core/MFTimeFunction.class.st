"
I am `:time`. My options are `precision` (`hour`, `minute`, `second`) and `timeZoneStyle` (`long`, `short`), and the ones that all functions for dates have, see MFDateTimeFunction. A date alone is written as midnight.

```
(MessageFormat locale: 'de' source: '{$start :time}')
	format: { 'start' -> (Time hour: 9 minute: 30 second: 0) } asDictionary
"""""">>> '09:30'""""""
```
"
Class {
	#name : 'MFTimeFunction',
	#superclass : 'MFDateTimeFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFTimeFunction class >> standardName [

	^ 'time'
]

{ #category : 'testing' }
MFTimeFunction >> acceptsMoment: aMoment [

	^ true
]

{ #category : 'accessing' }
MFTimeFunction >> allowedValues [

	^ {
		  ('precision' -> #( 'hour' 'minute' 'second' )).
		  ('timeZoneStyle' -> #( 'long' 'short' )) } asDictionary
]

{ #category : 'accessing' }
MFTimeFunction >> newOptions [

	^ MFDateOptions new
		  precision: #minute;
		  yourself
]

{ #category : 'accessing' }
MFTimeFunction >> setters [

	^ {
		  ('precision' -> #precision:).
		  ('timeZoneStyle' -> #zoneStyle:) } asDictionary
]
