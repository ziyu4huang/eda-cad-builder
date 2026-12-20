"""Opt in to one recorded Verilog declaration compatibility option."""


CONTRACT = {
    'schema': 'rtl_benchls.declaration_frontend.v1',
    'admission_profile': 'use_before_declare_v1',
    'yosys_slang_options': ['--allow-use-before-declare'],
    'pyslang_flags': ['AllowUseBeforeDeclare'],
    'source_bytes': 'unchanged',
    'parameter_overrides': {},
}


def enabled(package):
    contract = package.get('declaration_frontend_contract')
    if contract is None:
        return False
    if contract != CONTRACT:
        raise ValueError('Unreviewed declaration frontend contract')
    return True


def slang_options(package):
    return ' --allow-use-before-declare' if enabled(package) else ''


def compilation_options(options, package):
    if enabled(package):
        import pyslang as sv

        flag = sv.ast.CompilationFlags.AllowUseBeforeDeclare
        options.flags = flag if options.flags is None else options.flags | flag
    return options
