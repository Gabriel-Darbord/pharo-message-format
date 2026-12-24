"
I am a mark of the program in the text, such as `{#link}`, `{/link}` and `{#br /}`: my kind is `#open`, `#close` or `#standalone`. I write nothing in a string. A program finds me in the parts of the result, and makes a link, a colour or a tag of me.
"
Class {
	#name : 'MFMarkup',
	#superclass : 'MFNode',
	#instVars : [
		'kind',
		'name',
		'options',
		'attributes'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'visiting' }
MFMarkup >> acceptVisitor: aVisitor [

	^ aVisitor visitMarkup: self
]

{ #category : 'accessing' }
MFMarkup >> attributes [

	^ attributes
]

{ #category : 'accessing' }
MFMarkup >> attributes: aCollection [

	attributes := aCollection
]

{ #category : 'initialization' }
MFMarkup >> initialize [

	super initialize.
	options := #(  ).
	attributes := #(  )
]

{ #category : 'testing' }
MFMarkup >> isClose [

	^ kind = #close
]

{ #category : 'testing' }
MFMarkup >> isOpen [

	^ kind = #open
]

{ #category : 'testing' }
MFMarkup >> isStandalone [

	^ kind = #standalone
]

{ #category : 'accessing' }
MFMarkup >> kind [

	^ kind
]

{ #category : 'accessing' }
MFMarkup >> kind: aSymbol [

	kind := aSymbol
]

{ #category : 'accessing' }
MFMarkup >> name [

	^ name
]

{ #category : 'accessing' }
MFMarkup >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MFMarkup >> options [

	^ options
]

{ #category : 'accessing' }
MFMarkup >> options: aCollection [

	options := aCollection
]
