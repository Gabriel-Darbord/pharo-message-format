"
I am the parent of the tests that write messages in several languages. While one of them runs, all languages are loaded; then the image has its own data again.
"
Class {
	#name : 'MFTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'previousData'
	],
	#category : 'MessageFormat-Tests-Support',
	#package : 'MessageFormat-Tests',
	#tag : 'Support'
}

{ #category : 'testing' }
MFTestCase class >> isAbstract [

	^ self == MFTestCase
]

{ #category : 'accessing' }
MFTestCase class >> resources [

	^ { MFAllLanguages }
]

{ #category : 'accessing' }
MFTestCase >> data [

	^ MFAllLanguages current data
]

{ #category : 'accessing' }
MFTestCase >> locale: aString [

	^ self data localeNamed: aString
]

{ #category : 'running' }
MFTestCase >> runCase [

	previousData := MFLocaleData current.
	MFLocaleData current: self data.
	[ super runCase ] ensure: [ MFLocaleData current: previousData ]
]
