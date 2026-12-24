Class {
	#name : 'MFDatePatternTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Dates',
	#package : 'MessageFormat-Tests',
	#tag : 'Dates'
}

{ #category : 'tests' }
MFDatePatternTest >> testCanRead [

	self assert: (MFDatePattern canRead: 'd ''week'' MMM').
	#( 'w' 'Q' 'MMM W' ) do: [ :each | self deny: (MFDatePattern canRead: each) ].
	self should: [ MFDatePattern from: 'w' ] raise: MFError
]

{ #category : 'tests' }
MFDatePatternTest >> testPlaces [

	| joined |
	joined := (MFDatePattern from: '{1} ''at'' {0}') with: {
			          (MFDatePattern from: 'HH:mm').
			          (MFDatePattern from: 'd MMM') }.
	self assert: joined text equals: 'd MMM ''at'' HH:mm'
]

{ #category : 'tests' }
MFDatePatternTest >> testQuotes [

	self assert: (MFDatePattern from: '''''') items first text equals: ''''.
	self assert: (MFDatePattern from: '''o''''clock''') items first text equals: 'o''clock'
]

{ #category : 'tests' }
MFDatePatternTest >> testReadAndWrite [

	#( 'd MMM y' 'h:mm a' 'EEEE d MMMM y à HH:mm' 'd ''de'' MMMM' 'h ''o''''clock''' '{1} ''at'' {0}' 'h '''' m' ) do: [ :each |
		self assert: (MFDatePattern from: each) text equals: each ].
	self assert: ((MFDatePattern from: 'yMMMd') items collect: [ :each | each text ]) equals: #( 'y' 'MMM' 'd' )
]

{ #category : 'tests' }
MFDatePatternTest >> testSkeleton [
	"The order is the one of CLDR, and twelve hours have a part of the day."

	self assert: (MFDateSkeleton from: 'dMMMy') text equals: 'yMMMd'.
	self assert: (MFDateSkeleton from: 'hm') text equals: (MFDateSkeleton from: 'ahm') text.
	self assert: (MFDateSkeleton from: 'Hma') text equals: 'Hm'
]
