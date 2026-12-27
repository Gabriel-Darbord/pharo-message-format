"
I am a number of units from now, with the options that say how to write it. The next function takes over the number and its unit: `:unit` can write a relative time as an amount.
"
Class {
	#name : 'MFRelativeTimeValue',
	#superclass : 'MFLocalizedValue',
	#instVars : [
		'number',
		'settings',
		'function'
	],
	#category : 'MessageFormat-Core-Values',
	#package : 'MessageFormat-Core',
	#tag : 'Values'
}

{ #category : 'instance creation' }
MFRelativeTimeValue class >> number: aDecimal settings: aDictionary function: aFunction context: aContext [
	"The settings have the unit."

	^ self new
		  setNumber: aDecimal
		  settings: aDictionary
		  function: aFunction
		  context: aContext;
		  yourself
]

{ #category : 'converting' }
MFRelativeTimeValue >> asNumberValue [

	^ MFNumberValue
		  number: number
		  settings: settings
		  function: context numberFunction
		  context: context
]

{ #category : 'converting' }
MFRelativeTimeValue >> asPart [

	^ self partOf: #relativeTime with: ((function formatFor: settings in: context) partsFor: number unit: self unit)
]

{ #category : 'initialization' }
MFRelativeTimeValue >> setNumber: aDecimal settings: aDictionary function: aFunction context: aContext [

	number := aDecimal.
	settings := aDictionary.
	function := aFunction.
	context := aContext
]

{ #category : 'accessing' }
MFRelativeTimeValue >> settings [

	^ settings
]

{ #category : 'accessing' }
MFRelativeTimeValue >> unit [

	^ settings at: 'unit'
]

{ #category : 'accessing' }
MFRelativeTimeValue >> unwrap [

	^ MFRelativeTime number: number asNumber unit: self unit
]
