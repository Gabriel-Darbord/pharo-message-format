"
I hold the compact patterns of a language for one width: for each power of ten the patterns by plural category, and the power of ten that the word stands for. `00K` for 10000 stands for 1000.
"
Class {
	#name : 'MFCompactPatterns',
	#superclass : 'Object',
	#instVars : [
		'patterns',
		'exponents'
	],
	#category : 'MessageFormat-Numbers-Patterns',
	#package : 'MessageFormat-Numbers',
	#tag : 'Patterns'
}

{ #category : 'instance creation' }
MFCompactPatterns class >> from: aDictionary [
	"The keys are a power of ten and a category, such as `1000-one`. A category `0` or `1` is for this very number."

	^ self new
		  setTexts: aDictionary;
		  yourself
]

{ #category : 'reading' }
MFCompactPatterns >> addTo: aLayout rank: anInteger [
	"A word without digits stands for one of its size: `mille` is 1000."

	patterns withIndexDo: [ :forms :size |
			forms keysAndValuesDo: [ :category :pattern |
					pattern hasDigits
						ifTrue: [
								aLayout
									addPattern: pattern
									exponent: (exponents at: size)
									value: nil
									rank: anInteger ]
						ifFalse: [
								aLayout
									addPattern: pattern
									exponent: size - 1
									value: (category = '0'
											 ifTrue: [ 0 ]
											 ifFalse: [ 1 ])
									rank: anInteger ] ] ]
]

{ #category : 'accessing' }
MFCompactPatterns >> exponentFor: anOrder [
	"The power of ten that the word stands for, for a number whose first digit has the power anOrder."

	^ anOrder < 0
		  ifTrue: [ 0 ]
		  ifFalse: [ exponents at: (anOrder + 1 min: exponents size) ]
]

{ #category : 'accessing' }
MFCompactPatterns >> patternFor: aRoundedNumber category: aCategory [
	"The pattern, or nil when the language has none for this size. The form for the very number 1 is not for -1."

	| order forms value |
	order := aRoundedNumber order + aRoundedNumber exponent.
	order < 0 ifTrue: [ ^ nil ].
	forms := patterns at: (order + 1 min: patterns size).
	value := aRoundedNumber value.
	(aRoundedNumber isNegative not and: [ value = 0 or: [ value = 1 ] ]) ifTrue: [
		forms at: value printString ifPresent: [ :pattern | ^ pattern ] ].
	^ forms at: aCategory ifAbsent: [ forms at: 'other' ifAbsent: [ nil ] ]
]

{ #category : 'initialization' }
MFCompactPatterns >> setTexts: aDictionary [
	"The pattern `0` says that the language has no word there, and a word without a zero, such as `mille`, is for one number. Most languages end at 15 digits, some later."

	| size |
	size := aDictionary keys inject: 0 into: [ :max :key | max max: (key copyUpTo: $-) size ].
	patterns := (1 to: size) collect: [ :each | Dictionary new ].
	exponents := Array new: size withAll: 0.
	aDictionary keysAndValuesDo: [ :key :text |
			| names index zeros |
			names := key substrings: '-'.
			index := names first size.
			(names size = 2 and: [ text ~= '0' ]) ifTrue: [
					(patterns at: index) at: names second put: (MFNumberPattern from: text).
					zeros := (text copyUpTo: $;) occurrencesOf: $0.
					zeros > 0 ifTrue: [ exponents at: index put: index - zeros ] ] ]
]
