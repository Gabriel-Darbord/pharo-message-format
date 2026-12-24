"
I am `:date`. My options are `fields` and `length`, with the values of `dateFields` and `dateLength`, and the ones that all functions for dates have, see MFDateTimeFunction. A time alone has no date, so I refuse it.

```
(MessageFormat locale: 'en' source: 'Closed on {$day :date fields=month-day-weekday length=long}.')
	format: { 'day' -> (Date year: 2026 month: 12 day: 25) } asDictionary
"""""">>> 'Closed on Friday, December 25.'""""""
```
"
Class {
	#name : 'MFDateFunction',
	#superclass : 'MFDateTimeFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFDateFunction class >> standardName [

	^ 'date'
]

{ #category : 'accessing' }
MFDateFunction >> allowedValues [

	^ {
		  ('fields' -> self dateFields).
		  ('length' -> #( 'long' 'medium' 'short' )) } asDictionary
]

{ #category : 'accessing' }
MFDateFunction >> newOptions [

	^ MFDateOptions new
		  fields: 'year-month-day';
		  yourself
]

{ #category : 'private' }
MFDateFunction >> readHoursInto: settings from: aCall [
	"The standard has no option `hour12` for a date."

	
]

{ #category : 'accessing' }
MFDateFunction >> setters [

	^ {
		  ('fields' -> #fields:).
		  ('length' -> #length:) } asDictionary
]
