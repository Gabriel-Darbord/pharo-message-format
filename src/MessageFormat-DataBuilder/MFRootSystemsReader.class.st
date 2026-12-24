"
I read the numbering systems that have signs or patterns of their own in the root of CLDR: `arab` and `arabext`. All languages get them from there, but cldr-json gives a language only the systems that it uses. So I read `root.xml`, the file that cldr-json is made from.

A system whose element is only an alias is written with the signs of the digits 0 to 9, and is not in my answer.
"
Class {
	#name : 'MFRootSystemsReader',
	#superclass : 'Object',
	#instVars : [
		'source'
	],
	#category : 'MessageFormat-DataBuilder-Builder',
	#package : 'MessageFormat-DataBuilder',
	#tag : 'Builder'
}

{ #category : 'private' }
MFRootSystemsReader >> currencyIn: aString [
	"The pattern for accountants is an alias of the other one."

	| standard pattern without |
	(aString includesSubstring: '<alias source="locale" path="../currencyFormat[@type=''standard'']"/>') ifFalse: [
		MFError signal: 'The root has a pattern for accountants that is not read' ].
	standard := self textBetween: '<currencyFormat type="standard">' and: '</currencyFormat>' in: aString.
	pattern := self textBetween: '<pattern>' and: '</pattern>' in: standard.
	without := self textBetween: '<pattern alt="noCurrency">' and: '</pattern>' in: standard.
	^ Dictionary new
		  at: 'standard' put: pattern;
		  at: 'accounting' put: pattern;
		  at: 'standard-none' put: without;
		  at: 'accounting-none' put: without;
		  yourself
]

{ #category : 'private' }
MFRootSystemsReader >> read: aTag as: aKey with: aBlock into: aDictionary [

	| stream system text |
	stream := source readStream.
	[
		stream upToAll: ('<{1} numberSystem="' format: { aTag }).
		stream atEnd ] whileFalse: [
			system := stream upTo: $".
			stream upTo: $>.
			text := (stream upToAll: ('</{1}>' format: { aTag })) trimBoth.
			(system = 'latn' or: [ text beginsWith: '<alias' ]) ifFalse: [
				(aDictionary at: system ifAbsentPut: [ Dictionary new ]) at: aKey put: (aBlock value: text) ] ]
]

{ #category : 'accessing' }
MFRootSystemsReader >> source: aString [
	"The text of `root.xml`."

	source := aString
]

{ #category : 'private' }
MFRootSystemsReader >> symbolsIn: aString [
	"The elements are flat: `<decimal>.</decimal>`."

	| result stream name |
	result := Dictionary new.
	stream := aString readStream.
	[
		stream upTo: $<.
		stream atEnd ] whileFalse: [
			name := stream upTo: $>.
			result at: name put: (stream upTo: $<).
			stream upTo: $> ].
	#( 'list' 'timeSeparator' ) do: [ :each | result removeKey: each ifAbsent: [ nil ] ].
	^ result
]

{ #category : 'reading' }
MFRootSystemsReader >> systems [
	"For each numbering system what MFLocaleDataReader answers for one, without the parts that are the ones of the digits 0 to 9."

	| result |
	result := Dictionary new.
	self
		read: 'symbols'
		as: 'symbols'
		with: [ :text | self symbolsIn: text ]
		into: result;
		read: 'percentFormats'
		as: 'percent'
		with: [ :text | self textBetween: '<pattern>' and: '</pattern>' in: text ]
		into: result;
		read: 'currencyFormats'
		as: 'currency'
		with: [ :text | self currencyIn: text ]
		into: result.
	^ result
]

{ #category : 'private' }
MFRootSystemsReader >> textBetween: aStart and: anEnd in: aString [

	| stream |
	stream := aString readStream.
	stream upToAll: aStart.
	stream atEnd ifTrue: [ MFError signal: ('There is no {1}' format: { aStart }) ].
	^ stream upToAll: anEnd
]
