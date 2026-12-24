"
I measure how long it takes to read and to format messages and to load languages, and what the data weighs in the image. The page `docs/benchmarks.md` holds a result of mine. This writes its two tables again, in a few minutes:

```smalltalk
MFLocaleData current load: 'fr'.
MFBenchmark new
	run;
	tables
```

I load the languages in an object of my own, so `MFLocaleData current` does not change.
"
Class {
	#name : 'MFBenchmark',
	#superclass : 'Object',
	#instVars : [
		'repetitions',
		'messageRows',
		'dataRows'
	],
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFBenchmark >> dataRows [
	"For each step its name, the milliseconds, and then the number of locales and the KiB of data that the image has."

	^ dataRows
]

{ #category : 'initialization' }
MFBenchmark >> initialize [

	super initialize.
	messageRows := OrderedCollection new.
	dataRows := OrderedCollection new.
	repetitions := 100000
]

{ #category : 'measuring' }
MFBenchmark >> load: aString in: aData running: aBlock [

	| milliseconds |
	Smalltalk garbageCollect.
	milliseconds := aBlock timeToRun asMilliSeconds.
	dataRows add: {
			aString.
			milliseconds.
			aData loadedNames size.
			(aData sizeInBytes / 1024) rounded }
]

{ #category : 'measuring' }
MFBenchmark >> measure: aName source: aString values: aDictionary [

	| message |
	message := MessageFormat locale: 'fr' source: aString.
	messageRows add: {
			aName.
			(self timeOf: repetitions runs: [ MessageFormat locale: 'fr' source: aString ]).
			(self timeOf: repetitions runs: [ message format: aDictionary ]) }
]

{ #category : 'measuring' }
MFBenchmark >> measureData [

	| data |
	data := MFLocaleData on: MFLocaleData defaultDirectory.
	self load: 'The root and English' in: data running: [ data load: 'en' ].
	self load: 'French after them' in: data running: [ data load: 'fr' ].
	self load: 'All other languages after them' in: data running: [ data loadAll ]
]

{ #category : 'measuring' }
MFBenchmark >> measureMessages [

	self messages do: [ :each | self measure: each first source: each second values: each third asDictionary ]
]

{ #category : 'accessing' }
MFBenchmark >> messageRows [
	"For each message its name, the milliseconds to read it, and the ones to format it, for all repetitions."

	^ messageRows
]

{ #category : 'accessing' }
MFBenchmark >> messages [
	"What to read and to format: a name, the source and the values."

	^ {
		  #( 'Text only' 'Your changes are saved.' #(  ) ).
		  {
			  'A name'.
			  'Hello {$name}!'.
			  { ('name' -> 'Ada') } }.
		  {
			  'A number'.
			  'Average: {$value :number}'.
			  { ('value' -> 1234567.891) } }.
		  {
			  'A plural'.
			  '.input {$count :number} .match $count 0 {{You have no new messages.}} one {{You have {$count} new message.}} * {{You have {$count} new messages.}}'.
			  { ('count' -> 3) } }.
		  {
			  'An amount'.
			  'Total: {$price :currency currency=EUR}'.
			  { ('price' -> 1234.5s2) } }.
		  {
			  'A date and a time'.
			  'It starts on {$when :datetime dateLength=long timePrecision=minute timeZone=|Europe/Paris|}.'.
			  { ('when' -> (DateAndTime fromString: '2026-12-24T17:30:00Z')) } } }
]

{ #category : 'accessing' }
MFBenchmark >> repetitions: anInteger [
	"How often to format each message. The page has the times for 100,000."

	repetitions := anInteger
]

{ #category : 'measuring' }
MFBenchmark >> run [

	self
		measureMessages;
		measureData
]

{ #category : 'writing' }
MFBenchmark >> tables [

	^ String streamContents: [ :stream |
			  self
				  writeRows: messageRows
				  titles: {
						  'Message'.
						  ('Read {1} times (ms)' format: { repetitions }).
						  ('Format {1} times (ms)' format: { repetitions }) }
				  on: stream.
			  stream lf.
			  self writeRows: dataRows titles: #( 'Load' 'Time (ms)' 'Locales in the image' 'Weight in the image (KiB)' ) on: stream ]
]

{ #category : 'measuring' }
MFBenchmark >> timeOf: anInteger runs: aBlock [
	"The milliseconds. One run before the clock starts reads the data that the block needs."

	aBlock value.
	Smalltalk garbageCollect.
	^ [ anInteger timesRepeat: aBlock ] timeToRun asMilliSeconds
]

{ #category : 'writing' }
MFBenchmark >> writeRows: aCollection titles: anArray on: aStream [

	{
		anArray.
		(anArray collect: [ :each | '---' ]) } , aCollection do: [ :row |
			aStream nextPutAll: '| '.
			row do: [ :each | aStream nextPutAll: each asString ] separatedBy: [ aStream nextPutAll: ' | ' ].
			aStream
				nextPutAll: ' |';
				lf ]
]
