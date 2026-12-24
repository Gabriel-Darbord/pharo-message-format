"
I am all that comes out when a message is formatted: the text, its parts (MFPart), and the errors on the way. A message that has an error still has a text.

```
| result |
result := (MessageFormat locale: 'en' source: 'Hello {$name}!') resultFor: Dictionary new.
result errors first type
"""""">>> #'unresolved-variable'""""""
```
"
Class {
	#name : 'MFResult',
	#superclass : 'Object',
	#instVars : [
		'parts',
		'errors'
	],
	#category : 'MessageFormat-Core-Results',
	#package : 'MessageFormat-Core',
	#tag : 'Results'
}

{ #category : 'instance creation' }
MFResult class >> parts: aCollection errors: anotherCollection [

	^ self new
		  setParts: aCollection errors: anotherCollection;
		  yourself
]

{ #category : 'accessing' }
MFResult >> errors [
	"The errors in the order in which they happened. They were not signaled."

	^ errors
]

{ #category : 'testing' }
MFResult >> hasErrors [

	^ errors isNotEmpty
]

{ #category : 'accessing' }
MFResult >> parts [

	^ parts
]

{ #category : 'printing' }
MFResult >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self text;
		nextPut: $)
]

{ #category : 'initialization' }
MFResult >> setParts: aCollection errors: anotherCollection [

	parts := aCollection.
	errors := anotherCollection
]

{ #category : 'accessing' }
MFResult >> text [

	^ String streamContents: [ :stream | parts do: [ :each | stream nextPutAll: each text ] ]
]
