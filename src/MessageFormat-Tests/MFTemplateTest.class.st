"
I test how texts are put into the places of a text of CLDR.
"
Class {
	#name : 'MFTemplateTest',
	#superclass : 'TestCase',
	#category : 'MessageFormat-Tests-Locales',
	#package : 'MessageFormat-Tests',
	#tag : 'Locales'
}

{ #category : 'tests' }
MFTemplateTest >> testFill [

	| parts |
	parts := (MFTemplate from: '{1}: {0}!') fill: {
			         { (#element -> 'b') }.
			         { (#element -> 'a') } }.
	self assert: parts asArray equals: {
			(#element -> 'a').
			(#literal -> ': ').
			(#element -> 'b').
			(#literal -> '!') }
]

{ #category : 'tests' }
MFTemplateTest >> testPieces [

	self assert: (MFTemplate from: 'in {0} days') pieces asArray equals: #( 'in ' 0 ' days' ).
	self assert: (MFTemplate from: '{0}{1}') pieces asArray equals: #( 0 1 ).
	self assert: (MFTemplate from: 'none') pieces asArray equals: #( 'none' )
]
