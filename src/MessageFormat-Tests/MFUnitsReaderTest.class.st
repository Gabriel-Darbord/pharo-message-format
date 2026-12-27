"
I test the class that my name starts with. MFUnitConformanceTest compares much more with the tests of CLDR.
"
Class {
	#name : 'MFUnitsReaderTest',
	#superclass : 'MFTestCase',
	#category : 'MessageFormat-Tests-Numbers',
	#package : 'MessageFormat-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
MFUnitsReaderTest >> readerOn: aString [

	^ MFUnitsReader new
		  source: aString;
		  yourself
]

{ #category : 'tests' }
MFUnitsReaderTest >> testBeaufort [
	"The table is in the source of a tool of CLDR."

	| reader |
	reader := MFUnitsReader new
		          scaleSource: 'private static final Rational[] minMetersPerSecForBeaufort = {
            // minimum m/s values for each Bft value
            Rational.of("0.0"), // 0 Bft
            Rational.of("0.3"), // 1
            Rational.of("61.4"), // artificial end
        };
        Rational.of("7")';
		          yourself.
	self assert: reader beaufort asArray equals: #( '0.0' '0.3' '61.4' )
]

{ #category : 'tests' }
MFUnitsReaderTest >> testExpressions [
	"The product comes before the division."

	| reader |
	reader := self readerOn:
		          '<unitConstant constant="ft_to_m" value="0.3048"/><unitConstant constant="ft2_to_m2" value="ft_to_m*ft_to_m"/>'.
	self assert: (reader fractionTextFor: 'ft_to_m/12') equals: '127/5000'.
	self assert: (reader fractionTextFor: '1/2 * 4') equals: '1/8'.
	self assert: (reader fractionTextFor: 'ft2_to_m2 * 1.5E+4') equals: '870966/625'
]

{ #category : 'tests' }
MFUnitsReaderTest >> testPreferences [

	| preferences |
	preferences := (self readerOn:
		                '<unitPreferences category="length" usage="road"><unitPreference regions="001" geq="0.9">kilometer</unitPreference><unitPreference regions="001 US" skeleton="precision-increment/10">meter</unitPreference></unitPreferences>')
		               preferences.
	self assert: ((preferences at: 'length') at: 'road' at: '001') equals: #( #( 'kilometer' '9/10' nil ) #( 'meter' nil 10 ) ).
	self assert: ((preferences at: 'length') at: 'road' at: 'US') equals: #( #( 'meter' nil 10 ) )
]

{ #category : 'tests' }
MFUnitsReaderTest >> testUnits [

	self
		assert: (self readerOn:
				 '<!-- <convertUnit source="ell" baseUnit="meter" systems="x"/> --><convertUnit source=''dunam'' baseUnit=''square-meter'' factor=''1000'' systems="metric_adjacent si"/>')
				units
		equals: (Dictionary with: 'dunam' -> (Dictionary newFromPairs: {
						  'base'.
						  'square-meter'.
						  'factor'.
						  '1000'.
						  'systems'.
						  #( 'metric' ) }))
]

{ #category : 'tests' }
MFUnitsReaderTest >> testWhatIsNew [
	"A later release can have what the library does not know. The builder must say so."

	self
		should: [
				(self readerOn:
					 '<unitPreferences category="length" usage="road"><unitPreference regions="150">meter</unitPreference></unitPreferences>')
					preferences ]
		raise: MFError.
	self
		should: [
				(self readerOn:
					 '<unitPreferences category="length" usage="road"><unitPreference regions="001" skeleton="scientific">meter</unitPreference></unitPreferences>')
					preferences ]
		raise: MFError
]
