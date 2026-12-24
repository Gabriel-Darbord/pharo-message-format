"
I am the name of a function and its options, such as `:number minimumFractionDigits=2`. MFFunctionRegistry finds the function that I name.
"
Class {
	#name : 'MFFunctionReference',
	#superclass : 'MFNode',
	#instVars : [
		'name',
		'options'
	],
	#category : 'MessageFormat-Core-Model',
	#package : 'MessageFormat-Core',
	#tag : 'Model'
}

{ #category : 'instance creation' }
MFFunctionReference class >> name: aString options: aCollection [

	^ self new
		  name: aString;
		  options: aCollection;
		  yourself
]

{ #category : 'visiting' }
MFFunctionReference >> acceptVisitor: aVisitor [

	^ aVisitor visitFunctionReference: self
]

{ #category : 'initialization' }
MFFunctionReference >> initialize [

	super initialize.
	options := #(  )
]

{ #category : 'accessing' }
MFFunctionReference >> name [

	^ name
]

{ #category : 'accessing' }
MFFunctionReference >> name: aString [

	name := aString
]

{ #category : 'accessing' }
MFFunctionReference >> optionAt: aString [
	"The node of the value of an option, or nil."

	^ options
		  detect: [ :each | each name = aString ]
		  ifFound: [ :option | option value ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
MFFunctionReference >> options [

	^ options
]

{ #category : 'accessing' }
MFFunctionReference >> options: aCollection [

	options := aCollection
]
