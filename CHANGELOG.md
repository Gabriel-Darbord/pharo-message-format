# Changelog

## Unreleased

- Messages in the syntax of Unicode MessageFormat 2 (LDML 48.2): parser, tree, all errors of the standard with their
  place, and the tree written back as text.
- The functions `:string`, `:number`, `:integer`, `:percent`, `:currency`, `:offset`, `:unit`, `:date`, `:time` and
  `:datetime`, and functions of the program.
- The data of CLDR 49.1 for all its languages, loaded one by one, with the parents that CLDR gives.
- Marks of the writing direction around values.
- Catalogs of messages in files, with a check of the translations.
- Panes of the inspector for a message, for catalogs and for the place of an error.
- Relative times such as `yesterday` and `in 3 hours`, in three widths, and the choice of their unit from two dates. In a
  message the function `:pharo:relativeTime` writes them.
- Lists with `and`, with `or` and of units, in three widths, with the rules of LDML for Spanish and Hebrew. In a message the
  function `:pharo:list` writes them.
- Ranges of numbers, percents, currencies, units, dates and times. What both ends share is written once, and a range has
  its own plural form. In a message the option `pharo:to` gives the end.
- Dates in 14 other calendars, such as the Japanese, the Hebrew, the Persian, the Islamic and the Chinese one, converted
  in both directions. The names are loaded with `MFLocaleData current loadCalendar: 'hebrew'`. In a message the option
  `calendar` chooses one.
- Amounts converted to the unit that fits the reader, such as miles or kilometers for a road, and feet and inches for the
  height of a person. The conversions are exact. In a message the option `usage` asks for it.
- The signs and patterns that a language has for digits it does not use by default, such as Persian with the digits of
  Arabic.
- Numbers, percents and amounts read as people type them in their language: `(MFNumberFormat locale: 'fr') read:
  '1 234,5'`. The answer is exact. An `MFReadError` has the place and the reason, also when a text has two meanings.
- Compact numbers and units read in the same way, such as `1,2 Mio.` and `3 km`.
- Names and keys in the normal form C of Unicode 18, by the package pharo-unicode-segmentation. The baseline loads its
  group `Normalization`.
