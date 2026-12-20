"""Canonicalize exact unsigned decimal initializers emitted by Yosys.

Only literal spelling changes. Binary literals, including partial X masks, stay
unchanged. Other expressions remain for the existing native validator to reject.
"""

import re


DECIMAL_INITIALIZER = re.compile(
    r"^(\s*reg\s+(?:\[[^\]\n]+\]\s+)?[A-Za-z_$][\w$]*\s*=\s*)"
    r"(\d+)'[dD]([0-9]+)(;[ \t]*)$",
    re.MULTILINE,
)


def normalize_initializers(text):
    def replace(match):
        prefix, width_text, digits, suffix = match.groups()
        width = int(width_text)
        value = int(digits)
        if width < 1 or value.bit_length() > width:
            raise ValueError('Native decimal initializer does not fit its declared width')
        binary = format(value, f'0{width}b')
        return f"{prefix}{width}'b{binary}{suffix}"

    return DECIMAL_INITIALIZER.sub(replace, text)
