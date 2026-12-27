"
I am `:pharo:list`. The standard has no function for lists, so my name has a namespace. The operand is an array or another collection that has an order.

- `type`: `and`, `or` or `unit`; without it `and`
- `style`: `long`, `short` or `narrow`; without it `long`

```smalltalk
(MessageFormat locale: 'en' source: '{$names :pharo:list} are here.')
	isolatesDirections: false;
	format: { 'names' -> #( 'Anna' 'Ben' 'Carla' ) }
"">>> 'Anna, Ben, and Carla are here.'""
```

The elements can be numbers, dates or a MFMeasure. Each one is written as in a message that names no function for it:

```smalltalk
(MessageFormat locale: 'en' source: '{$height :pharo:list type=unit style=narrow}')
	format: { 'height' -> { (MFMeasure number: 5 unit: 'foot'). (MFMeasure number: 11 unit: 'inch') } }
"">>> '5 ft 11 in'""
```
"
Class {
	#name : 'MFListFunction',
	#superclass : 'MFFunction',
	#category : 'MessageFormat-Core-Functions',
	#package : 'MessageFormat-Core',
	#tag : 'Functions'
}

{ #category : 'accessing' }
MFListFunction class >> standardName [

	^ 'pharo:list'
]

{ #category : 'formatting' }
MFListFunction >> formatFor: settings in: aContext [

	^ (MFListFormat locale: aContext locale)
		  type: (settings at: 'type');
		  width: (settings at: 'style');
		  yourself
]

{ #category : 'resolving' }
MFListFunction >> resolve: aCall [
	"A list that comes from this function keeps its options."

	| operand settings |
	operand := aCall operand ifNil: [ ^ MFBadOperand signal: 'The function needs a list' ].
	settings := Dictionary new.
	{
		('type' -> #( 'and' 'or' 'unit' )).
		('style' -> #( 'long' 'short' 'narrow' )) } do: [ :each |
			settings
				at: each key
				put: (aCall textAt: each key among: each value ifAbsent: [ operand settings at: each key ifAbsent: [ each value first ] ]) ].
	^ MFListValue
		  elements: (operand elementsIn: aCall context)
		  settings: settings
		  function: self
		  context: aCall context
]
