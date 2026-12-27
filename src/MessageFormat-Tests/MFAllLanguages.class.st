"
I hold the data of all languages for the tests. Loading them once for all tests takes a few seconds, and the data of the image stays as it was.
"
Class {
	#name : 'MFAllLanguages',
	#superclass : 'TestResource',
	#instVars : [
		'data'
	],
	#category : 'MessageFormat-Tests-Support',
	#package : 'MessageFormat-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
MFAllLanguages >> data [

	^ data
]

{ #category : 'running' }
MFAllLanguages >> setUp [

	super setUp.
	data := MFLocaleData on: MFLocaleData defaultDirectory.
	data
		loadAll;
		loadAllCalendars
]
