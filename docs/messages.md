# Messages

A message is a text with placeholders. This page shows what one needs most of
the syntax. [The standard](https://www.unicode.org/reports/tr35/tr35-messageFormat.html)
has all of it.

## Text and values

```smalltalk
(MessageFormat locale: 'en' source: 'Average: {$value :number}') format: { 'value' -> 1234.5 }.
">>> 'Average: 1,234.5'"
```

- `{$value}` writes a value of the program.
- `{$value :number}` gives the value to a function. [Functions](functions.md)
  lists them.
- `{$value :number minimumFractionDigits=2}` gives the function an option.
- `{|some text|}` and `{42 :number}` write a literal, which stands in the
  message itself.
- `\{`, `\}`, `\|` and `\\` write these characters.

The values are a dictionary, or associations in an array:

| Object | In a message |
| --- | --- |
| A number | As with `:number`. Integers, fractions and scaled decimals are exact, however large |
| A string, symbol, character or `Text` | The text as it is |
| `true`, `false` | The texts `true` and `false`, for the keys of variants |
| A `Date`, `Time` or `DateAndTime` | As with `:date`, `:time` and `:datetime` |
| A `MFAmount` | An amount with its currency, for `:currency` |
| A `MFMeasure` | A number with its unit, for `:unit` |
| Another object | An error, unless a [function of yours](functions.md#your-own-functions) takes it |

## Variants

`.input` gives a function to a value of the program, `.local` declares a new
variable, and `.match` chooses a variant by the values of variables:

```smalltalk
message := MessageFormat locale: 'en' source: '.input {$count :integer}
.local $others = {$count :offset subtract=1}
.match $count $others
0 *   {{Nobody likes this yet.}}
1 *   {{One person likes this.}}
* one {{One person and {$others} other like this.}}
* *   {{One person and {$others} others like this.}}'.

message format: { 'count' -> 2 }.
">>> 'One person and 1 other like this.'"
```

A key is an exact number, a plural form (`zero`, `one`, `two`, `few`, `many`),
a text for `:string`, or `*` for all other values. An exact number wins over a
plural form. The last variant with only `*` must be there.

Each language has its own plural forms, and `one` is not always the number 1:
in French it is also 0 and 1.5. Write `1` when you mean 1. For "1st, 2nd, 3rd",
use `{$rank :number select=ordinal}`.

## Values of an object

A message never sends a message to your object. It reads only what the program
lists:

```smalltalk
(MessageFormat locale: 'en' source: '{$numerator} of {$total}')
	format: 3/4
	reading: { #numerator. 'total' -> #denominator }.
">>> '3 of 4'"
```

The list holds selectors, or the name of a variable with a selector or a block.
A translation that asks for something else gets no value.

## Errors

A source with a mistake signals an error. It shows the place:

```smalltalk
[ MessageFormat locale: 'en' source: 'Hello {$name' ]
	on: MFMessageError
	do: [ :error | { error type. error line. error column } ].
">>> #( #'syntax-error' 1 13 )"
```

`MessageFormat locale:source:onError:` gives the errors to a block instead. The
message then writes `{�}`, as the standard asks.

A mistake with a value never stops the program. The message still gives a text,
with the placeholder in the place of the value:

```smalltalk
message := MessageFormat locale: 'en' source: 'Hello {$name}!'.
message isolatesDirections: false.
result := message resultFor: { 'nam' -> 'Ada' }.
result text.
">>> 'Hello {$name}!'"

result errors first type.
">>> #'unresolved-variable'"
```

`isolatesDirections:` is explained [below](#writing-directions). `format:onError:`
gives the errors to a block.

| Class | Type | When |
| --- | --- | --- |
| `MFSyntaxError` | `syntax-error` | The source does not follow the grammar |
| `MFVariantKeyMismatch` | `variant-key-mismatch` | A variant has more or fewer keys than `.match` has variables |
| `MFMissingFallbackVariant` | `missing-fallback-variant` | No variant has only `*` |
| `MFMissingSelectorAnnotation` | `missing-selector-annotation` | A variable of `.match` has no function |
| `MFDuplicateDeclaration` | `duplicate-declaration` | A variable is declared twice, or after its use |
| `MFDuplicateOptionName` | `duplicate-option-name` | A placeholder has an option twice |
| `MFDuplicateVariant` | `duplicate-variant` | Two variants have the same keys |
| `MFUnresolvedVariable` | `unresolved-variable` | The program gave no such value |
| `MFUnknownFunction` | `unknown-function` | There is no such function |
| `MFBadSelector` | `bad-selector` | The value cannot choose a variant |
| `MFBadOperand` | `bad-operand` | The function cannot use the value |
| `MFBadOption` | `bad-option` | An option has a wrong value |
| `MFBadVariantKey` | `bad-variant-key` | A value can never have this key |
| `MFUnsupportedOperation` | `unsupported-operation` | The standard allows it, and this library does not do it |
| `MFFunctionError` | `function-error` | A function of yours failed |

The first seven are errors of the source, found when it is read. The others are
found while a message is formatted.

## Parts

A program that shows more than a plain string asks for the parts, for example
to show a name as a link. Markup such as `{#link}` writes no text, and is a part
too:

```smalltalk
result := (MessageFormat locale: 'en' source: 'Read {#link}the {$n :number} pages{/link}.')
	resultFor: { 'n' -> 1200 }.
result parts collect: [ :each | each type ] as: Array.
">>> #( #text #markup #text #number #text #markup #text )"
```

`parts` of a number or a date says which characters are digits, signs, months
and so on. The option `u:id` gives a name to a placeholder: `{$n :number u:id=pages}`.

## Writing directions

A Hebrew name in an English sentence can change the order of the words around
it. The standard asks for marks around such values, which one does not see:
U+2066 to U+2069. They are there by default when the direction of a value can be
another one, and so also around strings:

```smalltalk
((MessageFormat locale: 'en' source: 'Hello {$name}!') format: { 'name' -> 'Ada' }) size.
">>> 12"
```

A place that does not know these marks shows a box for them. The widgets of
Pharo are such a place. Leave the marks out there:

```smalltalk
(MessageFormat locale: 'en' source: 'Hello {$name}!')
	isolatesDirections: false;
	format: { 'name' -> 'Ada' }.
">>> 'Hello Ada!'"
```

## A message as a tree

`message` answers the tree of the source, a `MFMessage`. It writes itself back
as text, and as the data model of the standard, for other tools:

```smalltalk
(MFParser parse: 'Hello   {  $name  }!') asMessageSource.
">>> 'Hello   {$name}!'"

(MFParser parse: '{$a} {$b}') externalVariables sorted asArray.
">>> #( 'a' 'b' )"
```

A program can also make a message as a tree, and format it with
`MessageFormat locale:message:`.

## In the inspector

Inspect a `MessageFormat`: the pane "Languages" shows the message in several
languages, and you can change the values. An error of a source shows its place
in the pane of the error. Inspect a `MFTranslations` for all messages of a
program.
