"
I collect the options of each function and each markup of a message, one collection for each, to look for names that are there twice.
"
Class {
	#name : 'MFOptionListCollector',
	#superclass : 'MFNodeVisitor',
	#instVars : [
		'optionLists'
	],
	#category : 'MessageFormat-Core-Visitors',
	#package : 'MessageFormat-Core',
	#tag : 'Visitors'
}

{ #category : 'instance creation' }
MFOptionListCollector class >> on: aNode [

	| collector |
	collector := self new.
	collector visit: aNode.
	^ collector
]

{ #category : 'initialization' }
MFOptionListCollector >> initialize [

	super initialize.
	optionLists := OrderedCollection new
]

{ #category : 'accessing' }
MFOptionListCollector >> optionLists [

	^ optionLists
]

{ #category : 'visiting' }
MFOptionListCollector >> visitFunctionReference: aFunctionReference [

	optionLists add: aFunctionReference options
]

{ #category : 'visiting' }
MFOptionListCollector >> visitMarkup: aMarkup [

	optionLists add: aMarkup options
]
