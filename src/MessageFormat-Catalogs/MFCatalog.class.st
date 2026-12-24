"
I am the messages of one language: the source of each message by its key.

I read a JSON file. The keys can be in groups, and a dot then joins the names. A long message can be an array of lines. A key that starts with `@` is a note for the translator, and I skip it:

```
{
  ""mail"": {
    ""title"": ""Mail"",
    ""@new"": ""Below the title of the window"",
    ""new"": [
      "".input {$count :number}"",
      "".match $count"",
      ""one {{{$count} new message}}"",
      ""*   {{{$count} new messages}}""
    ]
  }
}
```

The keys of this file are `mail.title` and `mail.new`.

```
(MFCatalog language: 'fr' messages: { 'mail' -> { 'title' -> 'Courrier' } asDictionary } asDictionary) sourceAt: 'mail.title' ifAbsent: [ '' ]
"">>> 'Courrier'""
```
"
Class {
	#name : 'MFCatalog',
	#superclass : 'Object',
	#instVars : [
		'language',
		'messages'
	],
	#category : 'MessageFormat-Catalogs-Catalogs',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Catalogs'
}

{ #category : 'instance creation' }
MFCatalog class >> language: aName messages: aDictionary [
	"The dictionary can have dictionaries in it, and arrays of lines, as a file does."

	^ self new
		  setLanguage: aName;
		  addAll: aDictionary prefix: '';
		  yourself
]

{ #category : 'instance creation' }
MFCatalog class >> readFrom: aFileReference [
	"The name of the file says the language: `pt-BR.json`."

	| tree |
	tree := [ STONJSON fromString: (aFileReference readStreamEncoded: 'utf8' do: [ :stream | stream contents ]) ]
		        on: STONReaderError
		        do: [ :error |
				        MFCatalogError signal: ('{1} is not a JSON file: {2}' format: {
							         aFileReference basename.
							         error messageText }) ].
	tree isDictionary ifFalse: [ MFCatalogError signal: aFileReference basename , ' has no JSON object' ].
	^ [ self language: aFileReference basenameWithoutExtension messages: tree ]
		  on: MFCatalogError
		  do: [ :error |
				  MFCatalogError signal: ('{1}: {2}' format: {
							   aFileReference basename.
							   error messageText }) ]
]

{ #category : 'initialization' }
MFCatalog >> addAll: aDictionary prefix: aString [

	aDictionary keysAndValuesDo: [ :key :value | (key beginsWith: '@') ifFalse: [ self addValue: value at: aString , key ] ]
]

{ #category : 'initialization' }
MFCatalog >> addValue: aValue at: aKey [
	"A text, an array of lines, or a group of messages."

	aValue isDictionary ifTrue: [ ^ self addAll: aValue prefix: aKey , '.' ].
	(messages includesKey: aKey) ifTrue: [ MFCatalogError signal: ('The key {1} is there twice' format: { aKey }) ].
	messages at: aKey put: (self textFrom: aValue at: aKey)
]

{ #category : 'initialization' }
MFCatalog >> initialize [

	super initialize.
	messages := Dictionary new
]

{ #category : 'accessing' }
MFCatalog >> keys [
	"The keys of all messages, sorted."

	^ messages keys sorted
]

{ #category : 'accessing' }
MFCatalog >> language [
	"The name of my language, as `pt-BR`."

	^ language
]

{ #category : 'printing' }
MFCatalog >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: language;
		nextPutAll: ', ';
		print: messages size;
		nextPutAll: ' messages)'
]

{ #category : 'initialization' }
MFCatalog >> setLanguage: aName [

	language := (MFLocaleId from: aName) name
]

{ #category : 'accessing' }
MFCatalog >> sourceAt: aKey ifAbsent: aBlock [
	"The source of a message, in the syntax of MessageFormat 2."

	^ messages at: aKey ifAbsent: aBlock
]

{ #category : 'initialization' }
MFCatalog >> textFrom: aValue at: aKey [

	aValue isString ifTrue: [ ^ aValue ].
	(aValue isArray and: [ aValue allSatisfy: [ :each | each isString ] ]) ifFalse: [
		MFCatalogError signal: ('The value of {1} is neither a text nor an array of lines' format: { aKey }) ].
	^ Character lf join: aValue
]
