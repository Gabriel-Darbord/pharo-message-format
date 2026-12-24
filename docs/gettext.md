# Coming from Gettext

Gettext gives a translation for a whole string. The string of the source
language is the key, and the program puts the values into the translation. Here
a message has a key of its own, and the translation itself says how to write
the values.

Stay with Gettext when your translators work with `.po` files and are happy, and
your texts have few numbers, dates and plurals. The two
[libraries for Pharo](../README.md#is-another-library-better-for-you) read these
files. This library does not read them.

## What becomes of what

| Gettext | Here |
| --- | --- |
| `'Hello' translated` | `french format: 'hello'` |
| `msgid "Hello"` | A key in the source catalog: `"hello": "Hello"` |
| `msgstr "Bonjour"` | The same key in `fr.json`: `"hello": "Bonjour"` |
| `msgctxt` | A group of keys: `menu.open`, `door.open` |
| `#.` (a comment for the translator) | A key that starts with `@`: `"@hello": "On the first page"` |
| `%s`, `{1}` | `{$name}`. The translator sees what it is, and can move it |
| `%d` | `{$count :number}`, written as in the language |
| `msgid_plural`, `msgstr[0]`, `msgstr[1]` | `.match` with the plural forms by name |
| `Plural-Forms: nplurals=2; …` | Nothing: CLDR has the rules of all languages |
| `msgfmt --check` | `translations check` |
| A missing translation shows the `msgid` | A missing translation shows the text of the source language |

## An example

This is a plural in a Polish `.po` file:

```
msgid "%d file was deleted"
msgid_plural "%d files were deleted"
msgstr[0] "Usunięto %d plik"
msgstr[1] "Usunięto %d pliki"
msgstr[2] "Usunięto %d plików"
```

In `en.json` it becomes:

```json
{
  "files.deleted": [
    ".input {$count :integer}",
    ".match $count",
    "one {{{$count} file was deleted}}",
    "*   {{{$count} files were deleted}}"
  ]
}
```

And in `pl.json`:

```json
{
  "files.deleted": [
    ".input {$count :integer}",
    ".match $count",
    "one  {{Usunięto {$count} plik}}",
    "few  {{Usunięto {$count} pliki}}",
    "many {{Usunięto {$count} plików}}",
    "*    {{Usunięto {$count} pliku}}"
  ]
}
```

The numbers of `msgstr` become names. Which name belongs to a number depends on
the language: ask for the form of an example.

```smalltalk
(MFLocale named: 'pl') cardinalRules categoryOf: (MFPluralOperands from: '22').
">>> 'few'"
```

The last form is for all other numbers. In Polish these are the ones with a
fraction, which Gettext does not have.

## Step by step

1. Give each text a key, and write the source catalog. A key says what the text
   is for, and not what it says, so it stays when the text changes.
2. In your code, write `translator format: 'files.deleted' with: { 'count' -> n }`
   in the place of the old call. Give the numbers and dates themselves, not
   their text: the message writes them.
3. Do not join pieces of sentences. Another language can have another order, so
   the whole sentence is one message.
4. Copy the translations. A text without values stays as it is, but `{`, `}` and
   `\` need a `\` before them, and a text that starts with `.` stands in `{{` and
   `}}`.
5. Run `translations check`, which finds missing texts, wrong values and missing
   plural forms.
