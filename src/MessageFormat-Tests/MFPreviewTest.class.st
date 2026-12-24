"
I check the preview of a message and the panes of the inspector. The panes are built without a window.
"
Class {
	#name : 'MFPreviewTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Inspector',
	#package : 'MessageFormat-Tests',
	#tag : 'Inspector'
}

{ #category : 'private' }
MFPreviewTest >> builder [

	^ SpPresenterBuilder new
		  application: SpApplication new;
		  yourself
]

{ #category : 'private' }
MFPreviewTest >> message: aString [

	^ MessageFormat locale: 'en' source: aString onError: [ ]
]

{ #category : 'tests' }
MFPreviewTest >> testBrokenMessage [

	| preview row |
	preview := MFPreview on: (self message: 'Hello {$name').
	self assert: preview valuesText equals: '{}'.
	row := preview rows first.
	self assert: row errorText equals: 'syntax-error at line 1, column 13: Expected }'
]

{ #category : 'tests' }
MFPreviewTest >> testCatalogs [

	| preview |
	preview := MFPreview on: self translations key: 'a'.
	self assert: preview languages equals: #( 'en' 'fr' ).
	self assert: (self textsOf: preview) equals: #( 'Hello name' 'Bonjour name' )
]

{ #category : 'tests' }
MFPreviewTest >> testErrorPane [

	| pane |
	pane := (self message: 'Hello
{$name' withInternalLineEndings) errors first inspectPlace: self builder.
	self assert: pane text equals: 'syntax-error at line 2, column 7: Expected }

{$name
      ^' withInternalLineEndings
]

{ #category : 'tests' }
MFPreviewTest >> testLanguageThatIsNotLoaded [

	| preview row |
	MFLocaleData current: ((MFLocaleData on: MFLocaleData defaultDirectory)
			 load: 'en';
			 yourself).
	preview := MFPreview on: (self message: 'Hello').
	preview languagesText: 'fr'.
	row := preview rows first.
	self assert: row text equals: ''.
	self assert: row errorText equals: 'The language fr is not loaded. Load it with: MFLocaleData current load: ''fr'''
]

{ #category : 'tests' }
MFPreviewTest >> testLanguages [

	| preview |
	preview := MFPreview on: (self message: '{$n :number}').
	self assert: preview languages first equals: 'en'.
	self assertCollection: preview languages includesAll: #( 'ar' 'fr' 'ja' ).
	self denyCollection: preview languages includesAny: #( 'fr-CA' 'root' ).
	preview languagesText: 'fr-CA, de-AT'.
	self assert: preview languages equals: #( 'fr-CA' 'de-AT' ).
	self assert: preview languagesText equals: 'fr-CA de-AT'
]

{ #category : 'tests' }
MFPreviewTest >> testMessagePane [

	| pane |
	pane := (self message: '{$n :number} {$who}') inspectLanguages: self builder.
	pane languagesInput text: 'en fr'.
	pane valuesInput text: '{"n": 1234.5, "who": "Ada"}'.
	self assert: (pane table items collect: [ :each | each text ] as: Array) equals: {
			'1,234.5 Ada'.
			('1{1}234,5 Ada' format: { (Character codePoint: 16r202F) }) }.
	self assert: pane status label equals: ''.
	pane valuesInput text: '{"n": '.
	self deny: pane status label equals: ''.
	self assert: pane table items first text equals: '1,234.5 Ada'
]

{ #category : 'tests' }
MFPreviewTest >> testSampleValues [

	| values |
	values := MFSampleValues of: (self message:
			           '.input {$n :number} .local $when = {$day :date} .local $twice = {$n} {{{$who} {$n} {$twice} {$when} {$total :currency currency=$code}}}')
			          message.
	self assert: values associations equals: {
			('n' -> 3).
			('day' -> '2026-03-04T15:06:07Z').
			('who' -> 'who').
			('total' -> 3).
			('code' -> 'code') }
]

{ #category : 'tests' }
MFPreviewTest >> testTranslationsPane [

	| pane |
	pane := self translations inspectMessages: self builder.
	self assert: pane keys items asArray equals: #( 'a' 'b' ).
	self assert: pane previewPresenter valuesInput text equals: '{"name":"name"}'.
	pane keys selectIndex: 2.
	self assert: pane previewPresenter valuesInput text equals: '{"n":3}'.
	self assert: (pane previewPresenter table items collect: [ :each | each text ] as: Array) equals: #( '3' '3' ).
	pane := self translations inspectProblems: self builder.
	self assert: (pane items collect: [ :each | each kind ] as: Array) equals: #( #'missing-message' )
]

{ #category : 'tests' }
MFPreviewTest >> testWrongValuesText [

	| preview |
	preview := MFPreview on: (self message: '{$n}').
	preview languagesText: 'en'.
	preview valuesText: '{"n": 5}'.
	self assert: preview problem equals: ''.
	preview valuesText: '[5]'.
	self assert: preview problem equals: 'The values are a JSON object, such as {"count": 3}'.
	self assert: (self textsOf: preview) equals: #( '5' )
]

{ #category : 'private' }
MFPreviewTest >> textsOf: aPreview [

	^ aPreview rows collect: [ :each | each text ]
]

{ #category : 'private' }
MFPreviewTest >> translations [

	^ (MFTranslations sourceLanguage: 'en')
		  language: 'fr' messages: { ('a' -> 'Bonjour {$name}') } asDictionary;
		  language: 'en' messages: {
				  ('a' -> 'Hello {$name}').
				  ('b' -> '{$n :integer}') } asDictionary;
		  yourself
]
