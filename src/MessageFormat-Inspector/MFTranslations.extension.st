Extension { #name : 'MFTranslations' }

{ #category : '*MessageFormat-Inspector' }
MFTranslations >> inspectMessages: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Messages'>
	^ aBuilder instantiate: MFTranslationsPresenter on: self
]

{ #category : '*MessageFormat-Inspector' }
MFTranslations >> inspectProblems: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Problems'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Language' evaluated: [ :each | each language ]);
		  addColumn: (SpStringTableColumn title: 'Message' evaluated: [ :each | each key ]);
		  addColumn: (SpStringTableColumn title: 'Problem' evaluated: [ :each | each kind ]);
		  addColumn: (SpStringTableColumn title: 'Description' evaluated: [ :each | each description ]);
		  items: self check;
		  yourself
]
