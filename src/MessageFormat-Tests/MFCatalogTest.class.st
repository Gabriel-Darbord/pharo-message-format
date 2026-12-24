"
I check how a file of messages is read.
"
Class {
	#name : 'MFCatalogTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Catalogs',
	#package : 'MessageFormat-Tests',
	#tag : 'Catalogs'
}

{ #category : 'private' }
MFCatalogTest >> assertFile: aString named: aName fails: anExcerpt [

	self
		should: [ self read: aString named: aName ]
		raise: MFCatalogError
		whoseDescriptionIncludes: anExcerpt
		description: 'The file cannot be used'
]

{ #category : 'private' }
MFCatalogTest >> read: aString named: aName [

	| file |
	file := FileSystem memory root / aName.
	file writeStreamEncoded: 'utf8' do: [ :stream | stream nextPutAll: aString ].
	^ MFCatalog readFrom: file
]

{ #category : 'tests' }
MFCatalogTest >> testGroupsAndNotes [

	| catalog |
	catalog := self
		           read: '{"@about": "The main window", "a": "1", "mail": {"@new": 3, "new": "Été", "old": {"x": "2"}}}'
		           named: 'fr.json'.
	self assert: catalog language equals: 'fr'.
	self assert: catalog keys equals: #( 'a' 'mail.new' 'mail.old.x' ).
	self assert: (catalog sourceAt: 'mail.new' ifAbsent: [ nil ]) equals: 'Été'.
	self assert: (catalog sourceAt: 'mail' ifAbsent: [ nil ]) equals: nil
]

{ #category : 'tests' }
MFCatalogTest >> testLanguageOfFile [

	self assert: (self read: '{}' named: 'pt_br.json') language equals: 'pt-BR'
]

{ #category : 'tests' }
MFCatalogTest >> testLines [

	| catalog |
	catalog := self read: '{"a": ["one", "", "two"]}' named: 'en.json'.
	self assert: (catalog sourceAt: 'a' ifAbsent: [ nil ]) equals: 'one

two' withUnixLineEndings
]

{ #category : 'tests' }
MFCatalogTest >> testWrongFiles [

	self assertFile: '{"a" 1}' named: 'en.json' fails: 'en.json is not a JSON file'.
	self assertFile: '[1]' named: 'en.json' fails: 'en.json has no JSON object'.
	self assertFile: '{"a": {"b": 1}}' named: 'en.json' fails: 'The value of a.b is neither'.
	self assertFile: '{"a": ["b", 1]}' named: 'en.json' fails: 'The value of a is neither'.
	self assertFile: '{"a": {"b": "1"}, "a.b": "2"}' named: 'en.json' fails: 'The key a.b is there twice'
]
