# Lists

A list puts texts together as a language does it, with its words, commas and
spaces.

```smalltalk
#( 'en' 'fr' 'ja' ) collect: [ :each |
	(MFListFormat locale: each) format: #( 'Anna' 'Ben' 'Carla' ) ].
">>> #( 'Anna, Ben, and Carla' 'Anna, Ben et Carla' 'Anna、Ben、Carla' )"
```

| Setting | Values | Without it |
| --- | --- | --- |
| `type:` | `'and'`, `'or'`, `'unit'` | `'and'` |
| `width:` | `'long'`, `'short'`, `'narrow'` | `'long'` |

```smalltalk
#( 'en' 'de' 'fr' ) collect: [ :each |
	(MFListFormat locale: each) type: 'or'; format: #( 'A' 'B' 'C' ) ].
">>> #( 'A, B, or C' 'A, B oder C' 'A, B ou C' )"
```

The type `unit` is for the parts of one amount, such as feet and inches.

In Spanish and Hebrew the word changes with the text that follows. LDML has
these rules, and the library follows them:

```smalltalk
| spanish |
spanish := MFListFormat locale: 'es'.
{ (spanish format: #( 'Ana' 'Eva' )). (spanish format: #( 'Ana' 'Isabel' )). (spanish format: #( 'agua' 'hielo' )) }.
">>> #( 'Ana y Eva' 'Ana e Isabel' 'agua y hielo' )"

(MFListFormat locale: 'es') type: 'or'; format: #( '7' '8' ).
">>> '7 u 8'"

(MFListFormat locale: 'he') format: #( 'א' 'B' ).
">>> 'א ו-B'"
```

## In a message

The standard has no function for lists. `:pharo:list` is our own, so its name has
a namespace. Its value is an array or another collection that has an order. A
`Set` is an error `bad-operand`.

| Option | Values | Without it |
| --- | --- | --- |
| `type` | `and`, `or`, `unit` | `and` |
| `style` | `long`, `short`, `narrow` | `long` |

```smalltalk
#( 'en' 'es' 'de' ) collect: [ :each |
	(MessageFormat locale: each source: '{$names :pharo:list}')
		isolatesDirections: false;
		format: { 'names' -> #( 'Anna' 'Ben' 'Ismael' ) } ].
">>> #( 'Anna, Ben, and Ismael' 'Anna, Ben e Ismael' 'Anna, Ben und Ismael' )"
```

An element can also be a number, a date or a `MFMeasure`. It is written as in a
message that names no function for it:

```smalltalk
(MessageFormat locale: 'fr' source: '{$sizes :pharo:list type=or}') format: { 'sizes' -> #( 1.5 2.5 ) }.
">>> '1,5 ou 2,5'"
```

A name can run in another direction than the message. So a message puts the marks
of the direction around each element, and not around the whole list.
