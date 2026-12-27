# Units that fit the reader

A distance on a road is in miles in the United States and in kilometers in France.
With a `usage`, the library converts an amount to the unit that people use for it.

```smalltalk
#( 'en-US' 'en-GB' 'fr' ) collect: [ :each |
	(MFUnitFormat locale: each) unit: 'kilometer'; usage: 'road'; format: 100 ].
">>> #( '62 mi' '62 mi' '100 km' )"
```

An amount can take more than one unit:

```smalltalk
#( 'en-US' 'fr' 'de' ) collect: [ :each |
	(MFUnitFormat locale: each) unit: 'meter'; display: 'long'; usage: 'person-height'; format: 1.8 ].
">>> #( '5 feet, 11 inches' '1 mètre et 80 centimètres' '180 Zentimeter' )"
```

## In a message

`usage` is an option of `:unit` in the standard. `:unit` is a draft there, and can
change.

```smalltalk
#( 'en-US' 'fr' 'ja' ) collect: [ :each |
	(MessageFormat locale: each source: '{$outside :unit usage=weather}')
		format: { 'outside' -> (MFMeasure number: 25 unit: 'celsius') } ].
">>> #( '77°F' '25 °C' '25°C' )"
```

The usages are the ones of
[CLDR](https://github.com/unicode-org/cldr/blob/release-49-1/common/supplemental/units.xml),
in `unitPreferences`. Each is for some quantities:

| Quantity | Some usages |
| --- | --- |
| Length | `road`, `person-height`, `person`, `rainfall`, `snowfall`, `vehicle`, `visiblty` |
| Mass | `person` |
| Temperature | `weather` |
| Consumption | `vehicle-fuel` |
| Speed | `wind` |
| Volume | `fluid`, `vehicle` |
| Area | `land` |

- `default` is there for each quantity.
- A usage that CLDR does not have is an error `bad-option`. One that is not for the
  quantity, such as `weather` for a length, is an error `unsupported-operation`. In
  both cases the amount keeps its unit.

## Which reader

The region of the language decides. A language without a region, such as `fr`, has the
one where most people speak it. The name of the language can say more, and the first of
these that is there counts:

| Extension | Example | Asks for |
| --- | --- | --- |
| `mu` | `en-US-u-mu-celsius` | A scale of temperature |
| `ms` | `en-US-u-ms-metric` | A system: `metric`, `ussystem` or `uksystem` |
| `rg` | `en-US-u-rg-gbzzzz` | The units of another region |

```smalltalk
(MessageFormat locale: 'en-US-u-ms-metric' source: '{100 :unit unit=kilometer usage=road}') format.
">>> '100 km'"
```

## Convert an amount

The factors are exact fractions, so nothing is lost on the way and back:

```smalltalk
((MFMeasure number: 1 unit: 'mile') asUnit: 'meter') number.
">>> (201168/125)"

((MFMeasure number: 8 unit: 'liter-per-100-kilometer') asUnit: 'mile-per-gallon') number asFloat round: 1.
">>> 29.4"
```

The library writes a converted amount as a whole number, or with two digits when it is
small, unless CLDR has a step for the usage. An option of the message for the digits is
stronger. [Choices](choices.md#units-for-the-reader) has the details.
