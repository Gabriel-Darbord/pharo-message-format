"
I am one thing that MFCatalogCheck found in a catalog: the language, the key, my kind and a description.

These kinds mean that a text is wrong or lost:

- `missing-message`: the source language has the key, this one does not;
- `broken-message`: the source has an error, and `cause` knows its place;
- `unknown-variable`: the message reads a value that the source language does not read, so the program may not give it;
- `missing-variable`: the source language writes a value in its text, and this message does not read it. A value that only chooses a variant, such as the gender of a person, may be of no use in another language;
- `unknown-function`: the program has no such function;
- `unknown-markup` and `missing-markup`: the same for markup such as `{#link}`.

These are only hints:

- `extra-message`: the source language does not have the key;
- `missing-plural`: the language has another plural form for some numbers, and the message has no variant for it;
- `unused-plural`: a variant for a plural form that the language does not have.
"
Class {
	#name : 'MFCatalogProblem',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'language',
		'key',
		'description',
		'cause'
	],
	#category : 'MessageFormat-Catalogs-Checking',
	#package : 'MessageFormat-Catalogs',
	#tag : 'Checking'
}

{ #category : 'accessing' }
MFCatalogProblem >> cause [
	"The MFMessageError of a broken message, or nil."

	^ cause
]

{ #category : 'accessing' }
MFCatalogProblem >> description [
	"What is wrong, in one sentence."

	^ description
]

{ #category : 'testing' }
MFCatalogProblem >> isHint [
	"Whether the texts are right all the same."

	^ #( #'extra-message' #'missing-plural' #'unused-plural' ) includes: kind
]

{ #category : 'accessing' }
MFCatalogProblem >> key [

	^ key
]

{ #category : 'accessing' }
MFCatalogProblem >> kind [

	^ kind
]

{ #category : 'accessing' }
MFCatalogProblem >> language [

	^ language
]

{ #category : 'printing' }
MFCatalogProblem >> printOn: aStream [

	aStream
		nextPutAll: language;
		space;
		nextPutAll: key;
		space;
		nextPutAll: kind;
		nextPutAll: ': ';
		nextPutAll: description.
	cause ifNotNil: [
		aStream
			cr;
			nextPutAll: cause excerpt ]
]

{ #category : 'initialization' }
MFCatalogProblem >> setCause: aMessageError [

	cause := aMessageError
]

{ #category : 'initialization' }
MFCatalogProblem >> setKind: aSymbol language: aName key: aKey description: aString [

	kind := aSymbol.
	language := aName.
	key := aKey.
	description := aString
]
