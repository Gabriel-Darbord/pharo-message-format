import com.ibm.icu.text.DecimalFormat;
import com.ibm.icu.text.DecimalFormatSymbols;
import com.ibm.icu.text.NumberFormat;
import com.ibm.icu.util.Currency;
import com.ibm.icu.util.CurrencyAmount;
import com.ibm.icu.util.ULocale;
import com.ibm.icu.util.VersionInfo;

import java.io.PrintStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.text.ParsePosition;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Random;
import java.util.Set;

/**
 * Random texts for the reader of numbers, right and wrong ones, with what ICU4J reads in them.
 *
 *   java -cp icu4j-78.3.jar checks/ReadingCases.java LOCALES COUNT SEED > reading.jsonl
 *
 * LOCALES is a file with the name of one locale on each line. Each line of the answer has the text and three
 * readings of it, each with the number, the currency, and how many characters ICU left at the end:
 *
 * - `strict`, with the strict mode of ICU;
 * - `lenient`, with its lenient mode, for the text without the marks of the direction and the spaces at its ends;
 * - `digits`, with the strict mode, for the part of this second text from the first to the last digit, with the
 *   decimal sign that can stand before the first one.
 *
 * An amount also has the signs `decimal` and `group` that ICU uses for it.
 */
public class ReadingCases {

    static final String[] KINDS = { "number", "number", "percent", "scientific", "currency", "currency" };
    static final String[] CURRENCIES = { "EUR", "USD", "JPY", "GBP", "CHF", "INR", "CAD", "BRL", "SEK", "TRY", "KWD", "CNY" };

    /** The signs that people type or programs write, also where they are wrong. */
    static final String[] SIGNS = {
        ".", ",", "'", "\u2019", " ", "\u00A0", "\u202F", "-", "\u2212", "+", "%", "E", "e", "x", "(", ")", "\u200E", "0", "5", "12"
    };

    final Random random;
    final PrintStream out;

    ReadingCases(long seed, PrintStream out) {
        this.random = new Random(seed);
        this.out = out;
    }

    public static void main(String[] arguments) throws Exception {
        if (!VersionInfo.ICU_VERSION.equals(VersionInfo.getInstance(78, 3))) {
            throw new IllegalStateException("The cases need ICU4J 78.3, and this is " + VersionInfo.ICU_VERSION);
        }
        Set<ULocale> known = new HashSet<>(Arrays.asList(ULocale.getAvailableLocales()));
        List<String> names = new ArrayList<>();
        for (String name : Files.readAllLines(Path.of(arguments[0]))) {
            if (known.contains(ULocale.forLanguageTag(name))) names.add(name);
        }
        int count = Integer.parseInt(arguments[1]);
        PrintStream out = new PrintStream(System.out, false, "UTF-8");
        ReadingCases cases = new ReadingCases(Long.parseLong(arguments[2]), out);
        for (int index = 0; index < count; index++) cases.write(names.get(index % names.size()));
        out.flush();
    }

    <T> T any(T[] choices) {
        return choices[random.nextInt(choices.length)];
    }

    void write(String name) {
        ULocale locale = ULocale.forLanguageTag(name);
        String kind = any(KINDS);
        boolean isCurrency = kind.equals("currency");
        DecimalFormat strict = formatFor(locale, kind);
        strict.setParseStrict(true);
        DecimalFormat lenient = formatFor(locale, kind);
        lenient.setParseStrict(false);
        DecimalFormat plain = formatFor(locale, "number");
        plain.setParseStrict(true);
        if (isCurrency) plain.setDecimalFormatSymbols(signsOfAmounts(strict));
        if (strict.isGroupingUsed()) {
            plain.setGroupingSize(strict.getGroupingSize());
            plain.setSecondaryGroupingSize(strict.getSecondaryGroupingSize());
        }
        String text = textFor(locale, kind);
        String clean = trimmed(text.replaceAll("[\u200E\u200F\u061C]", ""));
        String digits = digitsOf(clean, plain.getDecimalFormatSymbols().getDecimalSeparatorString());
        out.println("{\"locale\":" + quoted(name) + ",\"kind\":" + quoted(kind) + ",\"text\":" + quoted(text)
            + ",\"strict\":" + read(strict, text, isCurrency)
            + ",\"lenient\":" + read(lenient, clean, isCurrency)
            + ",\"digits\":" + read(plain, digits, false) + signs(isCurrency, plain) + "}");
    }

    static DecimalFormat formatFor(ULocale locale, String kind) {
        int style = switch (kind) {
            case "percent" -> NumberFormat.PERCENTSTYLE;
            case "scientific" -> NumberFormat.SCIENTIFICSTYLE;
            case "currency" -> NumberFormat.CURRENCYSTYLE;
            default -> NumberFormat.NUMBERSTYLE;
        };
        DecimalFormat format = (DecimalFormat) NumberFormat.getInstance(locale, style);
        format.setParseBigDecimal(true);
        return format;
    }

    /** What ICU writes, what a person would type for it, or one of these with mistakes. */
    String textFor(ULocale locale, String kind) {
        DecimalFormat format = formatFor(locale, kind);
        if (kind.equals("currency")) {
            Currency currency = random.nextInt(3) == 0 ? format.getCurrency() : Currency.getInstance(any(CURRENCIES));
            int style = any(new Integer[] { NumberFormat.CURRENCYSTYLE, NumberFormat.ISOCURRENCYSTYLE, NumberFormat.PLURALCURRENCYSTYLE });
            format = (DecimalFormat) NumberFormat.getInstance(locale, style);
            if (currency != null) format.setCurrency(currency);
        } else {
            format.setMaximumFractionDigits(random.nextInt(6));
        }
        String text = format.format(number());
        if (random.nextInt(3) == 0) text = typed(text);
        if (random.nextInt(2) == 0) {
            for (int times = 1 + random.nextInt(2); times > 0; times--) text = changed(text, format.getDecimalFormatSymbols());
        }
        return text;
    }

    BigDecimal number() {
        int size = 1 + random.nextInt(9);
        StringBuilder digits = new StringBuilder(random.nextInt(3) == 0 ? "-" : "");
        for (int index = 0; index < size; index++) digits.append((char) ('0' + random.nextInt(10)));
        return new BigDecimal(digits.toString()).movePointLeft(random.nextInt(2) == 0 ? 0 : random.nextInt(5));
    }

    /** With the signs of a keyboard. */
    static String typed(String text) {
        StringBuilder result = new StringBuilder();
        for (int each : text.codePoints().toArray()) {
            int digit = Character.digit(each, 10);
            if (digit >= 0) result.append((char) ('0' + digit));
            else if (each == '\u2212') result.append('-');
            else if (each == '\u2019') result.append('\'');
            else if (Character.isSpaceChar(each)) result.append(' ');
            else if (each != '\u200E' && each != '\u200F' && each != '\u061C') result.appendCodePoint(each);
        }
        return result.toString();
    }

    String changed(String text, DecimalFormatSymbols symbols) {
        if (text.isEmpty()) return text;
        int start = text.offsetByCodePoints(0, random.nextInt(text.codePointCount(0, text.length())));
        int end = text.offsetByCodePoints(start, 1);
        String sign = any(new String[] {
            any(SIGNS), symbols.getDecimalSeparatorString(), symbols.getGroupingSeparatorString(), symbols.getMinusSignString()
        });
        return switch (random.nextInt(4)) {
            case 0 -> text.substring(0, start) + text.substring(end);
            case 1 -> text.substring(0, start) + sign + text.substring(end);
            case 2 -> text.substring(0, start) + sign + text.substring(start);
            default -> text + sign;
        };
    }

    /** Without the spaces at its ends, also those that strip() keeps, such as U+00A0. */
    static String trimmed(String text) {
        int start = 0;
        int end = text.length();
        while (start < end && isSpace(text.charAt(start))) start++;
        while (end > start && isSpace(text.charAt(end - 1))) end--;
        return text.substring(start, end);
    }

    static boolean isSpace(char each) {
        return Character.isSpaceChar(each) || Character.isWhitespace(each);
    }

    static String digitsOf(String text, String decimalSign) {
        int start = 0;
        int end = text.length();
        while (start < end && !Character.isDigit(text.codePointAt(start))) start = text.offsetByCodePoints(start, 1);
        while (end > start && !Character.isDigit(text.codePointBefore(end))) end = text.offsetByCodePoints(end, -1);
        if (text.startsWith(decimalSign, start - decimalSign.length())) start -= decimalSign.length();
        return text.substring(start, end);
    }

    static String signs(boolean isCurrency, DecimalFormat format) {
        if (!isCurrency) return "";
        DecimalFormatSymbols symbols = format.getDecimalFormatSymbols();
        return ",\"decimal\":" + quoted(symbols.getDecimalSeparatorString())
            + ",\"group\":" + quoted(symbols.getGroupingSeparatorString());
    }

    /** Some languages write amounts with other signs than numbers. */
    static DecimalFormatSymbols signsOfAmounts(DecimalFormat format) {
        DecimalFormatSymbols symbols = format.getDecimalFormatSymbols();
        symbols.setDecimalSeparatorString(symbols.getMonetaryDecimalSeparatorString());
        symbols.setGroupingSeparatorString(symbols.getMonetaryGroupingSeparatorString());
        return symbols;
    }

    static String read(DecimalFormat format, String text, boolean isCurrency) {
        ParsePosition position = new ParsePosition(0);
        Number number;
        String currency = "";
        if (isCurrency) {
            CurrencyAmount amount = format.parseCurrency(text, position);
            number = amount == null ? null : amount.getNumber();
            if (amount != null) currency = ",\"currency\":" + quoted(amount.getCurrency().getCurrencyCode());
        } else {
            number = format.parse(text, position);
        }
        if (number == null) return "null";
        return "{\"number\":" + quoted(number.toString()) + currency + ",\"rest\":" + text.codePointCount(position.getIndex(), text.length()) + "}";
    }

    static String quoted(String text) {
        StringBuilder result = new StringBuilder("\"");
        for (char each : text.toCharArray()) {
            if (each == '"' || each == '\\') result.append('\\').append(each);
            else if (each < 0x20 || each > 0x7E) result.append(String.format("\\u%04X", (int) each));
            else result.append(each);
        }
        return result.append('"').toString();
    }
}
