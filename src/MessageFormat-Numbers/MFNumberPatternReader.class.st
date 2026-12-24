"
I read the text of a number pattern into an MFNumberPattern.
"
Class {
	#name : 'MFNumberPatternReader',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'pattern'
	],
	#category : 'MessageFormat-Numbers-Patterns',
	#package : 'MessageFormat-Numbers',
	#tag : 'Patterns'
}

{ #category : 'private' }
MFNumberPatternReader >> flush: aLiteral into: parts [

	aLiteral contents ifNotEmpty: [ :text |
			parts add: #literal -> text.
			aLiteral reset ]
]

{ #category : 'private' }
MFNumberPatternReader >> kindOf: aCharacter [

	^ aCharacter
		  caseOf: {
				  ([ $- ] -> [ #minusSign ]).
				  ([ $+ ] -> [ #plusSign ]).
				  ([ $% ] -> [ #percentSign ]).
				  ([ $‰ ] -> [ #perMilleSign ]).
				  ([ $¤ ] -> [ #currency ]) }
		  otherwise: [ nil ]
]

{ #category : 'reading' }
MFNumberPatternReader >> read: aString [

	| prefix suffix |
	stream := aString readStream.
	pattern := MFNumberPattern new.
	prefix := self readAffix.
	self readBody.
	self readExponent.
	suffix := self readAffix.
	pattern prefix: prefix suffix: suffix.
	(stream peekFor: $;) ifTrue: [
			prefix := self readAffix.
			self skipBody.
			pattern negativePrefix: prefix negativeSuffix: self readAffix ].
	stream atEnd ifFalse: [ MFError signal: ('The number pattern {1} is not valid' format: { aString }) ].
	^ pattern
]

{ #category : 'private' }
MFNumberPatternReader >> readAffix [
	"The parts before or after the digits. Between apostrophes all characters stand for themselves."

	| parts literal character |
	parts := OrderedCollection new.
	literal := WriteStream on: String new.
	[ stream atEnd or: [ '#0123456789@.,;' includes: stream peek ] ] whileFalse: [
			character := stream next.
			character = $'
				ifTrue: [ literal nextPutAll: self readQuoted ]
				ifFalse: [
						(self kindOf: character) ifNil: [ literal nextPut: character ] ifNotNil: [ :kind |
								self flush: literal into: parts.
								(kind = #currency and: [ parts isNotEmpty and: [ parts last key = #currency ] ]) ifFalse: [
									parts add: kind -> character asString ] ] ] ].
	self flush: literal into: parts.
	^ parts asArray
]

{ #category : 'private' }
MFNumberPatternReader >> readBody [

	| integers zeros groups fraction fractionZeros increment ats |
	integers := zeros := ats := increment := 0.
	groups := OrderedCollection new.
	[ stream atEnd or: [ ('#0123456789@,' includes: stream peek) not ] ] whileFalse: [
			| character |
			character := stream next.
			character = $,
				ifTrue: [ groups add: 0 ]
				ifFalse: [
						groups ifNotEmpty: [ groups at: groups size put: groups last + 1 ].
						integers := integers + 1.
						character = $@ ifTrue: [ ats := ats + 1 ].
						character isDigit ifTrue: [
								zeros := zeros + 1.
								increment := increment * 10 + character digitValue ] ] ].
	pattern groups: groups.
	fraction := fractionZeros := 0.
	(stream peekFor: $.) ifTrue: [
			[ stream atEnd or: [ ('#0123456789' includes: stream peek) not ] ] whileFalse: [
					| character |
					character := stream next.
					fraction := fraction + 1.
					character isDigit ifTrue: [
							fractionZeros := fractionZeros + 1.
							increment := increment * 10 + character digitValue ] ] ].
	ats > 0 ifTrue: [
			pattern significant: ats to: integers.
			^ self ].
	integers + fraction = 0 ifTrue: [ pattern beWithoutDigits ].
	(integers = 0 and: [ fraction > 0 ])
		ifTrue: [ fractionZeros := fractionZeros max: 1 ]
		ifFalse: [ (zeros = 0 and: [ fractionZeros = 0 ]) ifTrue: [ zeros := 1 ] ].
	pattern
		integer: zeros to: integers;
		fraction: fractionZeros to: fraction;
		increment: (increment max: 1)
]

{ #category : 'private' }
MFNumberPatternReader >> readExponent [

	| plus digits |
	(stream peekFor: $E) ifFalse: [ ^ self ].
	plus := stream peekFor: $+.
	digits := 0.
	[ stream peekFor: $0 ] whileTrue: [ digits := digits + 1 ].
	pattern exponent: digits plus: plus
]

{ #category : 'private' }
MFNumberPatternReader >> readQuoted [
	"The text up to the next apostrophe. Two apostrophes stand for one."

	| text |
	text := stream upTo: $'.
	^ text ifEmpty: [ '''' ] ifNotEmpty: [ text ]
]

{ #category : 'private' }
MFNumberPatternReader >> skipBody [
	"The digits of the negative pattern say nothing."

	[ stream atEnd not and: [ '#0123456789@,.' includes: stream peek ] ] whileTrue: [ stream next ]
]
