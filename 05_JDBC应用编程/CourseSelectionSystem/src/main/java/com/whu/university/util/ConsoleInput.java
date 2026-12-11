package com.whu.university.util;

import java.io.BufferedReader;
import java.io.EOFException;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Locale;

/** 命令行输入：格式或范围错误时重新输入，输入流结束时通知菜单退出。 */
public final class ConsoleInput {

    private final BufferedReader reader;

    public ConsoleInput(BufferedReader reader) {
        this.reader = reader;
    }

    public String readLine(String prompt) throws IOException {
        System.out.print(prompt);
        String line = reader.readLine();
        if (line == null) {
            throw new EOFException();
        }
        return line.trim();
    }

    public String readRequired(String prompt, int maxLength) throws IOException {
        while (true) {
            String value = readLine(prompt);
            if (!value.isEmpty() && value.codePointCount(0, value.length()) <= maxLength) {
                return value;
            }
            System.out.println("此项不能为空，且不能超过 " + maxLength + " 个字符，请重新输入。");
        }
    }

    public String readOptional(String prompt, int maxLength) throws IOException {
        while (true) {
            String value = readLine(prompt);
            if (value.codePointCount(0, value.length()) <= maxLength) {
                return value.isEmpty() ? null : value;
            }
            System.out.println("不能超过 " + maxLength + " 个字符，请重新输入。");
        }
    }

    public String readChoice(String prompt, String... choices) throws IOException {
        while (true) {
            String value = readLine(prompt).toUpperCase(Locale.ROOT);
            for (String choice : choices) {
                if (choice.equals(value)) {
                    return value;
                }
            }
            System.out.println("请输入以下选项之一：" + String.join(" / ", choices));
        }
    }

    public long readLong(String prompt, long min, long max) throws IOException {
        while (true) {
            String text = readLine(prompt);
            try {
                long value = Long.parseLong(text);
                if (value >= min && value <= max) {
                    return value;
                }
            } catch (NumberFormatException ignored) {
                // 包括非数字、空输入及超出 long 范围的整数。
            }
            System.out.printf("请输入 %d～%d 范围内的整数。%n", min, max);
        }
    }

    public int readInt(String prompt, int min, int max) throws IOException {
        return (int) readLong(prompt, min, max);
    }

    public BigDecimal readDecimal(String prompt, BigDecimal min, BigDecimal max, int scale)
            throws IOException {
        while (true) {
            String text = readLine(prompt);
            try {
                BigDecimal value = new BigDecimal(text);
                if (value.compareTo(min) >= 0 && value.compareTo(max) <= 0) {
                    return value.setScale(scale, RoundingMode.UNNECESSARY);
                }
            } catch (NumberFormatException | ArithmeticException ignored) {
                // 拒绝格式错误、精度超限的输入，不静默舍入。
            }
            System.out.printf("请输入 %s～%s 范围内、最多 %d 位小数的数值。%n",
                    min.toPlainString(), max.toPlainString(), scale);
        }
    }

    public boolean readBoolean(String prompt) throws IOException {
        return "TRUE".equals(readChoice(prompt, "TRUE", "FALSE"));
    }
}
