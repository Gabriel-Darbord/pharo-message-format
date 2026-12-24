"
I am markup of a message, such as `{#link to=home}` or `{/link}`. I add nothing to the string. A program that shows links or colours finds me among the parts and does what my name and options say.

```
((MessageFormat locale: 'en' source: '{#b}Now{/b}') resultFor: Dictionary new) parts first kind
"""""">>> #open""""""
```
"
Class {
	#name : 'MFMarkupPart',
	#superclass : 'MFPart',
	#instVars : [
		'kind',
		'name',
		'options'
	],
	#category : 'MessageFormat-Core-Results',
	#package : 'MessageFormat-Core',
	#tag : 'Results'
}

{ #category : 'initialization' }
MFMarkupPart >> initialize [

	super initialize.
	type := #markup.
	value := ''
]

{ #category : 'testing' }
MFMarkupPart >> isMarkup [

	^ true
]

{ #category : 'accessing' }
MFMarkupPart >> kind [
	"#open, #close or #standalone."

	^ kind
]

{ #category : 'accessing' }
MFMarkupPart >> kind: aSymbol [

	kind := aSymbol
]

{ #category : 'accessing' }
MFMarkupPart >> name [

	^ name
]

{ #category : 'accessing' }
MFMarkupPart >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MFMarkupPart >> options [
	"The values of my options by name."

	^ options
]

{ #category : 'accessing' }
MFMarkupPart >> options: aDictionary [

	options := aDictionary
]

{ #category : 'printing' }
MFMarkupPart >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		print: kind;
		space;
		print: name;
		nextPut: $)
]
