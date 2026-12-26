"
I compare random cases with the answers of `Intl` in Node, and fail when a difference has no reason in MFIntlComparison.

The cases are made by `checks/intl.sh`, see MFIntlFiles and `docs/conformance.md`. Without them my tests are skipped. Each of them writes a table of the cases and reasons in the directory `reports`, beside the cases.
"
Class {
	#name : 'MFIntlConformanceTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Conformance',
	#package : 'MessageFormat-Conformance'
}

{ #category : 'accessing' }
MFIntlConformanceTest class >> resources [

	^ { MFIntlFiles }
]

{ #category : 'private' }
MFIntlConformanceTest >> assertNoDifferences: aCollection [
	"The first ones are enough to find what is wrong."

	self assert: aCollection isEmpty description: [
			String streamContents: [ :stream |
					stream
						print: aCollection size;
						nextPutAll: ' differences have no reason:'.
					(aCollection first: (20 min: aCollection size)) do: [ :each |
							stream
								lf;
								print: each ] ] ]
]

{ #category : 'private' }
MFIntlConformanceTest >> cases: aName [

	^ MFIntlFiles current directory / 'cases' / (aName , '.jsonl')
]

{ #category : 'private' }
MFIntlConformanceTest >> compare: aName [

	| comparison |
	comparison := MFIntlComparison new
		              data: self data;
		              yourself.
	comparison compareFile: (self cases: aName).
	self denyEmpty: comparison counts.
	self report: comparison to: aName.
	self assertNoDifferences: comparison differences
]

{ #category : 'accessing' }
MFIntlConformanceTest >> data [

	^ MFIntlFiles current data
]

{ #category : 'accessing' }
MFIntlConformanceTest >> defaultTimeLimit [

	^ 1 hour
]

{ #category : 'private' }
MFIntlConformanceTest >> report: aComparison to: aName [
	"The kinds of the cases, and how many differences each reason has."

	| file |
	file := MFIntlFiles current directory / 'reports' / (aName , '.md').
	file parent ensureCreateDirectory.
	file ensureDelete.
	file writeStreamDo: [ :stream |
			(stream << '| ' << aName)
				<< ' | Cases |';
				lf;
				<< '| --- | --- |';
				lf.
			aComparison counts sortedCounts
			, ((aComparison explained associations collect: [ :each | each value size -> each key ]) sorted: [ :a :b | a key >= b key ])
				do: [ :each |
						(stream << '| ' << each value << ' | ' << each key asString)
							<< ' |';
							lf ].
			(stream << '| No reason | ' << aComparison differences size asString)
				<< ' |';
				lf ]
]

{ #category : 'running' }
MFIntlConformanceTest >> setUp [

	super setUp.
	MFIntlFiles current directory ifNil: [ self skip: 'checks/intl.sh makes the cases, and MESSAGEFORMAT_INTL names their directory' ]
]

{ #category : 'tests' }
MFIntlConformanceTest >> testCalendarDays [
	"Each day from 1900 to 2100 in each calendar, and back."

	| comparison |
	comparison := MFCalendarComparison new.
	comparison compareFile: (self cases: 'days').
	self denyEmpty: comparison counts.
	self assertNoDifferences: comparison differences
]

{ #category : 'tests' }
MFIntlConformanceTest >> testCalendarRanges [

	self compare: 'calendar-ranges'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testCalendars [

	self compare: 'calendars'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testDateRanges [

	self compare: 'date-ranges'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testDigits [

	self compare: 'digits'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testLists [

	self compare: 'lists'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testMessages [

	self compare: 'messages'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testNumberRanges [

	self compare: 'number-ranges'
]

{ #category : 'tests' }
MFIntlConformanceTest >> testRelativeTimes [

	self compare: 'relative-times'
]
