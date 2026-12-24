Extension { #name : 'MFMessageError' }

{ #category : '*MessageFormat-Inspector' }
MFMessageError >> inspectPlace: aBuilder [
	"What is wrong, and the line with a mark below the mistake. The mark needs a font whose letters all have the same width."

	<inspectorPresentationOrder: 0 title: 'Place'>
	^ aBuilder newCode
		  withoutSyntaxHighlight;
		  beNotEditable;
		  text: (String streamContents: [ :stream |
				   stream
					   nextPutAll: self description;
					   cr;
					   cr;
					   nextPutAll: self excerpt ]);
		  yourself
]
