"
I read one part of the file that a language has in the XML of CLDR. My subclasses say which part, and what to take from it. The files of cldr-json serve for all the rest.

A file has only what it says itself. A value `↑↑↑` is the one of the parent, an element with an alias is the one of another place, and a value that CLDR calls provisional or unconfirmed is not in its releases for software.
"
Class {
	#name : 'MFLocaleXMLReader',
	#superclass : 'Object',
	#instVars : [
		'source'
	],
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'private' }
MFLocaleXMLReader >> attributesIn: aString [
	"The attributes of one element, such as `type='range' draft='contributed'`."

	| result stream name |
	result := Dictionary new.
	stream := aString readStream.
	[
		name := (stream upTo: $=) trimBoth.
		stream atEnd ] whileFalse: [ result at: name put: (stream upTo: stream next) ].
	^ result
]

{ #category : 'private' }
MFLocaleXMLReader >> elementsDo: aBlock [
	"Evaluate aBlock with each element that has no other element in it: with the elements around it and itself, as associations of a name and attributes, and with its text."

	| stream open isLeaf text tag |
	stream := (source readStream
		           upToAll: '<' , self partName , '>';
		           upToAll: '</' , self partName , '>') readStream.
	open := OrderedCollection new.
	isLeaf := false.
	[
		text := stream upTo: $<.
		stream atEnd ] whileFalse: [
			(stream peekFor: $!)
				ifTrue: [ stream upToAll: '-->' ]
				ifFalse: [
						tag := stream upTo: $>.
						tag first = $/ ifFalse: [
								| name |
								name := tag copyUpTo: Character space.
								open add: (name copyWithout: $/) -> (self attributesIn: (tag allButFirst: name size)).
								isLeaf := true ].
						(tag first = $/ or: [ tag last = $/ ]) ifTrue: [
								isLeaf ifTrue: [ aBlock value: open value: text ].
								isLeaf := false.
								open removeLast ] ] ]
]

{ #category : 'private' }
MFLocaleXMLReader >> inheritedMark [
	"The value that stands for the one of the parent: three arrows up."

	^ String new: 3 withAll: (Character value: 16r2191)
]

{ #category : 'testing' }
MFLocaleXMLReader >> isInReleases: elements [
	"cldr-json, and the data of ICU, have only what is approved or contributed."

	^ elements noneSatisfy: [ :each | #( 'provisional' 'unconfirmed' ) includes: (each value at: 'draft' ifAbsent: [ nil ]) ]
]

{ #category : 'accessing' }
MFLocaleXMLReader >> partName [
	"The element of the file that I read."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
MFLocaleXMLReader >> source: aString [
	"The text of a file of `common/main`."

	source := aString
]
