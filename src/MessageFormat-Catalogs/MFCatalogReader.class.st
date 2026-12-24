"
I read the JSON of a catalog file, and am stricter than my superclass:

- A key that stands twice in one group is an error, because one of the two messages would be lost.
- Nothing can follow the end of the object.
- Objects of a class and references, which STON adds to JSON, are errors: a file of a translator holds only text.

```
(MFCatalogReader on: '{""a"": ""x""}' readStream) readAll at: 'a'
"">>> 'x'""
```
"
Class {
	#name : 'MFCatalogReader',
	#superclass : 'STONReader',
	#category : 'MessageFormat-Catalogs-Catalogs',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Catalogs'
}

{ #category : 'parsing' }
MFCatalogReader >> parseMapDo: aBlock [

	| keys |
	keys := Set new.
	super parseMapDo: [ :key :value |
			key isString ifFalse: [ self error: 'a key is not a text' ].
			(keys includes: key) ifTrue: [ MFCatalogError signal: ('The key {1} is there twice in the same group' format: { key }) ].
			keys add: key.
			aBlock value: key value: value ]
]

{ #category : 'parsing' }
MFCatalogReader >> parseObject [

	^ self error: 'invalid input'
]

{ #category : 'parsing-internal' }
MFCatalogReader >> parseReference [

	^ self error: 'invalid input'
]

{ #category : 'reading' }
MFCatalogReader >> readAll [
	"The object that the whole text stands for."

	| tree |
	tree := self next.
	self consumeWhitespace.
	self atEnd ifFalse: [ self error: 'there is more text after the end' ].
	^ tree
]
