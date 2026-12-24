"
I run the examples of all class comments and of the pages of the repository: see MFDocumentExample. I also look for links in the pages that lead to no file.
"
Class {
	#name : 'MFDocumentationTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Documentation',
	#package : 'MessageFormat-Tests',
	#tag : 'Documentation'
}

{ #category : 'private' }
MFDocumentationTest >> assertExamples: aCollection [

	aCollection do: [ :each | each failure ifNotNil: [ :failure | self fail: failure ] ]
]

{ #category : 'private' }
MFDocumentationTest >> classes [

	^ (self class environment allClasses select: [ :each | each package name beginsWith: 'MessageFormat-' ]) sorted: #name ascending
]

{ #category : 'private' }
MFDocumentationTest >> pages [
	"The pages in Markdown of the repository, for a reader of the library."

	| repository |
	repository := MFLocaleData defaultDirectory parent.
	^ { (repository / 'README.md') } , (repository / 'docs' filesMatching: '*.md')
]

{ #category : 'tests' }
MFDocumentationTest >> testClassComments [

	self assertExamples: (self classes flatCollect: [ :each | MFDocumentExample allIn: each comment place: each name ])
]

{ #category : 'tests' }
MFDocumentationTest >> testLinks [
	"A link to a file of the repository leads to one."

	self pages do: [ :page |
			page contents regex: '\]\([^)#: ]+[)#]' matchesDo: [ :link |
					| target |
					target := page parent resolvePath: (Path from: (link copyFrom: 3 to: link size - 1)).
					self assert: target exists description: ('{1} has {2}' format: {
								 page basename.
								 link }) ] ]
]

{ #category : 'tests' }
MFDocumentationTest >> testPages [

	self assertExamples: (self pages flatCollect: [ :each | MFDocumentExample allIn: each contents place: each basename ])
]
