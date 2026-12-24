"
I am a message in several languages with sample values, for the panes of the inspector and for tools of your own. The values are a JSON text, because this is what a person can type, and they stay data. I leave out the marks of the writing direction, which the widgets of Pharo show as boxes.

```
| preview |
preview := MFPreview on: (MessageFormat locale: 'en' source: '{$count :integer} files').
preview valuesText: '{""count"": 1200}'.
(preview rows collect: [ :row | row text ]) first
"">>> '1,200 files'""
```
"
Class {
	#name : 'MFPreview',
	#superclass : 'Object',
	#instVars : [
		'messageBlock',
		'languages',
		'values',
		'problem'
	],
	#category : 'MessageFormat-Inspector-Preview',
	#package : 'MessageFormat-Inspector',
	#tag : 'Preview'
}

{ #category : 'instance creation' }
MFPreview class >> on: aMessageFormat [
	"The same message with the numbers and dates of each language that is loaded. Regions are left out, because `fr` brings many."

	| data own loaded |
	data := aMessageFormat locale data.
	own := aMessageFormat locale name.
	loaded := data loadedNames reject: [ :each | each = 'root' or: [ each = own or: [ each includes: $- ] ] ].
	^ self new
		  setMessage: aMessageFormat message
		  languages: { own } , loaded
		  messageBlock: [ :language | aMessageFormat inLanguage: (data localeNamed: language) ];
		  yourself
]

{ #category : 'instance creation' }
MFPreview class >> on: aTranslations key: aKey [
	"The message of the key in each language that has a catalog, the source language first."

	| source |
	source := aTranslations sourceLanguage.
	^ self new
		  setMessage: ((aTranslations language: source) messageAt: aKey) message
		  languages: { source } , (aTranslations languages copyWithout: source)
		  messageBlock: [ :language | (aTranslations language: language) messageAt: aKey ];
		  yourself
]

{ #category : 'accessing' }
MFPreview >> languages [

	^ languages
]

{ #category : 'accessing' }
MFPreview >> languagesText [
	"The names with a space between them."

	^ ' ' join: languages
]

{ #category : 'accessing' }
MFPreview >> languagesText: aString [

	languages := (aString substrings: ' ,;') asArray
]

{ #category : 'accessing' }
MFPreview >> problem [
	"What is wrong with the text of the values, or an empty text."

	^ problem
]

{ #category : 'private' }
MFPreview >> rowFor: aLanguage [
	"A language that is not loaded has a row too: its error says how to load it."

	^ [
	  | message result |
	  message := (messageBlock value: aLanguage) copy.
	  message isolatesDirections: false.
	  result := message resultFor: values.
	  MFPreviewRow language: aLanguage text: result text errors: result errors ]
		  on: MFError
		  do: [ :error | MFPreviewRow language: aLanguage text: '' errors: { error } ]
]

{ #category : 'accessing' }
MFPreview >> rows [
	"A MFPreviewRow for each language."

	^ languages collect: [ :each | self rowFor: each ]
]

{ #category : 'initialization' }
MFPreview >> setMessage: aMessageOrNil languages: aCollection messageBlock: aBlock [
	"A message with a mistake in its source has no tree, and needs no values."

	languages := aCollection.
	messageBlock := aBlock.
	problem := ''.
	values := aMessageOrNil ifNil: [ Dictionary new ] ifNotNil: [ :message | MFSampleValues of: message ]
]

{ #category : 'accessing' }
MFPreview >> valuesText [

	^ STONJSON toString: values
]

{ #category : 'accessing' }
MFPreview >> valuesText: aString [
	"While a person types, the text is often no JSON yet. I then keep the values that I have."

	| read |
	problem := ''.
	read := [ STONJSON fromString: aString ]
		        on: STONReaderError
		        do: [ :error | ^ problem := error messageText ].
	read isDictionary
		ifTrue: [ values := read ]
		ifFalse: [ problem := 'The values are a JSON object, such as {"count": 3}' ]
]
