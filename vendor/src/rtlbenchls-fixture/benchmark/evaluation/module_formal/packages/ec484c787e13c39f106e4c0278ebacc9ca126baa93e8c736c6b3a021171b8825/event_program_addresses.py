"""Canonicalize process-local labels and optional source locations in Icarus programs."""

import re


ADDRESS = re.compile(r'(?<!\w)((?:RS_|LS_|[SLEP]_)?|[ov])0x([0-9a-f]{10,16})(?=[_/\s,;]|$)')
# Conditional specify paths place their controlling signal just before a closing parenthesis.
TIMED_ADDRESS = re.compile(r'(?<!\w)((?:RS_|LS_|[SLEPV]_)?|[ov])0x([0-9a-f]{10,16})(?=[_/\s,;)]|$)')
MODPATH_DRIVER_NAME = re.compile(r'^(v0x[0-9a-f]+_\d+ \.net \*")_m0x([0-9a-f]{10,16})(",)')
QUOTED = re.compile(r'("(?:[^"\\]|\\.)*")')
LABEL_PREFIXES = frozenset(('RS_', 'LS_', 'S_', 'L_', 'E_', 'P_', 'o', 'v'))
VVP_QUOTED = r'"(?:[^"\\]|\\.)*"'
ROOT_LOCATION = re.compile(
    rf'^(S_ADDR\d+ \.scope module, {VVP_QUOTED} {VVP_QUOTED}) \d+ \d+(?=;$)'
)
SCOPE_LOCATION = re.compile(
    rf'^(S_ADDR\d+ \.scope module, {VVP_QUOTED} {VVP_QUOTED}) \d+ \d+, \d+ \d+(?= )'
)
PARAM_LOCATION = re.compile(
    rf'^(P_ADDR\d+ \.param/l {VVP_QUOTED} \d+) \d+ \d+(?=,)'
)
STRING_PARAM_LOCATION = re.compile(
    rf'^(P_ADDR\d+ \.param/str {VVP_QUOTED} \d+) \d+ \d+(?=, {VVP_QUOTED};$)'
)
REAL_PARAM_LOCATION = re.compile(
    rf'^(P_ADDR\d+ \.param/real {VVP_QUOTED} \d+) \d+ \d+(?=, Cr<)'
)
NESTED_SCOPE_LOCATION = re.compile(
    rf'^(S_ADDR\d+ \.scope (?:generate|begin), {VVP_QUOTED} {VVP_QUOTED}) \d+ \d+, \d+ \d+(?= )'
)
CALLABLE_SCOPE_LOCATION = re.compile(
    rf'^(S_ADDR\d+ \.scope (?:task|function(?:\.\w+)*), {VVP_QUOTED} {VVP_QUOTED}) \d+ \d+, \d+ \d+(?= )'
)
VPI_LOCATION = re.compile(rf'^(\s*%vpi_call/w) \d+ \d+(?= {VVP_QUOTED})')


def canonical_lines(lines, addresses, *, specify_paths=False):
    address_pattern = TIMED_ADDRESS if specify_paths else ADDRESS
    prefixes = LABEL_PREFIXES | {'V_'} if specify_paths else LABEL_PREFIXES

    def substitute(match):
        prefix, address = match.groups()
        if prefix not in prefixes:
            raise ValueError('Unexpected executable identifier family')
        return f'{prefix}ADDR{addresses.setdefault(address, len(addresses))}'

    for line in lines:
        if specify_paths:
            # Icarus names the generated source of a delayed output after a compiler address.
            line = MODPATH_DRIVER_NAME.sub(
                lambda match: f'{match[1]}_mADDR{addresses.setdefault(match[2], len(addresses))}{match[3]}', line)
        parts = QUOTED.split(line)
        for index in range(0, len(parts), 2):
            parts[index] = address_pattern.sub(substitute, parts[index])
        yield ''.join(parts)


def normalize_vvp_addresses(raw):
    addresses = {}
    return ''.join(canonical_lines((raw,), addresses)), len(addresses)


def without_source_locations(lines, *, nested=False, string_parameters=False, real_parameters=False, callables=False):
    """Ignore source coordinates and the trailing file table, keeping scheduler instructions."""
    for line in lines:
        if line.startswith(':file_names '):
            match = re.fullmatch(r':file_names (\d+);\n', line)
            if match is None:
                raise ValueError('Malformed executable file table')
            for _ in range(int(match[1])):
                if not re.fullmatch(rf'\s+{VVP_QUOTED};\n', next(lines)):
                    raise ValueError('Malformed executable filename')
            if next(lines, None) is not None:
                raise ValueError('Unexpected instructions after the executable file table')
            return
        line = ROOT_LOCATION.sub(r'\1 0 0', line)
        line = SCOPE_LOCATION.sub(r'\1 0 0, 0 0', line)
        if nested:
            line = NESTED_SCOPE_LOCATION.sub(r'\1 0 0, 0 0', line)
            line = VPI_LOCATION.sub(r'\1 0 0', line)
        if callables:
            line = CALLABLE_SCOPE_LOCATION.sub(r'\1 0 0, 0 0', line)
        if string_parameters:
            line = STRING_PARAM_LOCATION.sub(r'\1 0 0', line)
        if real_parameters:
            line = REAL_PARAM_LOCATION.sub(r'\1 0 0', line)
        yield PARAM_LOCATION.sub(r'\1 0 0', line)
    raise ValueError('Missing executable file table')
