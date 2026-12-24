"
I am the sample program: the ten messages of the directory `examples`, in six languages, beside what the npm package `messageformat` and `Intl` write.

`examples/messages` has the catalogs and `examples/values.json` the values. `test-data/sample.json` has the answers of the two others, written by `checks/sample.mjs`. I need the data of the six languages.

This writes the page `docs/sample.md` again:

```smalltalk
sample := MFSample in: 'pharo-message-format' asFileReference.
sample translations loadLanguages.
sample writePage
```
"
Class {
	#name : 'MFSample',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'translations',
		'answers'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'instance creation' }
MFSample class >> in: aDirectory [
	"aDirectory is a copy of the repository."

	^ self new
		  setDirectory: aDirectory asFileReference;
		  yourself
]

{ #category : 'accessing' }
MFSample >> cases [

	^ answers at: 'cases'
]

{ #category : 'comparing' }
MFSample >> casesWithoutIntl [
	"The cases whose text does not have the values as Intl writes them."

	^ self cases reject: [ :each |
			  | text |
			  text := self textFor: each.
			  (each at: 'intl') allSatisfy: [ :value | text includesSubstring: value ] ]
]

{ #category : 'comparing' }
MFSample >> differences [
	"The answers of messageformat that are not my own text."

	^ self cases reject: [ :each | (self textFor: each) = (each at: 'messageformat') ]
]

{ #category : 'writing' }
MFSample >> introduction [

	^ '# Ten messages in six languages

`MFSample` writes this page. Do not change it by hand.

The messages are in [examples/messages](../examples/messages), and the values in [examples/values.json](../examples/values.json). The author of the library wrote the translations, and no native speaker has read them.

- "This library" has the data of CLDR 49.1.
- "messageformat" is the npm package [messageformat](https://www.npmjs.com/package/messageformat) {1}, which writes numbers and dates with `Intl`.
- "Intl" is what `Intl` of Node {2} writes for the values alone, with ICU {3}.

The texts also have marks of the writing direction around values. The page leaves them out, because one cannot see them. `MFSampleTest` compares the texts with these marks, and explains the only two differences, both in `meeting.start`:

- English: CLDR writes a narrow space (U+202F) between the time and PM. Node replaces it with a plain space.
- Hindi: this library writes the part of the day, शाम, and Node writes "pm". CLDR gives two answers for the hours of a language: the preferred one, and a list of the allowed ones, the best first. The standard asks for the first of the list, and `Intl` uses the preferred one.

To make the page again:

```bash
npm ci --prefix checks
node checks/sample.mjs > test-data/sample.json
```

Then evaluate in an image that has the tests:

```smalltalk
sample := MFSample in: ''pharo-message-format'' asFileReference.
sample translations loadLanguages.
sample writePage
```' withUnixLineEndings format: {
		  (answers at: 'messageformat').
		  (answers at: 'node').
		  (answers at: 'icu') }
]

{ #category : 'writing' }
MFSample >> page [
	"The text of `docs/sample.md`."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: self introduction;
				  lf.
			  #( 'en' 'fr' 'ar' 'hi' 'pl' 'ja' ) do: [ :each | self writeLanguage: each on: stream ] ]
]

{ #category : 'writing' }
MFSample >> pageFile [

	^ directory / 'docs' / 'sample.md'
]

{ #category : 'writing' }
MFSample >> plain: aString [
	"The text without the marks of the writing direction, which a page would hide."

	^ aString reject: [ :each | #( 16r200E 16r200F 16r2066 16r2067 16r2068 16r2069 ) includes: each asInteger ]
]

{ #category : 'writing' }
MFSample >> plainValue: aValue [
	"The value as a person writes it, without an exponent."

	^ aValue isNumber
		  ifTrue: [ (MFDecimal from: aValue) plainText ]
		  ifFalse: [ aValue ]
]

{ #category : 'initialization' }
MFSample >> setDirectory: aDirectory [

	directory := aDirectory.
	translations := MFTranslations on: directory / 'examples' / 'messages' sourceLanguage: 'en'.
	answers := STONJSON fromString: (directory / 'test-data' / 'sample.json') contents
]

{ #category : 'comparing' }
MFSample >> textFor: anAnswer [
	"My own text for the message and the values of an answer."

	^ (translations language: (anAnswer at: 'language')) format: (anAnswer at: 'key') with: (anAnswer at: 'values')
]

{ #category : 'accessing' }
MFSample >> translations [

	^ translations
]

{ #category : 'writing' }
MFSample >> writeCase: aCase on: aStream [

	aStream
		nextPutAll: '| `';
		nextPutAll: (aCase at: 'key');
		nextPutAll: '` | '.
	(aCase at: 'values') values do: [ :each | aStream nextPutAll: (self plainValue: each) ] separatedBy: [ aStream nextPutAll: ', ' ].
	aStream
		nextPutAll: ' | ';
		nextPutAll: (self plain: (self textFor: aCase));
		nextPutAll: ' | ';
		nextPutAll: (self plain: (aCase at: 'messageformat'));
		nextPutAll: ' | '.
	(aCase at: 'intl') do: [ :each | aStream nextPutAll: (self plain: each) ] separatedBy: [ aStream nextPutAll: ' · ' ].
	aStream
		nextPutAll: ' |';
		lf
]

{ #category : 'writing' }
MFSample >> writeLanguage: aName on: aStream [

	aStream
		lf;
		nextPutAll: '## ';
		nextPutAll: aName;
		lf;
		lf;
		nextPutAll: '| Message | Values | This library | messageformat | Intl |';
		lf;
		nextPutAll: '| --- | --- | --- | --- | --- |';
		lf.
	self cases select: [ :each | (each at: 'language') = aName ] thenDo: [ :each | self writeCase: each on: aStream ]
]

{ #category : 'writing' }
MFSample >> writePage [

	self pageFile writeStreamDo: [ :stream |
			stream
				truncate;
				nextPutAll: self page ]
]
