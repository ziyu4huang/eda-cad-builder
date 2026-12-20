"""Score recovered RTL against its complete original Icarus event program."""

from argparse import ArgumentParser
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

sys.dont_write_bytecode = True

from event_program_addresses import canonical_lines, without_source_locations


class InvalidSubmission(ValueError):
    """The candidate does not preserve the original source interface."""


def read(path):
    return json.loads(path.read_text())


def write(path, record):
    path.write_text(json.dumps(record, indent=2) + '\n')


def digest(path):
    with path.open('rb') as stream:
        return sha256_file(stream)


def sha256_file(stream):
    # Stream compiled designs and retained commercial traces.
    checksum = sha256()
    for part in iter(lambda: stream.read(1024 * 1024), b''):
        checksum.update(part)
    return checksum.hexdigest()


def require(valid, error):
    if not valid:
        raise ValueError(error)


def load_package(descriptor):
    package = read(descriptor)
    root = descriptor.parent
    entries = list(root.rglob('*'))
    require(package['schema'] == 'rtl_benchls.module_formal_package.v1'
            and package['proof_mode'] == 'complete_event_transition_sec'
            and len(package['source_event']['commercial_controls']) ==
            package['control_evidence']['closed_named_jaspergold_controls']
            and not any(path.is_symlink() for path in entries)
            and {path.relative_to(root).as_posix() for path in entries if path.is_file()}
            == set(package['files']) | {'package.json'}, 'The recovered event package membership changed')
    for name, item in package['files'].items():
        path = root / name
        require(path.stat().st_size == item['size'] and digest(path) == item['sha256'],
                f'The recovered package artifact changed: {name}')
    return package


def decoded_source(raw, case):
    if case == '1.3-00190':
        # Slang interprets the original non-ANSI pair as a read-only four-bit port.
        # Icarus requires the same packed shape on the input declaration itself.
        pattern = r'(?m)^([ \t]*)input[ \t]+command;\s*\n[ \t]*reg[ \t]*\[3:0\][ \t]*command;'
        return re.sub(pattern, r'\1input [3:0] command;', raw, count=1)
    if case == '1.3-07822':
        # The frozen decoder instances omit only the unused trailing error output.
        pattern = r'(\bdecoder_hex_10\s+d[0-5]\s*\([^;()]*?\bHEX[0-5])(?=\s*\)\s*;)'
        return re.sub(pattern, r'\1,', raw)
    if case == '1.3-02835':
        # Both accepted original frontends resolve the four-bit output as
        # four-bit storage. Make only that redeclaration explicit for Icarus.
        if re.search(r'(?m)^[ \t]*output\s*\[3\s*:\s*0\]\s*acs_label\s*;', raw):
            return re.sub(r'(?m)^([ \t]*)reg[ \t]+acs_label[ \t]*;', r'\1reg [3:0] acs_label;', raw, count=1)
    if case == '1.3-01838':
        # The committed converter has only its two data ports. Omit the
        # nonexistent formals in the original instance and retain their lines.
        instance = r'(?ms)(\bEightToThirteen\s+module6\s*\()(.*?)(\);)'
        absent = r'\.(clk_AD|reset)\s*\(\s*\1\s*\)\s*,'
        def omit_absent_ports(match):
            ports = re.sub(absent, lambda token: re.sub(r'[^\n]', ' ', token[0]), match[2])
            return match[1] + ports + match[3]

        return re.sub(instance, omit_absent_ports, raw, count=1)
    return raw


def expand_original_parameter_macro(raw, macro):
    name, argument, expression = (macro[field] for field in ('name', 'argument', 'expression'))
    term = r"\(x <= 32'h[0-9A-Fa-f]{9}\)\s*\?\s*[0-9]+\s*:\s*"
    require(re.fullmatch(r'[A-Za-z_]\w*', name)
            and re.fullmatch(r'[A-Za-z_]\w* \+ 1', argument)
            and re.fullmatch(r'(?:' + term + r'){32}0', expression),
            'The retained parameter macro must have the original constant expression form')
    invocation = r'\x60' + re.escape(name) + r'[ \t]*\([ \t]*'
    invocation += r'[ \t]*\+[ \t]*'.join(map(re.escape, argument.split(' + ')))
    invocation += r'[ \t]*\)'
    tokens = r'//[^\n]*|/\*.*?\*/|"(?:[^"\\]|\\.)*"|(' + invocation + ')'
    expanded = re.sub(r'\bx\b', argument, expression)
    return re.sub(tokens, lambda token: expanded if token[1] else token[0], raw, flags=re.S)


def expand_original_slice_macros(raw, aliases):
    """Expand the original literal part-select aliases without exporting macros."""
    require(all(re.fullmatch(r'[A-Za-z_]\w*', name) and re.fullmatch(r'\d+:\d+', replacement)
                for name, replacement in aliases.items()), 'The original slice aliases must use literal ranges')
    token = r'//[^\n]*|/\*.*?\*/|"(?:[^"\\]|\\.)*"'
    definition = r'^[ \t]*\x60define[ \t]+(\w+)[ \t]+(\d+:\d+)[ \t]*(?=\n|$)'
    use = r'\x60([A-Za-z_]\w*)'
    defined = set()

    def expand(match):
        name, value, invoked = match.groups()
        if name in aliases and name not in defined and value == aliases[name]:
            defined.add(name)
            return ''
        return aliases[invoked] if invoked in defined else match[0]

    return re.sub('|'.join((token, definition, use)), expand, raw, flags=re.M | re.S)


def check_jk_timing_source(checked):
    """Keep the recovered cell's default macro and parenthesized timing checks."""
    branches = []
    pattern = r'(?m)^[ \t]*`(ifdef|else|endif)\b([^\n]*)'
    directives = re.findall(pattern, checked)
    if len(directives) != len(re.findall(r'`\s*(?:ifdef|else|endif)\b', checked)):
        raise InvalidSubmission('Keep the original conditional guards on separate source lines')
    for directive, argument in directives:
        argument = argument.strip()
        if directive == 'ifdef' and argument == 'functional':
            branches.append(False)
        elif directive == 'else' and not argument and branches and not branches[-1]:
            branches[-1] = True
        elif directive == 'endif' and not argument and branches:
            branches.pop()
        else:
            raise InvalidSubmission('Keep the original inactive functional alternative')
    if branches:
        raise InvalidSubmission('The original conditional must close inside the candidate')
    scope = re.compile(r'(?s)\bspecify\b(.*?)\bendspecify\b')
    original_tasks = r'(?<![\w$])\$(?:setup|hold|recovery|width)(?=\s*\()'
    checked = scope.sub(lambda block: re.sub(original_tasks, '', block[0]), checked)
    if re.search(r'\b(?:force|release|defparam)\b|(?<![\w$])observe\s*\.', checked):
        raise InvalidSubmission('The candidate must leave the measured timing scope and observer intact')
    return checked


def fixed_memory_images(event):
    return event.get('fixed_memory_images', event.get('fixed_hex_images', ()))


def validate_source(raw, libraries, package, parser):
    event = package['source_event']
    memory_image = event.get('memory_image')
    if memory_image and memory_image.get('inactive_test_image'):
        from bind_delayed_ram_image import default_binary_initializer

        require(memory_image.get('reader') == 'readmemb' and not event.get('compiler_defines'),
                'The recovered binary memory uses its original default initializer')
        raw = default_binary_initializer(raw, memory_image)
    spartan3 = event.get('xilinx_spartan3_ram', False)
    fdcpe_global = event.get('original_unisim_fdcpe_global', False)
    mdio_global = event.get('original_unisim_mdio_global', False)
    if fdcpe_global:
        require(fdcpe_global is True and package['browser_id'] == '1.3-01593'
                and not event['compilation_units']
                and set(event.get('external_vendor_models', {})) == {'FDCPE.v', 'glbl.v'},
                'Bind the exact FDCPE model and its independent original global startup root')
    if mdio_global:
        require(mdio_global is True and package['browser_id'] == '1.3-08378'
                and not event['compilation_units']
                and set(event.get('external_vendor_models', {})) == {'IOBUF.v', 'glbl.v'}
                and [name for name, port in package['ports'].items() if port['direction'] == 'inout']
                    == ['eth_mdio'],
                'Bind the exact IOBUF model, resolved public MDIO pad and separate global startup root')
    if spartan3:
        require(
            spartan3 is True and package['browser_id'] == '1.3-08709'
            and event.get('compilation_units') == []
            and list(event.get('external_vendor_models', {})) == ['RAMB16_S18_S18.v', 'glbl.v']
            and event.get('frozen_conditional_macros') == {
                'VENDOR_XILINX': True, 'SPARTAN3': True, 'VENDOR_ALTERA': False, 'VENDOR_ANY': False,
            }
            and {name: plan.get('legacy_model') for name, plan in event.get('physical_schedules', {}).items()}
            == {'default': False, 'legacy': True},
            'Bind the original Spartan-3 wrapper, primitive and separate startup root',
        )
    gowin = event.get('gowin_gsr_root', False)
    if gowin:
        require(gowin is True and not event.get('unisim_source') and not event.get('compiler_defines')
                and not event.get('interface_parameter_overrides') and not event.get('compiler_parameter_overrides')
                and event.get('compilation_units') == ['libraries/GSR.v'],
                'Bind the original Gowin default parameters and immutable GSR root')
    parameter_macro = event.get('original_parameter_macro')
    if parameter_macro:
        raw = expand_original_parameter_macro(raw, parameter_macro)
    slice_macros = event.get('original_slice_macros')
    if slice_macros:
        raw = expand_original_slice_macros(raw, slice_macros)
    bare_parameter = event.get('original_bare_parameter_instance')
    if bare_parameter:
        module, instance, value = (bare_parameter[name] for name in ('module', 'instance', 'value'))
        require(all(re.fullmatch(r'[A-Za-z_][A-Za-z0-9_$]*', name) for name in (module, instance))
                and type(value) is int and value >= 0, 'The original bare instance uses one nonnegative parameter')
        # Icarus treats this legacy module syntax as a positional override. Slang expects parentheses.
        pattern = rf'(?m)^([ \t]*{re.escape(module)}[ \t]+)#[ \t]*{value}([ \t]+{re.escape(instance)}[ \t]*\()'
        raw = re.sub(pattern, lambda match: f'{match[1]}#({value}){match[2]}', raw, count=1)
    macros = event.get('original_literal_macros')
    if macros:
        require(all(re.fullmatch(r'[A-Za-z_]\w*', name)
                    and re.fullmatch(r'\d+(?:[ \t]*[+*][ \t]*\d+)*', expression)
                    for name, expression in macros.items()),
                'Retain the exact original numeric header expressions')
        # Match preprocessor tokens outside strings and comments. Expanding
        # the literal spelling without added parentheses retains precedence.
        tokens = r'//[^\n]*|/\*.*?\*/|"(?:[^"\\]|\\.)*"'
        inline_definitions = event.get('original_inline_literal_definitions', False)
        if inline_definitions:
            require(inline_definitions is True, 'Use only the original inline literal definitions')
            tokens += r'|^[ \t]*\x60define[ \t]+(?P<name>[A-Za-z_]\w*)[ \t]+(?P<value>[^\n]*?)[ \t]*$'
        tokens += r'|\x60(?P<use>[A-Za-z_][\w$]*)'
        seen_definitions = set()

        def expand_literal(token):
            definition = token.groupdict().get('name')
            if definition is not None:
                if definition not in seen_definitions and macros.get(definition) == token['value']:
                    seen_definitions.add(definition)
                    return ''
                return token[0]
            return macros.get(token['use'], token[0])

        raw = re.sub(tokens, expand_literal, raw, flags=re.S | re.M)
    vendor = event.get('unisim_source')
    if vendor:
        from frozen_unisim_source import source_view

        require(not event.get('compiler_defines') and event.get('compilation_units') == ['libraries/glbl.v'],
                'Bind the original default UNISIM compiler and immutable glbl unit')
        try:
            raw, inspected = source_view(raw, vendor)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    else:
        inspected = raw
    if event.get('original_efuse_zero_default'):
        from bind_delayed_ram_image import select_default_efuse_startup

        require(event['original_efuse_zero_default'] is True and package['browser_id'] == '1.3-03217'
                and event.get('compilation_timescale') == '1ps/1ps' and not event.get('compiler_defines')
                and not event.get('argument_runs') and not event.get('compilation_units'),
                'Use the original default eFuse startup and timing without runtime file arguments')
        try:
            raw = inspected = select_default_efuse_startup(parser, raw)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    inactive_regions = event.get('original_inactive_source_regions', ())
    if inactive_regions:
        require(not event.get('compiler_defines') and not event.get('frozen_conditional_macros'),
                'Keep the original empty macro configuration for the retained inactive source')
        require(len(set(inactive_regions)) == len(inactive_regions)
                and all(region.startswith(('`ifdef ', '`ifndef ')) and region.strip() == region
                        for region in inactive_regions),
                'Inactive source checks must bind distinct full original preprocessor regions')
        # Exempt only exact disabled regions from lexical inspection. The
        # original bytes still pass to the parser and compiler.
        for region in inactive_regions:
            inspected = re.sub(r'(?m)^[ \t]*' + re.escape(region) + r'[ \t]*(?=\n|$)', '', inspected, count=1)
    default_conditionals = event.get('inactive_default_conditionals')
    if default_conditionals:
        require(not event.get('compiler_defines') and not event.get('frozen_conditional_macros'),
                'The inactive source branches require the original empty macro configuration')
        block = re.escape(default_conditionals['block'])
        prefix = re.escape(default_conditionals['else_prefix'])
        # Inspect only the default-active branch. Compile the original source
        # below so the preprocessor still enforces the published configuration.
        inspected = re.sub(r'(?m)^' + block + r'(?=\n|$)', '', inspected, count=1)
        inspected = re.sub(r'(?m)^' + prefix + r"([^`]+?)^[ \t]*`endif[ \t]*(?=\n|$)",
                           r'\1', inspected, count=1)
    inactive_startup = event.get('inactive_default_initialization')
    configuration = event.get('original_inactive_configuration')
    pmi_profiles = event.get('lattice_pmi_profiles')
    if inactive_startup:
        require(not event.get('compiler_defines') and not event.get('frozen_conditional_macros'),
                'The exact inactive startup scaffold requires the reviewed default preprocessing')
        empty_parameter = event.get('inactive_image_parameter')
        if empty_parameter:
            from bind_delayed_ram_image import verify_empty_parameter

            try:
                verify_empty_parameter(parser, raw, package['top'], empty_parameter,
                                       event.get('inactive_image_default', ''))
            except ValueError as error:
                raise InvalidSubmission(str(error)) from error
        if pmi_profiles:
            from bind_delayed_ram_image import inspect_pmi_initial_blocks

            require(configuration and empty_parameter == 'pmi_init_file', 'Bind the original PMI startup parameters')
            try:
                inspected = inspect_pmi_initial_blocks(parser, raw, package['top'],
                                                       (inactive_startup, configuration['block']))
            except ValueError as error:
                raise InvalidSubmission(str(error)) from error
        else:
            inspected = re.sub(r'(?m)^' + re.escape(inactive_startup) + r'(?=\n|$)', '', raw, count=1)
            if not empty_parameter:
                raw = inspected
    assertion = event.get('original_simulation_assertion')
    if assertion:
        # Slang still elaborates the untouched source and its frozen checker.
        # Exempt only the original assertion block from the directive check.
        inspected = re.sub(r'(?m)^' + re.escape(assertion) + r'(?=\n|$)', '', inspected, count=1)
    configuration_count = 0
    if configuration:
        require(not event.get('compiler_parameter_overrides') and not event.get('interface_parameter_overrides'),
                'Check the original configuration without parameter overrides')
        if not pmi_profiles:
            block = re.escape(configuration['block'])
            inspected, configuration_count = re.subn(r'(?m)^' + block + r'(?=\n|$)', '', inspected, count=1)
    diagnostic = event.get('original_startup_display')
    if diagnostic:
        require(re.fullmatch(r'[ \t]*initial begin\n[ \t]*\$display\("%m : [A-Za-z0-9_ ]+\."\);\n[ \t]*end',
                             diagnostic), 'The retained startup diagnostic must print only its original fixed text')
        inspected = re.sub(r'(?m)^' + re.escape(diagnostic) + r'(?=\n|$)', '', inspected, count=1)
    procedural_diagnostic = event.get('original_procedural_display')
    if procedural_diagnostic:
        data_argument = r'[A-Za-z_]\w*(?:\[\d+:\d+\])?'
        format_string = r'"(?:[^"\\\n]|\\[nrt"\\])*"'
        require(re.fullmatch(r'[ \t]*\$display\(' + format_string + r'(?:,\s*' + data_argument + r')+\);',
                             procedural_diagnostic),
                'The retained diagnostic may display only the original literal text and signal values')
        inspected = re.sub(r'(?m)^' + re.escape(procedural_diagnostic) + r'(?=\n|$)', '', inspected, count=1)
    if event.get('original_vga_fifo_displays'):
        require(package['browser_id'] == '1.3-01908', 'Bind diagnostic handling to the original VGA FIFO')
        for message in ('Writing while FIFO full (%m)', 'Reading while FIFO empty (%m)'):
            diagnostic = re.escape(f'$display("{message}\\n");')
            inspected = re.sub(r'(?m)^[ \t]*' + diagnostic + r'(?=\n|$)', '', inspected, count=1)
    if event.get('original_aligned_memory_displays'):
        require(package['browser_id'] == '1.3-01818', 'Bind diagnostic handling to the original aligned memory')
        for call in (
            '$display("Error: Unaligned memory read at address %h", address);',
            '$display("Memory read: Address = %h, Data = %h", address, data_out);',
            '$display("Error: Unaligned memory write at address %h", address);',
            '$display("Memory write: Address = %h, Data = %h", address, data_in);',
        ):
            inspected = re.sub(r'(?m)^[ \t]*' + re.escape(call) + r'[ \t]*$', '', inspected, count=1)
    if event.get('original_clock_reset_monitor'):
        require(package['browser_id'] == '1.3-03409' and package['top'] == 'origen_147520',
                'Bind the diagnostic to the original clock and reset generator')
        for call in (
            '$monitor("Time %t: out = %b", $time, out);',
            '$display("Time %t: out changed to %b", $time, out);',
        ):
            inspected = re.sub(r'(?m)^[ \t]*' + re.escape(call) + r'[ \t]*$', '', inspected, count=1)
    if event.get('original_mux_probe_display'):
        require(package['browser_id'] == '1.3-06544' and package['top'] == 'origen_019582',
                'Bind the feedback diagnostics to the original stimulus driver')
        for message, arguments in (
            ('Error en tiempo %0t, data_cond=%b, data_estructural=%b',
             r'\$time,\s*data_cond,\s*data_estructural'),
            ('Tiempo=%0t, data_cond=%b, data_estructural=%b, contador_cond=%0d, contador_estr=%0d',
             r'\$time,\s*data_cond,\s*data_estructural,\s*contador_cond,\s*contador_estr'),
        ):
            call = r'\$display\(\s*"' + re.escape(message) + r'",\s*' + arguments + r'\s*\)\s*;'
            inspected = re.sub(call, '', inspected, count=1)
    if event.get('original_ide_displays'):
        require(package['browser_id'] == '1.3-01720', 'Bind diagnostic handling to the original IDE controller')
        for call in (
            '$display("fake_ide module initialized");',
            '$display("Read operation: addr=%b, data=%h", ide_da, data_out);',
            '$display("Write operation: addr=%b, data=%h", ide_da, ide_data_bus[7:0]);',
        ):
            inspected = re.sub(r'(?m)^[ \t]*' + re.escape(call) + r'[ \t]*$', '', inspected, count=1)
    if event.get('original_cache_assertion_displays'):
        require(package['browser_id'] in ('2.1-00003', '2.3-00003') and package['top'] == 'cache',
                'The cache diagnostics belong to the exact retained completion source')
        for call in (
            '$display("Assertion Failed: recuse[cache_id][addr_index] == recent_use_counter");',
            '$display("Assertion Failed: read_block == addr_index");',
        ):
            inspected = re.sub(r'(?m)^[ \t]*' + re.escape(call) + r'[ \t]*$', '', inspected, count=1)
    sram_diagnostics = event.get('original_sram_diagnostics')
    if sram_diagnostics:
        data_argument = r'(?:addr[01](?:_reg)?|din0_reg|wmask0_reg|mem\[addr[01]_reg\])'
        fixed_message = r'"[ A-Za-z0-9_=%:!]+"'
        reviewed_call = r'\$display\(\s*\$time,\s*' + fixed_message + r'(?:,\s*' + data_argument + r')+\s*\);'
        require(package['browser_id'] == '1.3-00344' and len(sram_diagnostics) == len(set(sram_diagnostics)) == 4
                and all(re.fullmatch(reviewed_call, call) for call in sram_diagnostics),
                'Preserve the four archived SRAM diagnostic call forms and their signal arguments')
        for call in sram_diagnostics:
            tokens = re.findall(r'"[^"]+"|\$?[A-Za-z_]\w*|[^\s]', call)
            statement = r'(?<![\w$])' + r'\s*'.join(map(re.escape, tokens))
            inspected = re.sub(statement, '', inspected, count=1)
    checked = re.sub(r'//[^\n]*|/\*.*?\*/|"(?:[^"\\]|\\.)*"', ' ', inspected, flags=re.S)
    if sram_diagnostics and re.search(r'\x60|\b(?:timeunit|timeprecision|observe|defparam|force|release)\b', checked):
        raise InvalidSubmission('Preserve the archived SRAM timing inherited from each simulation configuration')
    if spartan3 and re.search(r'\b(?:glbl|observe|force|release|defparam)\b', checked):
        raise InvalidSubmission('Keep the frozen startup and observer outside the submitted RAM')
    if event.get('frozen_vendor_mif') or pmi_profiles:
        # Only the packaged child models may trigger vendor file IO. The
        # submitted top cannot call an internal vendor task or override a
        # frozen child's file parameters through a hierarchical reference.
        hierarchical = r'(?:\w|\]|\\[^\s]+)\s*\.\s*[A-Za-z_$\\]'
        if re.search(hierarchical, checked) or re.search(r'\b(?:defparam|force|release)\b', checked):
            raise InvalidSubmission('Keep the original vendor memory model and its file access isolated')
    if event.get('original_plaintext_protect'):
        require(event['original_plaintext_protect'] is True and not event.get('compiler_defines'),
                'The original plaintext timing cell has no compiler defines')
        marker = r'(?m)^[ \t]*`(protect|endprotect)[ \t]*$'
        markers = re.findall(marker, checked)
        if markers not in ([], ['protect', 'endprotect']) or re.findall(marker, raw) != markers:
            raise InvalidSubmission('Use only the original bare plaintext protection markers')
        # Both the masked source and the enclosed RTL still pass the usual checks.
        checked = re.sub(marker, '', checked)
        raw = re.sub(marker, '', raw)
    if gowin:
        # Only the retained read-only alias may name the independent root.
        alias = r'\bassign\s+grstn\s*=\s*GSREN\s*==\s*\?\s*GSR\s*\.\s*GSRO\s*:\s*1\x27b1\s*;'
        remaining, aliases = re.subn(alias, '', checked)
        settings_text = re.sub(r'//[^\n]*|/\*.*?\*/', ' ', inspected, flags=re.S)
        inactive = r'\bparameter\s+(?:string\s+)?GSREN\s*=\s*"false"\s*;'
        if aliases > 1 or re.search(r'\bGSR\b', remaining) or (aliases and not re.search(inactive, settings_text)):
            raise InvalidSubmission('Keep the original inactive read of the frozen Gowin GSR root')
    table_macro = event.get('original_table_macro')
    if table_macro:
        name = table_macro['name']
        values = table_macro['indices']
        require(re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*', name)
                and all(type(index) is int and index >= 0 for index in values) and values,
                'The original table macro must have named nonnegative literal indices')
        definition = re.escape(table_macro['definition'])
        checked = re.sub(r'(?m)^[ \t]*' + definition + r'[ \t]*$', '', checked, count=1)
        indices = '|'.join(map(str, values))
        invocation = rf'(?m)^[ \t]*`{name}\((?:{indices})\)[ \t]*$'
        checked = re.sub(invocation, '', checked)
    allowed_directives = {'timescale'}
    select_default_nettype_none = False
    if event.get('original_default_nettype_none'):
        require(event['original_default_nettype_none'] is True and package['task_id'] == '2.1'
                and package['top'] == 'aes_key_mem',
                'Keep the original AES standalone net declarations')
        defaults = list(re.finditer(r'(?m)^[ \t]*\x60default_nettype[ \t]+none[ \t]*$', checked))
        modules = re.search(r'\bmodule\b', checked)
        if (len(defaults) > 1 or modules is None or (defaults and defaults[0].end() > modules.start())
                or len(re.findall(r'\x60\s*default_nettype\b', checked)) != len(defaults)):
            raise InvalidSubmission('Preserve the original default_nettype none before the module')
        allowed_directives.add('default_nettype')
        select_default_nettype_none = not defaults
    inactive_dff_timing = event.get('original_inactive_dff_timing')
    if inactive_dff_timing:
        require(package['browser_id'] == '1.3-06914' and package['top'] == 'origen_130801',
                'Keep the original timing checks scoped to the sibling DFF wrapper')
        wrapper = r'(?s)\bmodule\s+d_flip_flop\b(?:(?!\bendmodule\b).)*\bendmodule\b'
        timing_block = r'(?s)\bspecify\b.*?\bendspecify\b'
        original_tokens = re.sub(r'\s+', '', inactive_dff_timing)

        def permit_original_checks(module):
            def mask_exact_timing(block):
                if re.sub(r'\s+', '', block[0]) == original_tokens:
                    return re.sub(r'\$(?:setup|hold)\b', '', block[0])
                return block[0]

            return re.sub(timing_block, mask_exact_timing, module[0])

        checked = re.sub(wrapper, permit_original_checks, checked)
    if event.get('original_specify_profiles'):
        require(event['original_specify_profiles'] is True and not event.get('compiler_defines')
                and not event.get('frozen_conditional_macros'),
                'Keep both original timing modes under the same empty macro settings')
        original_block = event.get('original_specify_block')
        if original_block:
            proof_text = re.sub(r'//[^\n]*|/\*.*?\*/', ' ', inspected, flags=re.S)
            blocks = re.findall(r'\bspecify\b.*?\bendspecify\b', proof_text, flags=re.S)
            tokens = re.compile(r'\$?[A-Za-z_]\w*|[0-9]+|\S')
            if len(blocks) != 1 or tokens.findall(blocks[0]) != tokens.findall(original_block):
                raise InvalidSubmission('Keep the original specify checks and their limits')
        checked = check_jk_timing_source(checked)
        allowed_directives.update(('ifdef', 'else', 'endif'))
    if event.get('original_shift_reset_macro'):
        require(package['browser_id'] == '1.3-02697'
                and event['frozen_conditional_macros'] == {'ASYNC_RESET': False},
                'Keep the original guarded reset macro')
        guard = (r'(?m)^[ \t]*\x60ifndef[ \t]+ASYNC_RESET[ \t]*\n'
                 r'[ \t]*\x60define[ \t]+ASYNC_RESET[ \t]+0[ \t]*\n'
                 r'[ \t]*\x60endif[ \t]*$')
        checked = re.sub(guard, '', checked, count=1)
        checked = re.sub(r'\x60[ \t]*ASYNC_RESET\b', 'ASYNC_RESET', checked)
    frozen_macros = event.get('frozen_conditional_macros', {})
    if frozen_macros:
        active = event.get('compiler_defines', [])
        require(all(re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*', name) and type(value) is bool
                    for name, value in frozen_macros.items())
                and set(active) == {name for name, value in frozen_macros.items() if value},
                'The original compiler settings must bind identical active macros')
        guards = re.findall(r'(?m)^[ \t]*`(?:ifdef|ifndef)[ \t]+(\w+)[ \t]*$', checked)
        guard_lines = re.findall(r'`\s*(?:ifdef|ifndef|else|endif)\b', checked)
        boundaries = re.findall(r'(?m)^[ \t]*`(?:else|endif)[ \t]*$', checked)
        if not set(guards) <= frozen_macros.keys() or len(guards) + len(boundaries) != len(guard_lines):
            raise InvalidSubmission('Only the original named conditional compilation guards may be used')
        allowed_directives.update(('ifdef', 'ifndef', 'else', 'endif'))
    directives = set(re.findall(r'`\s*(\w+)', checked))
    pure_functions = {'$bits', '$clog2', '$signed', '$unsigned', '$size', '$left', '$right',
                      '$low', '$high', '$dimensions', '$unpacked_dimensions'}
    if event.get('original_altsyncram_wrapper'):
        from altsyncram_wrapper_contract import validate as validate_altsyncram_wrapper

        try:
            validate_altsyncram_wrapper(raw, checked, package['browser_id'], event['original_altsyncram_wrapper'])
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    if event.get('original_axis_recording'):
        from axis_recording_contract import validate_scope

        try:
            validate_scope(package, checked)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
        pure_functions.update(('$fopen', '$fwrite', '$time'))
    if event.get('original_ac97_recording'):
        from ac97_recording_contract import TASKS, validate

        try:
            validate(package, raw, checked, parser)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
        pure_functions.update(TASKS)
    if event.get('fixed_uart_file_inputs'):
        from fixed_uart_file_contract import SYSTEM_TASKS, validate

        try:
            validate(package, checked, parser, raw)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
        pure_functions.update(SYSTEM_TASKS)
    if event.get('original_pin_event_record'):
        require(event['original_pin_event_record'] is True and event.get('physical_schedules'),
                'Use the original fixed public event observers')
        guarded_time = r'`ifdef[ \t]+TIMESCALE_EN\s+timeunit\s+1ps\s*;\s*timeprecision\s+1ps\s*;\s*`endif'
        isolated = re.sub(guarded_time, ' ', checked, count=1) if frozen_macros.get('TIMESCALE_EN') is False else checked
        if re.search(r'(?:\w|\]|\\[^\s]+)\s*\.\s*[A-Za-z_$\\]', isolated) or re.search(
                r'\b(?:observe|defparam|force|release|timescale|timeunit|timeprecision)\b', isolated):
            raise InvalidSubmission('Keep the original public event observer independent of the submitted top')
    if event.get('original_real_rom_math'):
        require(event['original_real_rom_math'] is True and package['browser_id'] == '1.3-04136',
                'Use the original quadrature ROM mathematical functions')
        pure_functions.update(('$sin', '$rtoi'))
    if event.get('original_real_clock_divider'):
        require(event['original_real_clock_divider'] is True and package['browser_id'] == '1.3-07837',
                'Use the original real-to-integer clock divider conversion')
        pure_functions.add('$rtoi')
    rom_images = fixed_memory_images(event)
    if memory_image:
        reader = memory_image.get('reader', 'readmemh')
        require(reader in ('readmemh', 'readmemb'), 'Use the original packaged memory initialization dialect')
        pure_functions.add('$' + reader)
    if rom_images:
        require(not memory_image, 'Use one original ROM initialization profile')
        pure_functions.update('$' + image.get('reader', 'readmemh') for image in rom_images)
    stimulus = event.get('original_stimulus_waveform')
    oh_controller = event.get('original_oh_controller')
    if oh_controller:
        from dv_controller_contract import validate as validate_oh_controller

        try:
            validate_oh_controller(raw, checked, package['browser_id'], package['top'])
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
        pure_functions.update(('$value', '$plusargs', '$random', '$display', '$dumpfile', '$dumpvars'))
        allowed_directives.update(('ifdef', 'ifndef', 'else', 'endif'))
    scoped_stimulus = event.get('original_scoped_stimulus')
    if scoped_stimulus:
        from scoped_stimulus_contract import validate as validate_scoped_stimulus

        try:
            validate_scoped_stimulus(raw, checked, package['browser_id'], package['top'], scoped_stimulus['unit'])
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
        pure_functions.update(('$dumpfile', '$dumpvars'))
    if stimulus:
        from stimulus_waveform_contract import source_schedule, validate_bare_dump

        try:
            if stimulus.get('terminal_active'):
                validate_bare_dump(raw, checked, package['top'], stimulus['filename'])
            else:
                schedule = source_schedule(raw, parser, package['top'], stimulus['filename'])
                require(schedule.outputs == stimulus['outputs'], 'The complete stimulus waveform interface must match.')
        except (AttributeError, KeyError, ValueError) as error:
            raise InvalidSubmission(str(error)) from error
        pure_functions.update(('$dumpfile', '$dumpvars'))
    result_driver = event.get('original_result_driver')
    if result_driver:
        from result_driver_contract import validate

        require(event.get('original_terminal_task') == '$stop;', 'Preserve the original stop event in the result driver.')
        try:
            validate(raw, result_driver['skeleton_sha256'])
        except (KeyError, ValueError) as error:
            raise InvalidSubmission(str(error)) from error
        pure_functions.update(('$display', '$time', '$stop'))
    terminal_task = event.get('original_terminal_task')
    if terminal_task and not result_driver:
        require(terminal_task == '$finish;', 'The packaged terminal behavior must use the original bare finish statement.')
        checked, finish_count = re.subn(r'(?<!\w)\$finish\s*;', '', checked)
        if finish_count > 1:
            raise InvalidSubmission('The case allows one original simulation finish statement.')
    if event.get('original_delay_random_startup'):
        require(package['browser_id'] == '1.3-03734', 'Bind the random startup to the original delay case')
        checked, count = re.subn(r'\binitial\s+delay_sel\s*=\s*\$random\s*;', '', checked, count=1)
        if count != 1:
            raise InvalidSubmission('Keep the original one-time random delay selection')
    if (directives - allowed_directives or set(re.findall(r'\$[A-Za-z_]\w*', checked)) - pure_functions
            or re.search(r'\b(?:bind|import|export)\b', checked)):
        raise InvalidSubmission('The candidate must use self-contained synthesizable RTL in the frozen source context')
    oscillator = event.get('oscillator_programs')
    if oscillator:
        requirements = {
            '1.3-00094': ('PWRDN_EN', 'AUTO_PWRDN', 'OUT_DIV'),
            '1.3-02352': ('PWRDN_EN', 'AUTO_PWRDN', 'HARDIP_DIV', 'FABRIC_DIV', 'OSC_FREQ'),
        }
        names = requirements[package['browser_id']]
        declarations = re.findall(r'\bparameter\s+(\w+)\s*=', checked)
        if declarations != list(names) or len(re.findall(r'\bparameter\b', checked)) != len(names):
            raise InvalidSubmission('Keep the original oscillator parameter declarations')
        for name in names:
            count = 2 if name == 'OSC_FREQ' else 1
            if len(re.findall(rf'\b{name}\b', checked)) != count:
                raise InvalidSubmission('Keep the original oscillator parameter dependencies')
        if 'OSC_FREQ' in names:
            hardware = re.sub(r'//[^\n]*|/\*.*?\*/', ' ', inspected, flags=re.S)
            partition = r'\bif\s*\(\s*\(*\s*OSC_FREQ\s*==\s*"25k"\s*\)+'
            if not re.search(partition, hardware):
                raise InvalidSubmission('Keep the two original oscillator frequency classes')
    normalized = decoded_source(raw, package['browser_id'])
    if parameter_macro or select_default_nettype_none:
        normalized = '`default_nettype none\n' + normalized
    if memory_image:
        from bind_delayed_ram_image import bind, verify_binary_initializer

        try:
            if memory_image.get('reader') == 'readmemb' and 'target' in memory_image:
                normalized = verify_binary_initializer(parser, normalized, memory_image['filename'], memory_image['target'])
            elif memory_image.get('reader') == 'readmemb':
                normalized = verify_binary_initializer(parser, normalized, memory_image['filename'])
            else:
                normalized = bind(parser, normalized, package['top'], memory_image['filename'])
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    if rom_images:
        from bind_delayed_ram_image import verify_fixed_hex_initializers

        try:
            normalized = verify_fixed_hex_initializers(parser, normalized, package['top'], rom_images)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    gate_timing = package['source_event'].get('gate_timing')
    rounding_timing = package['source_event'].get('rounding_timing')
    compilation_timescale = package['source_event'].get('compilation_timescale')
    if event.get('alternate_inherited_timescale') and (
            'timescale' in directives or re.search(r'\btime(?:unit|precision)\b', checked)):
        raise InvalidSubmission('The candidate must inherit both frozen compilation time units')
    if compilation_timescale:
        timing = [re.sub(r'\s+', '', entry) for entry in
                  re.findall(r'\x60[ \t]*timescale[ \t]+([^\n]+)', checked)]
        if timing not in ([], [compilation_timescale]) or re.search(r'\btime(?:unit|precision)\b', checked):
            raise InvalidSubmission('The submitted RTL must keep the original compilation time unit and precision')
    if gate_timing or rounding_timing:
        timing_scope = gate_timing or rounding_timing
        timing = re.findall(r'`\s*timescale[^\n]*', checked)
        if timing not in ([], [timing_scope['timescale']]) or re.search(r'\btime(?:unit|precision)\b', checked):
            raise InvalidSubmission('The submitted gates must preserve the original timing units')
        if gate_timing and not timing:
            normalized = timing_scope['timescale'] + '\n' + normalized
    manager = parser.SourceManager() if frozen_macros else None

    def syntax(text):
        if oh_controller:
            from dv_controller_contract import inspect

            text = inspect(text)
        if scoped_stimulus:
            from scoped_stimulus_contract import inspect

            text = inspect(text)
        if not frozen_macros:
            return parser.syntax.SyntaxTree.fromText(text)
        preprocessor = parser.parsing.PreprocessorOptions()
        preprocessor.predefines = active
        return parser.syntax.SyntaxTree.fromText(text, manager, options=parser.Bag([preprocessor]))

    tree = syntax(normalized)
    top = package['top']
    module_scope = event.get('register_file') or event.get('passive_output_alias')
    wrapper_core = event.get('reviewed_wrapper_cores', {}).get(sha256(raw.encode()).hexdigest())
    owned_modules = event.get('original_owned_modules')
    if module_scope:
        from register_file_alias_proof import module_tokens
        try:
            modules = module_tokens(tree)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
        if (top not in modules or set(modules) & set(module_scope['immutable_modules'])
                or directives or re.search(r'\btime(?:unit|precision)\b', checked)):
            raise InvalidSubmission('Keep the original packed interface, inherited units, and immutable dependencies')
    elif wrapper_core or owned_modules:
        from register_file_alias_proof import module_tokens

        try:
            modules = module_tokens(tree)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
        if wrapper_core and set(modules) != {top, wrapper_core}:
            raise InvalidSubmission('The archived output wrapper lost its exact local core')
        if owned_modules and (top not in modules or not set(modules) <= set(owned_modules)):
            raise InvalidSubmission('A candidate may define only the original case-owned modules')
    elif str(tree.root.kind) != 'SyntaxKind.ModuleDeclaration' or tree.root.header.name.valueText != top:
        raise InvalidSubmission('Declare the single original candidate-owned top module')
    if configuration_count:
        blank_lines = re.compile(r'(?m)^[ \t]*\n')
        expected_block = blank_lines.sub('', configuration['block']).strip()
        if not any(
            str(member.kind) == 'SyntaxKind.InitialBlock'
            and blank_lines.sub('', str(member)).strip().endswith(expected_block)
            for member in tree.root.members
        ):
            raise InvalidSubmission('Keep the inactive configuration check at the original module scope')
    settings = parser.ast.CompilationOptions()
    settings.flags |= parser.ast.CompilationFlags.AllowUseBeforeDeclare
    unisim_global = vendor or spartan3 or fdcpe_global or mdio_global
    settings.topModules = {top, 'glbl'} if unisim_global else {top, 'GSR'} if gowin else {top}
    overrides = event.get('interface_parameter_overrides', {})
    require(all(re.fullmatch(r'[A-Za-z_$][A-Za-z0-9_$]*', name)
                and type(value) is int and value >= 0 for name, value in overrides.items()),
            'The recovered parameter configuration must bind explicit nonnegative integers')
    if 'compiler_parameter_overrides' in event:
        require(event['compiler_parameter_overrides'] == overrides,
                'The source compiler and public interface must use the same original configuration')
    settings.paramOverrides = [f'{top}.{name}={value}' for name, value in overrides.items()]
    if 'interface_default_timescale' in event:
        # This fills Slang's type-checking default. Icarus still compiles the original timing.
        settings.defaultTimeScale = parser.TimeScale.fromString(event['interface_default_timescale'])
    compilation = parser.ast.Compilation(parser.Bag([settings]))
    units = [normalized, *libraries]
    if gate_timing or rounding_timing:
        units = ['\n'.join(units)]
    for text in units:
        compilation.addSyntaxTree(syntax(text))
    instances = compilation.getRoot().topInstances
    diagnostics = [str(item.code) for item in compilation.getAllDiagnostics() if item.isError()]
    expected_roots = settings.topModules
    if {instance.name for instance in instances} != expected_roots or diagnostics:
        raise InvalidSubmission('The frozen closure cannot elaborate the candidate. ' + ', '.join(sorted(set(diagnostics))))
    instance, = (item for item in instances if item.name == top)
    if configuration:
        defaults = configuration['defaults']
        actual = {}
        for member in instance.body:
            if str(member.kind) == 'SymbolKind.Parameter' and member.name in defaults:
                value = member.value.value
                if not isinstance(value, parser.SVInt) or value.hasUnknown:
                    raise InvalidSubmission('The original configuration requires known integer parameter defaults')
                actual[member.name] = int(value)
        if actual != defaults:
            raise InvalidSubmission('The original configuration must retain the published parameter defaults')
    signature = [(port.name, str(port.direction), str(port.type.canonicalType))
                 for port in instance.body.portList]
    alternate_parameters = None
    if event.get('ddr_selector_widths'):
        require(event['ddr_selector_widths'] == [4, 5] and overrides == {'MAX_LATENCY_COUNT_WIDTH': 5}
                and not frozen_macros and not parameter_macro,
                'Use the two exact original DDR selector interfaces')
        alternate_parameters = {'MAX_LATENCY_COUNT_WIDTH':4}
        replace_ranges = {'latency_shifter': ('[31:0]', '[15:0]'), 'latency_counter': ('[4:0]', '[3:0]')}
        invalid_interface = 'The DDR selector must preserve both original shifter and counter widths'
    if event.get('led_ram_profiles'):
        from altsyncram_wrapper_contract import LED_CASE, LED_PROFILES

        require(package['browser_id']==LED_CASE and event['led_ram_profiles']==LED_PROFILES and not overrides,
                'Retain the published LED buffer and the committed header settings')
        alternate_parameters = LED_PROFILES['committed_header_probe']
        replace_ranges = {'rdaddress':('[5:0]','[11:0]'), 'wraddress':('[5:0]','[11:0]')}
        invalid_interface = 'The LED buffer must preserve the interfaces at both recorded configurations'
    if alternate_parameters:
        settings.paramOverrides = [f'{top}.{name}={value}' for name,value in alternate_parameters.items()]
        alternate = parser.ast.Compilation(parser.Bag([settings]))
        for text in units:
            alternate.addSyntaxTree(syntax(text))
        alternate_roots = alternate.getRoot().topInstances
        if (len(alternate_roots) != 1 or alternate_roots[0].name != top
                or any(item.isError() for item in alternate.getAllDiagnostics())):
            raise InvalidSubmission(invalid_interface)
        alternate_signature = [(port.name, str(port.direction), str(port.type.canonicalType))
                               for port in alternate_roots[0].body.portList]
        expected_alternate = [
            (name, direction, dtype.replace(*replace_ranges[name]) if name in replace_ranges else dtype)
            for name, direction, dtype in signature
        ]
        if (alternate_signature != expected_alternate
                or any(name in replace_ranges and not dtype.endswith(replace_ranges[name][0])
                       for name, _, dtype in signature)):
            raise InvalidSubmission(invalid_interface)
    expected = package['source_event'].get('typed_interface')
    if expected is not None:
        actual = [list(row) for row in signature]
        loose_output_storage = event.get('allow_procedural_output_ports', False)
        if event.get('direct_waveform') or event.get('reviewed_wrapper_cores') or loose_output_storage:
            # A procedural reg and an ordinary driven wire have the same
            # external four-state output shape. The proof checks the drivers.
            def value_types(ports):
                return [[name, direction, re.sub(r'^reg(?=$|\[)', 'logic', dtype)
                         if direction == 'ArgumentDirection.Out' else dtype] for name, direction, dtype in ports]

            actual = value_types(actual)
            if loose_output_storage:
                expected = value_types(expected)
        if wrapper_core:
            # The exact archived wrapper spells single-bit pins as [0:0].
            actual = [[name, direction, 'logic' if dtype == 'logic[0:0]' else dtype]
                      for name, direction, dtype in actual]
        named_ports = module_scope or event.get('direct_tristate')
        matches = sorted(actual) == sorted(expected) if named_ports else actual == expected
        if not matches:
            raise InvalidSubmission('The candidate changed the typed public interface')
    return normalized, signature


def tool_paths(override):
    configured = override or os.environ.get('RTL_BENCHLS_IVERILOG') or shutil.which('iverilog')
    require(configured, 'Icarus Verilog is required for the reviewed source event proof')
    compiler = Path(configured).resolve(strict=True)
    return compiler, compiler.with_name('vvp').resolve(strict=True)


def run(output, label, command, timeout):
    command = list(map(str, command))
    write(output / f'{label}.command.json', command)
    with (output / f'{label}.log').open('xb') as log:
        subprocess.run(command, cwd=output, stdout=log, stderr=subprocess.STDOUT, timeout=timeout, check=True)
    return (output / f'{label}.log').read_text()


def canonical_digest(executable, *, register_file=False, rounding_timing=False, source_locations=True,
                     nested_source_locations=False, string_parameter_locations=False,
                     real_parameter_locations=False, callable_source_locations=False, scope_aliases=(),
                     specify_paths=False):
    checksum = sha256()
    addresses = {}
    alias_patterns = []
    normalizations = [0] * len(scope_aliases)
    for row in scope_aliases:
        alias, primary, module = (row[field] for field in ('alias', 'primary', 'module'))
        require(all(re.fullmatch(r'[A-Za-z_$][A-Za-z0-9_$]*', item) for item in (alias, primary, module)) and
                isinstance(row['copies'], int) and row['copies'] > 0,
                'The reviewed compiled module labels are invalid')
        rule = re.compile(rf'^(\S+ \.scope module, )"{re.escape(alias)}"( "{re.escape(module)}")')
        alias_patterns.append((rule, rf'\1"{primary}"\2'))
    with executable.open() as content:
        require(next(content).startswith('#! '), 'The Icarus runtime header changed')
        version = next(content)
        require(version == ':ivl_version "12.0 (stable)";\n', 'The reviewed event program uses Icarus 12.0')
        checksum.update(version.encode())
        lines = canonical_lines(content, addresses, specify_paths=specify_paths)
        if not source_locations:
            lines = without_source_locations(lines, nested=nested_source_locations,
                                             string_parameters=string_parameter_locations,
                                             real_parameters=real_parameter_locations,
                                             callables=callable_source_locations)
        for line in lines:
            if '.scope module, ' in line:
                for index, (rule, replacement) in enumerate(alias_patterns):
                    line, count = rule.subn(replacement, line, count=1)
                    normalizations[index] += count
            if line.startswith(':vpi_module "'):
                # Installation directories vary across equivalent Icarus builds.
                match = re.fullmatch(r':vpi_module "([^"\n]+)";\n', line)
                require(match, 'The Icarus module header changed')
                line = f':vpi_module "{Path(match[1]).name}";\n'
            if register_file:
                # The immutable child binding is encoded in the actual event graph.
                line = re.sub(r'(\.scope module, )"[^"\n]+"( "aeMB2_gprf" )',
                              r'\1"__reviewed_private_instance"\2', line)
            if rounding_timing:
                line = re.sub(r'(\.(?:net|var) )"sticky_bit"(?=[ ,])', r'\1"sticky"', line)
            checksum.update(line.encode())
    require(all(actual in (0, row['copies']) for actual, row in zip(normalizations, scope_aliases, strict=True)),
            'The private label must bind every copy of the reviewed module')
    return checksum.hexdigest()


def compilation_libraries(root, event):
    libraries = [(Path(name).name, (root / name).read_bytes()) for name in event['compilation_units']]
    external = event.get('external_vendor_models', {})
    if not external:
        return libraries
    configured = os.environ.get('RTL_BENCHLS_VENDOR_MODEL_DIR')
    require(configured, 'Set RTL_BENCHLS_VENDOR_MODEL_DIR to the directory containing the original vendor model.')
    directory = Path(configured)
    for name, expected in external.items():
        require(re.fullmatch(r'[A-Za-z0-9_][A-Za-z0-9_.-]*\.(?:v|sv)', name)
                and re.fullmatch(r'[0-9a-f]{64}', expected), 'The recorded vendor model binding is invalid.')
        data = (directory / name).read_bytes()
        require(sha256(data).hexdigest() == expected, f'The vendor model {name} differs from the qualified source.')
        libraries.append((name, data))
    require(len(libraries) == len({name for name, _ in libraries}),
            'Compilation library names must be unique in the frozen source closure.')
    return libraries


def library_text(data):
    """Decode trusted RTL for type inspection while leaving compiler files byte-exact."""
    try:
        text = data.decode()
    except UnicodeDecodeError:
        token = rb'//[^\n]*|/\*.*?\*/|"(?:[^"\\]|\\.)*"'
        clean = re.sub(token, lambda m: m[0].decode(errors='replace').encode() if m[0].startswith(b'/') else m[0],
                       data, flags=re.S)
        text = clean.decode()
    if sha256(data).hexdigest() in {
        'bd97605e64d62196b1fb4fc977dadd0f1b8a38c58f77b568312825a97e8d5fdb',
        'b8fcaab11387c1a62c538c70a121cfbb1f5f05dbc7b0848d6142f10e322f7df2',
        'ea7ca75d7d5739c0819a4748ac65386417932a4f0814395e4afa15ef0732f537',
        'a78fb7bd9bb91cbe716cb4e2f318183a0fbbd4848cf38fdc363c53f309c37f61',
    }:
        # Slang requires explicit packed filename casts in these pinned
        # converters. Icarus still uses the byte-exact vendor source.
        calls = r'\$fopen\((in_file|out_file), ("[rw]")\)'
        text = re.sub(calls, r"$fopen(string'(\1), \2)", text, count=4)
    return text


def vendor_memory_images(root, package, executable, runtime):
    profile = package['source_event']['frozen_vendor_mif']
    names = set(profile['images'])
    require(all(re.fullmatch(r'[A-Za-z0-9_][A-Za-z0-9_.-]*\.mif', name) is not None
                and 'fixtures/' + name in package['files'] for name in names),
            'Bind each original vendor image to a packaged MIF')
    compiled = executable.read_text()
    modules = set(re.findall(r'\.scope module, "[^"\n]+" "([^"\n]+)"', compiled))
    allowed = {*profile['module_types'], package['top']}
    if runtime:
        allowed.add('observe')
    binding = r'(?m)^\S+ \.param/str "(?:init_file|lpm_file)"[ \d]+, (.+);$'
    filenames = set(re.findall(binding, compiled))
    if not modules <= allowed or not filenames <= {f'"{name}"' for name in names}:
        raise InvalidSubmission('The compiled closure accesses a vendor model or memory file outside the original scope')
    if runtime:
        for name in sorted(names):
            shutil.copyfile(root / 'fixtures' / name, executable.parent / name)


def source_program(root, package, candidate, output, compiler, bench=None, timeout=150, *,
                   specify_paths=None, stimulus_file=None, legacy_model=None, inherited_timescale=None,
                   macro_profile=None, image_profile=None):
    output.mkdir()
    event = package['source_event']
    oh_controller = event.get('original_oh_controller')
    if oh_controller:
        from dv_controller_contract import compile_context

        require(bench is None, 'Use the original OH caller as the complete observer')
        image, _ = compile_context(root, oh_controller['files'], output, candidate, compiler, timeout, run)
        return image
    vendor = event.get('unisim_source')
    candidate_first = event.get('candidate_first', bool(event.get('argument_runs')))
    source = output / ('candidate.sv' if candidate_first else 'candidate.v')
    top = package['top']
    if event.get('original_scoped_stimulus'):
        from scoped_stimulus_contract import ORIGINAL_TOP, restore

        require(bench is None and not event.get('compilation_units'),
                'Reproduce the original standalone dump hierarchy')
        candidate = restore(candidate, package['browser_id'], top)
        top = ORIGINAL_TOP
    timescale = event.get('compilation_timescale')
    if inherited_timescale is not None:
        require(not timescale and inherited_timescale == event.get('alternate_inherited_timescale'),
                'The alternate source time unit must match the packaged compilation profile')
        timescale = inherited_timescale
    if timescale:
        require(re.fullmatch(r'(?:1|10|100)(?:s|ms|us|ns|ps|fs)/(?:1|10|100)(?:s|ms|us|ns|ps|fs)', timescale) is not None,
                'The packaged compilation time unit and precision are invalid')
        candidate = f'\x60timescale {timescale}\n' + candidate
    if vendor:
        lines = vendor['source_padding_lines']
        require(type(lines) is int and 0 <= lines <= 256,
                'Retain the original UNISIM source coordinates')
        candidate = '\n' * lines + candidate
    source.write_text(candidate)
    local_libraries = []
    for name, data in compilation_libraries(root, event):
        (output / name).write_bytes(data)
        local_libraries.append(name)
    inputs = [source.name, *local_libraries]
    if bench:
        shutil.copyfile(bench, output / 'observe.sv')
        if event.get('original_observer_vectors') or stimulus_file is not None:
            require(event['original_observer_vectors'] is True, 'Use the fixed original observer input file')
            fixed = stimulus_file or 'fixtures/stimulus.txt'
            require(re.fullmatch(r'fixtures/stimulus(?:_[A-Za-z0-9_-]+)?\.txt', fixed)
                    and fixed in package['files'], 'Bind the exact frozen stimulus for this replay')
            shutil.copyfile(root / fixed, output / 'stimulus.txt')
        if event.get('memory_image'):
            image = event['memory_image']
            shutil.copyfile(root / image['path'], output / image['filename'])
        for image in fixed_memory_images(event):
            shutil.copyfile(root / image['path'], output / image['filename'])
        for name, path in event.get('fixed_uart_file_inputs', {}).items():
            shutil.copyfile(root / path, output / name)
        images = event.get('altsyncram_image_profiles')
        if images:
            require(set(images) == {'stock', 'authored'} and image_profile in images,
                    'Use one of the two verified original VGA RAM initialization views')
            file = images[image_profile]
            require(file == f'fixtures/{image_profile}_display.mif' and file in package['files'],
                    'Bind only the packaged initialization file at the original RAM path')
            shutil.copyfile(root / file, output / 'display.mif')
        if candidate_first:
            inputs.append('observe.sv')
        else:
            inputs.insert(0, 'observe.sv')
        top = 'observe'
    executable = output / 'image.vvp'
    compiler_defines = event.get('compiler_defines', [])
    if macro_profile is not None:
        profiles = event.get('original_macro_profiles', {})
        guards = event.get('frozen_conditional_macros', {})
        require(macro_profile in profiles and all(name in guards for name in profiles[macro_profile]),
                'Use only the fixed macro settings for the named original profile')
        compiler_defines = profiles[macro_profile]
    defines = [f'-D{value}' for value in compiler_defines]
    if legacy_model is not None:
        require(event.get('xilinx_spartan3_ram') is True and type(legacy_model) is bool,
                'Only the recovered Spartan-3 RAM can select the archived legacy model')
        if legacy_model:
            defines.append('-Dlegacy_model')
    assertions = ['-gno-assertions'] if event.get('original_simulation_assertion') else []
    overrides = event.get('compiler_parameter_overrides', {})
    params = [f'-P{top}.{name}={value}' for name, value in overrides.items()] if bench is None else []
    unisim_global = (vendor or event.get('xilinx_spartan3_ram') or event.get('original_unisim_fdcpe_global')
                     or event.get('original_unisim_mdio_global'))
    extra_roots = ['-s', 'glbl'] if unisim_global else (
        ['-s', 'GSR'] if event.get('gowin_gsr_root') else []
    )
    timing = []
    if specify_paths is not None:
        require(type(specify_paths) is bool and event.get('original_specify_profiles') is True,
                'Only an explicitly reviewed timing profile may override specify compilation')
        timing.append('-gspecify' if specify_paths else '-gno-specify')
    isolation = ['-u'] if event.get('original_pin_event_record') else []
    run(output, 'compile', [compiler, '-g2012', *isolation, *defines, *assertions, *params, *timing, '-Mall=compiler_inputs.txt', '-s', top,
                            *extra_roots,
                            '-o', executable.name, *inputs], timeout)
    require(set((output / 'compiler_inputs.txt').read_text().splitlines()) == set(inputs),
            'Icarus read a file outside the frozen source closure')
    if event.get('frozen_vendor_mif'):
        vendor_memory_images(root, package, executable, bench is not None)
    if event.get('original_altsyncram_wrapper'):
        from altsyncram_wrapper_contract import check_compiled as check_altsyncram

        try:
            check_altsyncram(executable, package['top'], bench is not None,
                             has_image=bool(event.get('altsyncram_image_profiles')))
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    if event.get('fixed_uart_file_inputs'):
        from fixed_uart_file_contract import check_compiled

        try:
            check_compiled(executable, bench is not None, package['browser_id'])
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    if event.get('memory_image'):
        from bind_delayed_ram_image import check_compiled_reader

        try:
            image = event['memory_image']
            check_compiled_reader(executable, image['filename'], image.get('reader', 'readmemh'))
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    rom_images = fixed_memory_images(event)
    if rom_images:
        from bind_delayed_ram_image import check_compiled_hex_initializers

        try:
            if bench and event.get('original_observer_vectors'):
                check_compiled_hex_initializers(executable, rom_images, observer_vectors=True)
            else:
                check_compiled_hex_initializers(executable, rom_images)
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    if event.get('lattice_pmi_profiles'):
        from bind_delayed_ram_image import check_compiled_hex_initializers, check_compiled_reader

        try:
            if bench:
                check_compiled_reader(executable, 'stimulus.txt', 'readmemb', required=True)
            else:
                check_compiled_hex_initializers(executable, [])
        except ValueError as error:
            raise InvalidSubmission(str(error)) from error
    return executable


def observations(log, width, count):
    pins = re.findall(r'^PUBLIC_PIN (\d+) ([01xz]+)$', log, re.M)
    require(len(pins) == count and all(int(index) == sequence and len(bits) == width
                                     for sequence, (index, bits) in enumerate(pins)),
            'The physical replay did not produce its complete ordered public observations')
    return [bits for _, bits in pins]


def observed_pin_events(log, width):
    end = re.findall(r'^PIN_END (\d+)$', log, re.M)
    rows = re.findall(r'^PIN_EVENT (\d+) ([01xz]+)$', log, re.M)
    require(len(end) == 1 and rows, 'The timed observer must report its original final time and public events')
    stop = int(end[0])
    result = []
    for time, bits in rows:
        tick = int(time)
        require(len(bits) == width and 0 <= tick <= stop and (not result or tick >= result[-1][0]),
                'Keep all public events in physical time order and at their original pin width')
        if result and result[-1][0] == tick:
            require(result[-1][1] == bits, 'Observers must record the same settled pins within a timestamp')
        elif not result or result[-1][1] != bits:
            result.append([tick, bits])
    require(result[0][0] == 0, 'The observer must preserve the settled time-zero outputs')
    return {'end': stop, 'events': result}


def compare_pin_events(expected, observed, schedule):
    require(expected['end'] == observed['end'], 'The replay did not finish at its original time')
    reference, submission = dict(expected['events']), dict(observed['events'])
    common_width = len(reference[0])
    left = right = 'x' * common_width
    mismatch = None
    for tick in sorted(reference.keys() | submission.keys()):
        left, right = reference.get(tick, left), submission.get(tick, right)
        if left == right:
            continue
        known_difference = any(a in '01' and a != b for a, b in zip(left, right, strict=True))
        witness = {'schedule': schedule, 'sample': tick, 'time': tick, 'reference': left, 'submission': right,
                   'defined_reference_difference': known_difference}
        if known_difference:
            return witness
        if mismatch is None:
            mismatch = witness
    return mismatch


def terminal_observation(log, time_unit='ps'):
    rows = re.findall(r'^TERMINAL ([01]) (\d+) (\d+)$', log, re.M)
    require(len(rows) == 1, 'The timed source replay must return one terminal observation.')
    complete, count, time = rows[0]
    require(time_unit in ('s', 'ps'), 'Use the original packaged terminal time unit.')
    return {'bench_completed': complete == '1', 'samples': int(count), f'time_{time_unit}': int(time)}


def stimulus_observations(log, width, terminal, *, terminal_active=False):
    ticks = terminal['time_s']
    floor = list(range(ticks))
    readings = {}
    for name in ('ACTIVE', 'SETTLED'):
        points = re.findall(rf'^{name} (\d+) ([01xz]{{{width}}})$', log, re.M)
        indices = [int(index) for index, _ in points]
        limit = [*floor, ticks] if name == 'ACTIVE' and terminal_active else floor
        optional = ((name == 'ACTIVE' and not terminal_active) or (name == 'SETTLED' and terminal_active))
        optional = optional and indices == [*floor, ticks]
        require(indices == limit or optional,
                'The timed stimulus must expose both regions of every live tick.')
        readings[name] = [pins for _, pins in points]
    final, = re.findall(rf'^FINAL_PINS ([01xz]{{{width}}})$', log, re.M)
    tail = readings['ACTIVE'][ticks:] if terminal_active else []
    require(terminal['samples'] == 2*ticks+1+len(tail) and not terminal['bench_completed']
            and (terminal_active or readings['ACTIVE'][ticks:] in ([], [final]))
            and readings['SETTLED'][ticks:] in ([], [final]),
            'The final public pins must match the terminating active edge.')
    live = [bit for point in zip(readings['ACTIVE'][:ticks], readings['SETTLED'][:ticks], strict=True) for bit in point]
    return [*live, *tail, final]


def physical_replay(root, package, candidate, output, compiler, simulator, timeout):
    event = package['source_event']
    oh_controller = event.get('original_oh_controller')
    if oh_controller:
        from dv_controller_contract import controller_trace, public_timeline
        from scoped_stimulus_contract import compare

        image = source_program(root, package, candidate, output, compiler, timeout=timeout)
        try:
            log = run(image.parent, 'source', [simulator, '-n', image.name], timeout)
        finally:
            image.unlink()
        record = public_timeline(controller_trace(image.parent / 'waveform.vcd', log))
        return len(record['events']), compare(read(root / oh_controller['pins']), record)
    scoped_stimulus = event.get('original_scoped_stimulus')
    if scoped_stimulus:
        from scoped_stimulus_contract import DUMP, compare, waveform

        image = source_program(root, package, candidate, output, compiler, timeout=timeout)
        try:
            trace = run(output, 'source', [simulator, '-n', image.name], timeout)
        finally:
            image.unlink()
        record = waveform(output / DUMP, trace, scoped_stimulus['outputs'], scoped_stimulus['unit'])
        return len(record['events']), compare(read(root / scoped_stimulus['pins']), record)

    floating_pins = frozenset(event.get('original_floating_pins', ()))
    require(all(type(pin) is int and 0 <= pin < package['output_bits'] for pin in floating_pins),
            'Bind every original floating pin to an exact public output position')

    observed_releases = floating_pins
    if event.get('original_divider_release'):
        public = {name: (port['direction'], len(port['bits']))
                  for name, port in package['ports'].items() if port['direction'] != 'input'}
        require(event['original_divider_release'] is True and package['browser_id'] == '1.3-07664'
                and public == {'OUT': ('output', 32)} and package['output_bits'] == 32,
                'Bind conditionally released values to the original 32-bit divider output')
        observed_releases = frozenset(range(32))
    if event.get('observe_parallel_io_release'):
        public = {name: (port['direction'], len(port['bits']))
                  for name, port in package['ports'].items() if port['direction'] != 'input'}
        require(package['browser_id'] == '1.3-07209' and package['output_bits'] == 32
                and public == dict.fromkeys(('DATA', 'PortA', 'PortB', 'PortC'), ('inout', 8)),
                'Bind the resolved release behavior to the exact original PPI pads')
        observed_releases = frozenset(range(package['output_bits']))

    def known_difference(before, after):
        return any(a != b and (a in '01' or (a == 'z' and pin in observed_releases))
                   for pin, (a, b) in enumerate(zip(before, after, strict=True)))

    clock_waveform = package['source_event'].get('original_clock_waveform')
    if clock_waveform:
        from clock_waveform import compare, waveform

        altera_clock = event.get('original_altera_pll_clock')
        if altera_clock:
            require(altera_clock is True and not event['compilation_units']
                    and set(event.get('external_vendor_models', {})) == {'first_model_icarus.sv'}
                    and package['output_bits'] in (3, 7),
                    'Bind the original Altera clock replay to the pinned vendor context and all public pins')
        else:
            require(event.get('unisim_source'),
                    'The original clock waveform must bind the immutable vendor startup scope')
        image = source_program(root, package, candidate, output, compiler, root / clock_waveform['bench'], timeout)
        trace = run(output, 'source', [simulator, '-n', image.name], timeout)
        image.unlink()
        width = package['output_bits']
        actual = waveform(trace, width, clock_waveform['period_ps'], clock_waveform['cycles'])
        reference = read(root / clock_waveform['pins'])
        require(reference['end_ps'] == actual['end_ps'], 'The original clock observation must use the same end time')
        return len(actual['events']) + len(actual['edge_samples']), compare(reference, actual, width)

    argument_runs = package['source_event'].get('argument_runs')
    if argument_runs:
        require_defined_fault = package['source_event'].get('require_defined_reference_fault', False)
        image = source_program(root, package, candidate, output, compiler, root / 'fixtures/observe.sv', timeout)
        try:
            count = 0
            witness = None
            for label, scenario in argument_runs.items():
                trace = run(output, label, [simulator, '-n', image.name, *scenario['arguments']], timeout)
                expected = scenario['reference']
                require(all(value[pin] == 'z' for value in expected for pin in floating_pins),
                        'Every designated floating pin must retain its original high impedance')
                actual = observations(trace, package['output_bits'], len(expected))
                for index, (prior, proposed) in enumerate(zip(expected, actual, strict=True)):
                    if prior == proposed:
                        continue
                    defined = require_defined_fault and known_difference(prior, proposed)
                    if witness is None or (defined and not witness['defined_reference_difference']):
                        witness = {'sample': index, 'reference': prior, 'submission': proposed, 'schedule': label}
                        if require_defined_fault:
                            witness['defined_reference_difference'] = defined
                count += len(actual)
            return count, witness
        finally:
            image.unlink()
    gate_timing = package['source_event'].get('gate_timing')
    if gate_timing:
        from cla_static_event_program import timed_pins, timed_witness

        image = source_program(root, package, candidate, output, compiler, root / 'fixtures/observe.sv', timeout)
        trace = run(output, 'source', [simulator, '-n', image.name], timeout)
        image.unlink()
        reference = (root / gate_timing['timed_observations']).read_text().splitlines()
        candidate_pins = timed_pins(trace)
        return len(candidate_pins), timed_witness(reference, candidate_pins)

    schedules = package['source_event'].get('physical_schedules')
    axis_recording = package['source_event'].get('original_axis_recording')
    ac97_recording = event.get('original_ac97_recording')
    uart_file_inputs = package['source_event'].get('fixed_uart_file_inputs')
    require_defined_fault = package['source_event'].get('require_defined_reference_fault', False)
    plans = schedules or {'original': {'bench': 'fixtures/observe.sv', 'pins': 'fixtures/observations.json'}}
    if schedules:
        output.mkdir()
    count = 0
    witness = None
    for name, plan in plans.items():
        target = output / name if schedules else output
        image = source_program(root, package, candidate, target, compiler, root / plan['bench'], timeout,
                               specify_paths=plan.get('specify_paths'), stimulus_file=plan.get('stimulus'),
                               legacy_model=plan.get('legacy_model'),
                               inherited_timescale=plan.get('inherited_timescale'), macro_profile=plan.get('macro_profile'),
                               image_profile=plan.get('image_profile'))
        recording_difference = None
        try:
            if axis_recording or ac97_recording:
                if axis_recording:
                    from axis_recording_contract import compare, execute
                else:
                    from ac97_recording_contract import compare, execute

                try:
                    trace, artifact = execute(target, simulator, image, timeout, run)
                except ValueError as error:
                    raise InvalidSubmission(str(error)) from error
                recording_difference = compare(root / plan['recording'], artifact, name)
            elif uart_file_inputs:
                from fixed_uart_file_contract import __file__ as uart_runner

                trace = run(target, 'source', [sys.executable, '-B', uart_runner, simulator, image.name], timeout)
            else:
                trace = run(target, 'source', [simulator, '-n', image.name], timeout)
        finally:
            image.unlink()
        expected = read(root / plan['pins'])
        pin_width = plan.get('output_bits', package['output_bits'])
        require(type(pin_width) is int and pin_width > 0, 'Use the declared output width for the physical schedule')
        if package['source_event'].get('original_pin_event_record'):
            actual_events = observed_pin_events(trace, pin_width)
            count += len(expected['events'])
            difference = compare_pin_events(expected, actual_events, name)
            if difference and (witness is None or not witness.get('defined_reference_difference')):
                witness = difference
            continue
        require(all(value[pin] == 'z' for value in expected for pin in floating_pins),
                'Every designated floating pin must retain its original high impedance')
        expected_termination = plan.get('terminal')
        termination_difference = None
        if expected_termination is None:
            actual = observations(trace, pin_width, len(expected))
        else:
            terminal_task = package['source_event'].get('original_terminal_task')
            require((terminal_task == '$finish;'
                     or terminal_task == '$stop;' and package['source_event'].get('original_result_driver'))
                    and len(expected) == expected_termination['samples'],
                    'The public samples must bind the original terminal observation.')
            actual_termination = terminal_observation(trace, plan.get('terminal_unit', 'ps'))
            if terminal_task == '$stop;' and not actual_termination['bench_completed']:
                stops = [int(tick) for tick in re.findall(r'\$stop called at (\d+) \(1s\)', trace)]
                require(stops == [actual_termination['time_s']],
                        'The result driver must preserve the source stop event and its exact time.')
            stimulus = package['source_event'].get('original_stimulus_waveform')
            if stimulus:
                from stimulus_waveform_contract import verify_vcd

                actual = stimulus_observations(
                    trace, package['output_bits'], actual_termination, terminal_active=stimulus.get('terminal_active', False),
                )
                settled = [*actual[1:2*actual_termination['time_s']:2], actual[-1]]
                verify_vcd(target / stimulus['filename'], stimulus['outputs'], settled, '1s')
            else:
                actual = observations(trace, pin_width, actual_termination['samples'])
            if actual_termination != expected_termination:
                termination_difference = {
                    'kind': 'simulation_termination', 'schedule': name,
                    'reference': expected_termination, 'submission': actual_termination,
                    'defined_reference_difference': True,
                }
        count += len(actual)
        if witness is None or witness.get('defined_reference_difference') is False:
            for index, (prior, proposed) in enumerate(zip(expected, actual, strict=termination_difference is None)):
                if prior == proposed:
                    continue
                is_fault = not require_defined_fault or known_difference(prior, proposed)
                if witness is None or is_fault:
                    witness = {'sample': index, 'reference': prior, 'submission': proposed}
                    if schedules:
                        witness['schedule'] = name
                    if require_defined_fault:
                        witness['defined_reference_difference'] = is_fault
                if is_fault:
                    break
        if termination_difference and (witness is None or witness.get('defined_reference_difference') is False):
            witness = termination_difference
        if recording_difference and (witness is None or witness.get('defined_reference_difference') is False):
            witness = recording_difference
    return count, witness


def replay_time_advance(root, package, candidate, output, compiler, simulator, timeout, program_hash, *, plan=None):
    """Use a proved zero-time cycle to test whether a candidate advances time."""
    event = package['source_event']
    plan = plan if plan is not None else event['zero_time_probe']
    require(digest(compiler) == plan['iverilog_sha256'] and digest(simulator) == plan['vvp_sha256'],
            'The nonadvancement proof requires the reviewed Icarus compiler and runtime')
    image = source_program(root, package, candidate, output, compiler, root / plan['bench'], timeout)
    command = ['stdbuf', '-oL', str(simulator), '-n', image.name, *plan['arguments']]
    write(output / 'probe.command.json', command)
    log = output / 'probe.log'
    try:
        with log.open('xb') as stream:
            try:
                code = subprocess.run(command, cwd=output, stdout=stream, stderr=subprocess.STDOUT,
                                      timeout=min(timeout, plan['timeout_seconds'])).returncode
            except subprocess.TimeoutExpired:
                code = None
    finally:
        image.unlink()
    pattern = re.compile(r'^(BEFORE|AFTER) (\d+) ([01xz]+) ([01xz]+)$')
    rows = []
    for line in log.read_text().splitlines():
        row = pattern.fullmatch(line)
        if row is None:
            continue
        label, tick, inputs, pins = row.groups()
        rows.append({'event': label, 'time': int(tick), 'inputs': inputs, 'pins': pins})
    result = {'status': 'probe_inconclusive', 'exit_code': code, 'events': rows}
    before = plan['before']
    if code in (0, None) and rows and rows[0] == before:
        continuation = rows[1:]
        if len(continuation) == 1:
            after = continuation[0]
            if (after['event'] == 'AFTER' and after['time'] == plan['observation_time']
                    and after['inputs'] == plan['driven_inputs'] and len(after['pins']) == package['output_bits']):
                result['status'] = 'advanced_past_reference_cycle'
                return result, {
                    'kind': 'time_advance', 'inputs': after['inputs'], 'cycle_time': plan.get('cycle_time', before['time']),
                    'reference_advances': False, 'submission_time': after['time'], 'submission_pins': after['pins'],
                }
        elif not continuation and code is None:
            # Timeout confirms the expected prefix. The exact compiled program
            # and its reviewed queue proof establish nonadvancement.
            if program_hash == event['reference_program_sha256']:
                result['status'] = 'reference_cycle_proved'
            else:
                result['status'] = 'timeout_without_cycle_proof'
    return result, None


def paired_specify_digest(default, enabled):
    return sha256(f'default:{default}\nspecify:{enabled}\n'.encode()).hexdigest()


def program_digest(root, package, candidate, output, compiler, timeout, *, specify_paths=None, pmi_profile=None,
                   legacy_model=None):
    event = package['source_event']
    if event.get('ddr_selector_widths') or event.get('led_ram_profiles'):
        profiles = event['physical_schedules']
        expected = (set(event['led_ram_profiles']) if event.get('led_ram_profiles')
                    else {f'width{width}' for width in event['ddr_selector_widths']})
        require(set(profiles) == expected, 'Compile the complete event program for both recorded configurations')
        output.mkdir()
        fingerprints = {}
        for name, profile in sorted(profiles.items()):
            image = source_program(root, package, candidate, output / name, compiler, root / profile['bench'],
                                   timeout, stimulus_file=profile.get('stimulus'))
            try:
                fingerprints[name] = canonical_digest(image, source_locations=False, nested_source_locations=True)
            finally:
                image.unlink()
        return sha256(json.dumps(fingerprints, sort_keys=True).encode()).hexdigest()
    oscillator_programs = event.get('oscillator_programs')
    if oscillator_programs:
        require(set(oscillator_programs) == set(event['oscillator_time_probes']),
                'Keep every original oscillator profile in the executable proof')
        output.mkdir()
        fingerprints = {}
        for name, bench in sorted(oscillator_programs.items()):
            image = source_program(root, package, candidate, output / name, compiler, root / bench, timeout)
            try:
                fingerprints[name] = canonical_digest(
                    image, source_locations=event.get('source_locations', True),
                    nested_source_locations=event.get('nested_source_locations', False),
                )
            finally:
                image.unlink()
        return sha256(json.dumps(fingerprints, sort_keys=True).encode()).hexdigest()
    macro_profiles = event.get('original_macro_profiles')
    if macro_profiles:
        require(set(macro_profiles) == set(event['physical_schedules']), 'Use every measured original macro profile')
        output.mkdir()
        fingerprints = {}
        for profile in sorted(macro_profiles):
            image = source_program(root, package, candidate, output / profile, compiler, timeout=timeout,
                                   macro_profile=profile)
            try:
                fingerprints[profile] = canonical_digest(
                    image, source_locations=event.get('source_locations', True),
                    nested_source_locations=event.get('nested_source_locations', False))
            finally:
                image.unlink()
        return sha256(json.dumps(fingerprints, sort_keys=True).encode()).hexdigest()
    if event.get('xilinx_spartan3_ram') and legacy_model is None:
        output.mkdir()
        digests = [
            program_digest(root, package, candidate, output / name, compiler, timeout, legacy_model=enabled)
            for name, enabled in (('default', False), ('legacy', True))
        ]
        return sha256(f'default:{digests[0]}\nlegacy:{digests[1]}\n'.encode()).hexdigest()
    if event.get('lattice_pmi_profiles') and pmi_profile is None:
        output.mkdir()
        profiles = ('default', *event['physical_schedules'])
        fingerprints = [program_digest(root, package, candidate, output / profile, compiler, timeout,
                                       pmi_profile=profile) for profile in profiles]
        return sha256(json.dumps(list(zip(profiles, fingerprints, strict=True))).encode()).hexdigest()
    if event.get('original_specify_profiles') and specify_paths is None:
        output.mkdir()
        digests = [program_digest(root, package, candidate, output / name, compiler, timeout, specify_paths=enabled)
                   for name, enabled in (('default', False), ('specify', True))]
        return paired_specify_digest(*digests)
    gate_timing = event.get('gate_timing')
    rounding_timing = event.get('rounding_timing')
    timing = gate_timing or rounding_timing
    structure = timing['structure_harness'] if timing else event.get('structure_harness')
    bench = root / structure if structure else None
    tape = None
    if pmi_profile is not None and pmi_profile != 'default':
        plan = event['physical_schedules'][pmi_profile]
        bench, tape = root / plan['bench'], plan.get('stimulus')
    alternate = event.get('alternate_inherited_timescale')
    if alternate:
        require(bench is None and not gate_timing and not timing,
                'Inherited scales compare both full root programs without a harness')
        output.mkdir()
        paths = (
            source_program(root, package, candidate, output / 'standalone', compiler, timeout=timeout),
            source_program(root, package, candidate, output / 'inherited', compiler, timeout=timeout,
                           inherited_timescale=alternate),
        )
        try:
            program_hashes = [canonical_digest(path, source_locations=event.get('source_locations', True),
                                               nested_source_locations=event.get('nested_source_locations', False))
                              for path in paths]
            return sha256(f'standalone:{program_hashes[0]}\n{alternate}:{program_hashes[1]}\n'.encode()).hexdigest()
        finally:
            for path in paths:
                path.unlink()
    image = source_program(root, package, candidate, output, compiler, bench, timeout,
                           specify_paths=specify_paths, stimulus_file=tape, legacy_model=legacy_model)
    try:
        if gate_timing:
            from cla_static_event_program import event_program

            program = event_program(image, portable=True)
            require(':ivl_version "12.0 (stable)";' in program, 'The reviewed gate program uses Icarus 12.0')
            return sha256('\n'.join(program).encode()).hexdigest()
        return canonical_digest(image, register_file=bool(event.get('register_file')),
                                rounding_timing=bool(rounding_timing),
                                source_locations=event.get('source_locations', True),
                                nested_source_locations=event.get('nested_source_locations', False),
                                string_parameter_locations=bool(event.get('gowin_gsr_root')
                                                                or event.get('string_parameter_locations')),
                                real_parameter_locations=bool(event.get('real_parameter_locations')),
                                callable_source_locations=bool(event.get('callable_source_locations')),
                                scope_aliases=event.get('scope_aliases', ()),
                                specify_paths=bool(specify_paths))
    finally:
        image.unlink()


def normalize_reference(root, package, text):
    event = package['source_event']
    projection = event.get('frozen_reference_projection')
    if projection and sha256(text.encode()).hexdigest() == package['source_binding']['source_sha256']:
        require(projection in package['files'], 'Keep the reference projection inside the verified package')
        return (root / projection).read_text()
    stateless = event.get('closed_stateless')
    if stateless and sha256(text.encode()).hexdigest() == package['source_binding']['source_sha256']:
        return (root / stateless['reference_file']).read_text()
    reviewed = event.get('direct_controller')
    if reviewed and sha256(text.encode()).hexdigest() == reviewed['original_source_sha256']:
        return (root / package['source_event']['controls']['positive']).read_text()
    return text


def evaluate_controller(root, package, candidate, output, args, parser, compiler, simulator):
    from direct_controller_event_model import compiled_event_shape, lower

    model = lower(candidate, parser, 'submitted_controller')
    image = source_program(root, package, candidate, output / 'event', compiler, timeout=args.timeout)
    shape = compiled_event_shape(image)
    program = canonical_digest(image, source_locations=False)
    count, witness = physical_replay(root, package, candidate, output / 'physical', compiler, simulator, args.timeout)
    binding = {'full_event_shape': shape, 'complete_program_sha256': program}
    result = {'source_binding': binding, 'observed_samples': count, 'public_counterexample': witness}
    if args.backend == 'commercial':
        retained = package['source_event']['commercial_controls'].get(program)
        if retained:
            verdict = 'non_equivalent' if witness else 'equivalent'
            require(retained['strict_closure'] and retained['verdict'] == verdict,
                    'The licensed proof disagrees with the physical public replay')
            result.update(behavior_preservation=verdict, benchmark_score=int(not witness),
                          retained_commercial_proof={**retained, 'licensed_starts': 0})
        else:
            result['reason'] = 'No exact closed licensed source proof applies.'
        return result
    if witness:
        return {**result, 'behavior_preservation': 'non_equivalent', 'benchmark_score': 0}

    solver = args.yosys or os.environ.get('RTL_BENCHLS_YOSYS') or shutil.which('yosys')
    require(solver, 'Yosys is needed to prove the complete capture and latch functions')
    proof = output / 'theorem'
    proof.mkdir()
    fixture = root / package['source_event']['direct_controller']['step_comparison']
    (proof / 'miter.sv').write_text(model + fixture.read_text())
    script = proof / 'event.ys'
    script.write_text('read_verilog -sv miter.sv\nprep -top controller_step_comparison -flatten\n'
                      'sat -set-def-inputs -prove all_equal 1 -dump_json difference.json\n')
    log = run(proof, 'complete_event', [solver, '-s', script.name], args.timeout)
    success = 'SAT proof finished - no model found: SUCCESS!' in log
    failure = 'SAT proof finished - model found: FAIL!' in log
    require(success != failure and (proof / 'difference.json').exists() == failure,
            'The complete state-and-capture query has no definitive verdict')
    binding['complete_assignment_functions_equal'] = success
    if success:
        result.update(behavior_preservation='equivalent', benchmark_score=1)
    else:
        result['reason'] = 'The complete arbitrary-state relation differs. The original public replay reached no difference.'
    return result


def evaluate_amplitude(root, package, candidate, output, args, compiler, simulator):
    from amplitude_event_program import bind as amplitude_binding

    event = package['source_event']
    image = source_program(root, package, candidate, output / 'event', compiler, timeout=args.timeout)
    digest = canonical_digest(image, source_locations=False)
    count, witness = physical_replay(root, package, candidate, output / 'physical', compiler, simulator, args.timeout)
    binding = {'complete_program_sha256': digest}
    result = {'source_binding': binding, 'observed_samples': count, 'public_counterexample': witness}
    if args.backend == 'commercial':
        retained = event['commercial_controls'].get(digest)
        if retained is None:
            return {**result, 'reason': 'No exact closed licensed source proof applies.'}
        verdict = 'non_equivalent' if witness else 'equivalent'
        require(retained['strict_closure'] and retained['verdict'] == verdict,
                'The exact licensed property disagrees with the original amplitude replay')
        return {**result, 'behavior_preservation': verdict, 'benchmark_score': int(not witness),
                'retained_commercial_proof': {**retained, 'licensed_starts': 0}}
    if witness:
        return {**result, 'behavior_preservation': 'non_equivalent', 'benchmark_score': 0}
    for swapped in (0, 1):
        if digest != event['direct_amplitude']['replay_programs'][str(swapped)]:
            continue
        try:
            binding['complete_pipeline'] = amplitude_binding(image, (0, 0, swapped))
        except (ValueError, KeyError, StopIteration):
            continue
        binding['proof'] = 'complete_signed_pipeline_with_commuted_sum' if swapped else 'complete_original_signed_pipeline'
        return {**result, 'behavior_preservation': 'equivalent', 'benchmark_score': 1}
    return {**result, 'reason': 'The complete timed pipeline or its exact signed arithmetic proof did not apply.'}


def evaluate_waveform(root, package, candidate, output, args, parser, compiler, simulator):
    from waveform_source_contract import stateless_waveform

    graph = stateless_waveform(candidate, parser)
    image = source_program(root, package, candidate, output / 'physical', compiler, root / 'fixtures/observe.sv', args.timeout)
    log = run(image.parent, 'complete_domain', [simulator, '-n', image.name], args.timeout)
    counts = re.findall(r'^COUNTS (\d+) (\d+) (\d+) (\d+)$', log, re.M)
    require(len(counts) == 1 and not re.search(r'(?m)^FATAL:', log), 'The complete physical domain did not execute')
    count, changed, high_z, unknown = map(int, counts[0])
    require(count == 4**10 and changed <= count and high_z + unknown <= count,
            'The 10-input four-state domain was truncated')
    differences = re.findall(r'^DIFFERENCE ([01xz]) ([01xz]) ([01xz]{8}) ([0-9a-fxz]{2}) '
                             r'([0-9a-fxz]{4}) ([0-9a-fxz]{4})$', log, re.M | re.I)
    require(len(differences) == int(changed != 0), 'A reported physical mismatch must contain an original input witness')
    witness = None
    if differences:
        clk, reset, addr, wavelength, expected, actual = differences[0]
        witness = {'clk': clk, 'rst': reset, 'pos': addr, 'wavelength': wavelength,
                   'reference': expected, 'submission': actual}
    binding = {'stateless_assignment_graph': graph}
    result = {'source_binding': binding, 'observed_samples': count, 'public_counterexample': witness,
              'different_samples': changed, 'high_impedance_samples': high_z, 'unknown_samples': unknown}
    verdict = 'non_equivalent' if witness else 'equivalent'
    score = int(not witness)
    if args.backend == 'open_source':
        return {**result, 'behavior_preservation': verdict, 'benchmark_score': score}
    digest = program_digest(root, package, candidate, output / 'event', compiler, args.timeout)
    binding['complete_program_sha256'] = digest
    retained = package['source_event']['commercial_controls'].get(digest)
    if retained is None:
        return {**result, 'reason': 'No exact closed licensed source proof applies.'}
    require(retained['strict_closure'] and retained['verdict'] == verdict,
            'The exact licensed proof disagrees with the complete waveform replay')
    return {**result, 'behavior_preservation': verdict, 'benchmark_score': score,
            'retained_commercial_proof': {**retained, 'licensed_starts': 0}}


def evaluate_paired_libraries(root, package, raw, output, args, parser, compiler, simulator):
    event = package['source_event']
    contexts = event['paired_library_contexts']
    require(set(contexts) == {'archived', 'liberty'},
            'Retain both executable views of the original mapped receiver')
    inspected = re.sub(r'//[^\n]*|/\*.*?\*/|"(?:[^"\\]|\\.)*"', ' ', raw, flags=re.S)
    if re.search(r'\b(?:observe|defparam|force|release)\b|'
                 r'(?:\w|\]|\\[^\s]+)\s*\.\s*[A-Za-z_$\\]', inspected):
        raise InvalidSubmission('Keep the committed testbench and mapped cells independent of candidate RTL')
    programs, reports, witnesses = {}, {}, {}
    for name, units in sorted(contexts.items()):
        local_event = {**event, 'compilation_units': units}
        local_package = {**package, 'source_event': local_event}
        libraries = [library_text(data) for _, data in compilation_libraries(root, local_event)]
        candidate, _ = validate_source(raw, libraries, local_package, parser)
        work = output / name
        work.mkdir()
        programs[name] = program_digest(root, local_package, candidate, work / 'event', compiler, args.timeout)
        count, witness = physical_replay(
            root, local_package, candidate, work / 'physical', compiler, simulator, args.timeout,
        )
        reports[name] = {'observed_samples': count, 'program_sha256': programs[name]}
        witnesses[name] = witness
    binding = sha256(json.dumps(programs, sort_keys=True, separators=(',', ':')).encode()).hexdigest()
    count = sum(row['observed_samples'] for row in reports.values())
    exact = programs == event['paired_reference_fingerprints']
    agreed_witness = witnesses['liberty']
    fault = (agreed_witness is not None and agreed_witness == witnesses['archived']
             and agreed_witness.get('defined_reference_difference') is True)
    equivalent = exact and all(witness is None for witness in witnesses.values())
    result = {
        'source_binding': {'complete_program_sha256': binding, 'library_programs': programs,
                           'proof': 'exact_paired_event_programs' if equivalent else None},
        'library_views': reports, 'observed_samples': count,
        'public_counterexample': agreed_witness if fault else None,
    }
    if not (fault or equivalent):
        return {**result, 'reason': 'Both cell models must preserve the original program or show the same defined fault.'}
    verdict = 'equivalent' if equivalent else 'non_equivalent'
    if args.backend == 'open_source':
        return {**result, 'behavior_preservation': verdict, 'benchmark_score': int(equivalent)}
    record = event['commercial_controls'].get(binding)
    if record:
        require(record['strict_closure'] and record['verdict'] == verdict,
                'The retained licensed check disagrees with the complete source or matched fault')
        return {**result, 'behavior_preservation': verdict, 'benchmark_score': int(equivalent),
                'retained_commercial_proof': {**record, 'licensed_starts': 0}}
    return {**result, 'reason': 'No exact closed commercial result applies to this pair of programs.'}


def evaluate(descriptor, package, source, output, args):
    root = descriptor.parent
    event = package['source_event']
    selected = args.submission or root / event['controls'][args.control]
    source_hash = digest(selected)
    result = {'schema': 'rtl_benchls.module_score.v1', 'case_id': package['case_id'],
              'task_id': package['task_id'], 'package_sha256': digest(descriptor),
              'backend': args.backend, 'control': args.control, 'proof_scope': package['scope'],
              'submission_sha256': source_hash if args.submission else None,
              'behavior_preservation': 'inconclusive', 'benchmark_score': None}
    try:
        if event.get('motor_avalon_context'):
            from motor_avalon_event_contract import InvalidCandidate, run_profiles, score

            compiler, simulator = tool_paths(args.iverilog)
            try:
                motor_avalon_interface(root, package, source, output, args, compiler)
                work = output / 'configured'
                work.mkdir()
                graphs, counts, witness = run_profiles(root, package, source, work, compiler, simulator,
                                                       args.timeout, run, digest, canonical_digest)
            except InvalidCandidate as error:
                raise InvalidSubmission(str(error)) from error
            result.update(score(package, graphs, counts, witness, args.backend))
            result['source_binding']['input_sha256'] = source_hash
            return finish_score(output, result, selected, source_hash)
        if event.get('odin_hard_memory'):
            from odin_event_contract import evaluate as evaluate_odin

            odin_interface(root, package, source, module_parser(args.pyslang_path))
            result.update(evaluate_odin(root, package, source, output, args, run, digest))
            if 'source_binding' in result:
                result['source_binding']['input_sha256'] = source_hash
            return finish_score(output, result, selected, source_hash)
        if event.get('aib_charge'):
            from aib_charge_event_contract import evaluate as evaluate_aib_charge

            parser = module_parser(args.pyslang_path)
            libraries = [library_text(data) for _, data in compilation_libraries(root, event)]
            candidate, _ = validate_source(source, libraries, package, parser)
            result.update(evaluate_aib_charge(root, package, candidate, output, args, parser, run, digest, read))
            result['source_binding']['input_sha256'] = source_hash
            return finish_score(output, result, selected, source_hash)
        compiler, simulator = tool_paths(args.iverilog)
        parser = module_parser(args.pyslang_path)
        if event.get('paired_library_contexts'):
            result.update(evaluate_paired_libraries(
                root, package, source, output, args, parser, compiler, simulator,
            ))
            result['source_binding']['input_sha256'] = source_hash
            return finish_score(output, result, selected, source_hash)
        if event.get('framebuffer'):
            from framebuffer_formal_evaluator import InvalidFramebufferSource, evaluate as framebuffer_score

            try:
                result.update(framebuffer_score(root, package, selected, output, args, parser, compiler, simulator))
            except InvalidFramebufferSource as error:
                raise InvalidSubmission(str(error)) from error
            return finish_score(output, result, selected, source_hash)
        libraries = [library_text(data) for _, data in compilation_libraries(root, event)]
        candidate, _ = validate_source(normalize_reference(root, package, source), libraries, package, parser)
        if event.get('closed_stateless'):
            from closed_stateless_source_contract import evaluate as score_stateless

            result.update(score_stateless(root, package, candidate, libraries, output, args, parser,
                                          compiler, simulator, source_hash, run, digest, require))
            return finish_score(output, result, selected, source_hash)
        if event.get('closed_transition_cut'):
            from closed_transition_source_contract import evaluate as score_transition

            result.update(score_transition(root, package, candidate, libraries, output, args,
                                           source_hash, digest, read, require))
            return finish_score(output, result, selected, source_hash)
        if event.get('direct_controller'):
            result.update(evaluate_controller(root, package, candidate, output, args, parser, compiler, simulator))
            result['source_binding']['input_sha256'] = source_hash
            return finish_score(output, result, selected, source_hash)
        if event.get('direct_amplitude'):
            result.update(evaluate_amplitude(root, package, candidate, output, args, compiler, simulator))
            result['source_binding']['input_sha256'] = source_hash
            return finish_score(output, result, selected, source_hash)
        if event.get('direct_waveform'):
            result.update(evaluate_waveform(root, package, candidate, output, args, parser, compiler, simulator))
            result['source_binding']['input_sha256'] = source_hash
            return finish_score(output, result, selected, source_hash)
        if event.get('direct_tristate'):
            from direct_tristate_contract import observation_digest, source_graph

            graph = source_graph(candidate, parser, package['top'], *event['direct_tristate']['pins'])
            count, witness = physical_replay(root, package, candidate, output / 'physical',
                                             compiler, simulator, args.timeout)
            rows = observations((output / 'physical/source.log').read_text(), package['output_bits'], count)
            table_digest = observation_digest(rows)
            result.update(observed_samples=count, public_counterexample=witness,
                          source_binding={'input_sha256': source_hash, 'complete_settled_drive_graph': graph,
                                          'all_observations_sha256': table_digest})
            if args.backend == 'open_source':
                result.update(behavior_preservation='non_equivalent' if witness else 'equivalent',
                              benchmark_score=0 if witness else 1)
            else:
                retained = event['commercial_controls'].get(table_digest)
                if retained is None:
                    result['reason'] = 'No closed licensed assertions bind this complete four-state table.'
                else:
                    verdict = 'non_equivalent' if witness else 'equivalent'
                    require(retained['strict_closure'] and retained['verdict'] == verdict,
                            'The licensed property disagrees with the exact public table')
                    result.update(behavior_preservation=verdict, benchmark_score=0 if witness else 1,
                                  retained_commercial_proof={**retained, 'licensed_starts': 0})
            return finish_score(output, result, selected, source_hash)
        register_file = event.get('register_file')
        program_hash = program_digest(root, package, candidate, output / 'event', compiler, args.timeout)
        result['source_binding'] = {'input_sha256': source_hash, 'complete_program_sha256': program_hash}
        time_witness = None
        if event.get('zero_time_probe'):
            result['time_probe'], time_witness = replay_time_advance(
                root, package, candidate, output / 'time_probe', compiler, simulator, args.timeout, program_hash,
            )
        oscillator_probes = event.get('oscillator_time_probes')
        if oscillator_probes:
            time_output = output / 'oscillator'
            time_output.mkdir()
            checked = {}
            for name, plan in oscillator_probes.items():
                replay, difference = replay_time_advance(
                    root, package, candidate, time_output / name, compiler, simulator, args.timeout, program_hash,
                    plan=plan,
                )
                checked[name] = replay
                if difference and time_witness is None:
                    time_witness = {**difference, 'schedule': name}
            result['oscillator_time_probes'] = checked
        try:
            count, witness = physical_replay(root, package, candidate, output / 'physical',
                                             compiler, simulator, args.timeout)
        except (ValueError, subprocess.SubprocessError) as error:
            if time_witness is None:
                raise
            count, witness = 0, None
            result['settled_replay_inconclusive'] = str(error)
        witness = time_witness or witness
        if event.get('routed_sdf'):
            from routed_sdf_event_contract import replay as replay_routed_sdf

            try:
                corners, sdf_witness = replay_routed_sdf(root, event, candidate, output / 'timed',
                                                         args.timeout, run, digest)
            except (OSError, ValueError, subprocess.SubprocessError) as error:
                if witness is None or not witness.get('defined_reference_difference'):
                    raise
                result['timed_replay_inconclusive'] = str(error)
            else:
                result['routed_sdf_replay'] = corners
                count += sum(record['observations'] for record in corners.values())
                if sdf_witness and (witness is None or not witness.get('defined_reference_difference')):
                    witness = sdf_witness
        single_probe_unproved = (event.get('zero_time_probe')
                                 and result['time_probe']['status'] != 'reference_cycle_proved')
        oscillator_probe_unproved = oscillator_probes and any(
            row['status'] != 'reference_cycle_proved' for row in result['oscillator_time_probes'].values()
        )
        if witness is None and (single_probe_unproved or oscillator_probe_unproved):
            result.update(observed_samples=count, public_counterexample=None,
                          reason='The time probe did not establish the original zero-time cycle for this candidate.')
            return finish_score(output, result, selected, source_hash)
        if witness is not None and witness.get('defined_reference_difference') is False:
            result.update(observed_samples=count, public_counterexample=None, first_public_difference=witness,
                          reason='The replay differs only where the reference output is unknown or undriven.')
            return finish_score(output, result, selected, source_hash)
        result.update(observed_samples=count, public_counterexample=witness)
        reference_program = event['reference_program_sha256']
        audited_equivalent = event.get('audited_equivalent_programs', {}).get(program_hash) if witness is None else None
        proof_tools = event.get('audited_proof_tools')
        if audited_equivalent and proof_tools and (digest(compiler) != proof_tools['iverilog_sha256'] or
                                                  digest(simulator) != proof_tools['vvp_sha256']):
            audited_equivalent = None
        if audited_equivalent:
            result['source_binding']['proof'] = audited_equivalent
        passive_alias = False
        enable_proof = False
        alias_contract = register_file or event.get('passive_output_alias')
        if alias_contract and witness is None and program_hash != reference_program:
            from register_file_alias_proof import proved_alias
            reference = (root / event['controls']['positive']).read_text()
            reviewed = (root / alias_contract['passive_alias_template']).read_text()
            kwargs = {} if register_file else {'output': alias_contract['output_port'],
                                               'width': alias_contract['output_width'], 'one_core_binding': True}
            passive_alias = proved_alias(parser, candidate, reference, reviewed, package['top'], **kwargs)
            if passive_alias:
                result['source_binding']['proof'] = ('original_graph_with_passive_opd_if_alias' if register_file
                                                       else 'original_graph_with_passive_output_alias')
        if event.get('one_bit_enable') and witness is None and program_hash != reference_program:
            from one_bit_enable_proof import prove_enable

            enable = event['one_bit_enable']
            reference = (root / event['controls']['positive']).read_text()
            if event.get('memory_image'):
                reference, _ = validate_source(reference, libraries, package, parser)
            require(package['ports'][enable] == {'direction': 'input', 'bits': [0]},
                    'The reviewed branch must use the original one-bit input')
            enable_proof = prove_enable(parser, candidate, reference, package['top'], enable)
            if enable_proof:
                result['source_binding']['proof'] = 'original_timed_source_with_equivalent_enable_condition'
        if args.backend == 'open_source':
            if witness:
                result.update(behavior_preservation='non_equivalent', benchmark_score=0)
            elif program_hash == reference_program or passive_alias or enable_proof or audited_equivalent:
                result.update(behavior_preservation='equivalent', benchmark_score=1)
        else:
            retained = event['commercial_controls'].get(program_hash)
            equivalent_alias = event.get('commercial_equivalent_program_aliases', {}).get(program_hash)
            if retained is None and audited_equivalent and equivalent_alias is not None:
                require(equivalent_alias == reference_program,
                        'A reviewed equivalent source must bind the exact reference program')
                retained = event['commercial_controls'].get(equivalent_alias)
                require(retained and retained['strict_closure'] and retained['verdict'] == 'equivalent',
                        'The reviewed equivalent source needs its verified licensed property')
            if (passive_alias and (register_file or retained is None)) or (enable_proof and retained is None):
                retained = event['commercial_controls'].get(reference_program)
                if retained is not None:
                    require(retained['verdict'] == 'equivalent',
                            'The proved source rewrite needs the original equivalent property')
            if retained:
                verdict = retained['verdict']
                require(bool(witness) == (verdict == 'non_equivalent'),
                        'The named JasperGold property disagrees with the physical source replay')
                result.update(behavior_preservation=verdict, benchmark_score=int(verdict == 'equivalent'),
                              retained_commercial_proof={**retained, 'licensed_starts': 0})
        if result['benchmark_score'] is None:
            result['reason'] = 'No complete program proof or exact licensed receipt applies to this submission.'
    except InvalidSubmission as error:
        if args.submission:
            result.update(behavior_preservation='not_run_invalid_source_or_interface', benchmark_score=0)
        result['reason'] = str(error)
    except (OSError, ValueError, KeyError, ImportError, StopIteration, subprocess.SubprocessError) as error:
        result['reason'] = str(error)
    return finish_score(output, result, selected, source_hash)


def finish_score(output, result, selected, source_hash):
    require(digest(selected) == source_hash, 'The candidate bytes changed while scoring')
    write(output / 'result.json', result)
    return {1: 0, 0: 1, None: 2}[result['benchmark_score']]


def module_parser(override):
    configured = override or os.environ.get('RTL_BENCHLS_PYSLANG_PATH')
    if configured:
        sys.path.insert(0, str(Path(configured).resolve(strict=True)))
    import pyslang

    return pyslang


def odin_interface(root, package, raw, parser):
    from odin_event_contract import candidate_interface

    try:
        return candidate_interface(root, package, raw, parser)
    except ValueError as error:
        raise InvalidSubmission(str(error)) from error


def motor_avalon_interface(root, package, raw, output, args, compiler):
    from motor_avalon_event_contract import InvalidCandidate, compile_context, interface

    try:
        preprocessed = compile_context(root, package, raw, output / 'interface', compiler, args.timeout,
                                       run, digest, preprocess=True)
        return interface(preprocessed, package, module_parser(args.pyslang_path), library_text)
    except InvalidCandidate as error:
        raise InvalidSubmission(str(error)) from error


def main():
    cli = ArgumentParser(description=__doc__)
    cli.add_argument('--package', type=Path, default=Path(__file__).with_name('package.json'))
    cli.add_argument('--backend', choices=('open_source', 'commercial'), default='open_source')
    cli.add_argument('--output', type=Path, required=True)
    cli.add_argument('--iverilog')
    cli.add_argument('--cver')
    cli.add_argument('--odin')
    cli.add_argument('--pyslang-path')
    cli.add_argument('--timeout', type=int, default=150)
    for option in ('yosys', 'slang-plugin', 'commercial-executable', 'commercial-runner', 'server'):
        cli.add_argument('--' + option)
    cli.add_argument('--submitted', action='store_true')
    variants = cli.add_mutually_exclusive_group(required=True)
    variants.add_argument('--submission', type=Path)
    variants.add_argument('--control', choices=('positive', 'negative'))
    variants.add_argument('--preprocess', type=Path)
    args = cli.parse_args()
    descriptor = args.package.resolve(strict=True)
    package = load_package(descriptor)
    output = args.output.resolve()
    require(not output.is_relative_to(descriptor.parent), 'Use an output directory outside the evaluator package')
    if args.preprocess:
        output.mkdir(parents=True, exist_ok=True)
        try:
            parser = module_parser(args.pyslang_path)
            event = package['source_event']
            if event.get('motor_avalon_context'):
                normalized = args.preprocess.read_text()
                compiler, _ = tool_paths(args.iverilog)
                motor_avalon_interface(descriptor.parent, package, normalized, output, args, compiler)
            elif event.get('odin_hard_memory'):
                normalized = args.preprocess.read_text()
                odin_interface(descriptor.parent, package, normalized, parser)
            elif event.get('framebuffer'):
                from framebuffer_formal_evaluator import InvalidFramebufferSource, preprocess

                try:
                    normalized, _, binding = preprocess(descriptor.parent, package, args.preprocess, parser)
                except InvalidFramebufferSource as error:
                    raise InvalidSubmission(str(error)) from error
                write(output / 'source_binding.json', binding)
            else:
                raw = normalize_reference(descriptor.parent, package, args.preprocess.read_text())
                libraries = [library_text(data) for _, data in compilation_libraries(descriptor.parent, event)]
                normalized, _ = validate_source(raw, libraries, package, parser)
        except InvalidSubmission as error:
            cli.exit(1 if args.submitted else 2, str(error) + '\n')
        (output / 'preprocessed.sv').write_text(normalized)
        return 0
    output.mkdir(parents=True)
    selected = args.submission or descriptor.parent / package['source_event']['controls'][args.control]
    return evaluate(descriptor, package, selected.read_text(), output, args)


if __name__ == '__main__':
    raise SystemExit(main())
