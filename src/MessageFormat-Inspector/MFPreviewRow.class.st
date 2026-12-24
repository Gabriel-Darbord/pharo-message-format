"
I am the text of a message in one language, with the errors that happened when it was written.
"
Class {
	#name : 'MFPreviewRow',
	#superclass : 'Object',
	#instVars : [
		'language',
		'text',
		'errors'
	],
	#category : 'MessageFormat-Inspector-Preview',
	#package : 'MessageFormat-Inspector',
	#tag : 'Preview'
}

{ #category : 'instance creation' }
MFPreviewRow class >> language: aName text: aString errors: aCollection [

	^ self new
		  setLanguage: aName text: aString errors: aCollection;
		  yourself
]

{ #category : 'accessing' }
MFPreviewRow >> errorText [
	"All errors in one line."

	^ '; ' join: (errors collect: [ :each | each description ])
]

{ #category : 'accessing' }
MFPreviewRow >> errors [

	^ errors
]

{ #category : 'accessing' }
MFPreviewRow >> language [

	^ language
]

{ #category : 'initialization' }
MFPreviewRow >> setLanguage: aName text: aString errors: aCollection [

	language := aName.
	text := aString.
	errors := aCollection
]

{ #category : 'accessing' }
MFPreviewRow >> text [

	^ text
]
