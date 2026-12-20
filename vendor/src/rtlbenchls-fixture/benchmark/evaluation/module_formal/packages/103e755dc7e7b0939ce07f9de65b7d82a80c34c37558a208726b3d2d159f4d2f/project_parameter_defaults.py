"""Check retained integral parameter expressions against elaborated RTL defaults.

Probes are local constants in a separate compiler-only copy of the same scope.
They never change the retained source or apply a parameter override. The original
parameter type performs the same conversion that an explicit value would receive.
"""

import hashlib
import re


IDENTIFIER = re.compile(r'[A-Za-z_$][A-Za-z0-9_$]*')
EXPRESSION = re.compile(r"[A-Za-z0-9_$'()+*/%<>&|^~?:! \t\-]+")


def elaborate(source, top):
    import pyslang as sv

    tree = sv.syntax.SyntaxTree.fromText(source)
    options = sv.ast.CompilationOptions()
    options.topModules = {top}
    compilation = sv.ast.Compilation(sv.Bag([options]))
    compilation.addSyntaxTree(tree)
    roots = compilation.getRoot().topInstances
    if len(roots) != 1 or any(item.isError() for item in [
            *tree.diagnostics, *compilation.getAllDiagnostics()]):
        raise ValueError('Default parameter review requires complete configured source elaboration')
    return tree, compilation, roots[0]


def default_bindings(source, top, configured):
    import pyslang as sv

    if not isinstance(configured, dict) or not configured:
        raise ValueError('Review one nonempty retained parameter dictionary')
    masked = re.sub(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\])*"', '', source.replace('\\\n', ''), flags=re.S)
    if re.search(r'`\s*include\b|`\s*pragma\s+protect\b', masked):
        raise ValueError('Parameter review requires source without ambient includes or protected text')
    tree, compilation, instance = elaborate(source, top)
    parameters = {symbol.name: symbol for symbol in instance.body
                  if str(symbol.kind).rsplit('.', 1)[-1] == 'Parameter' and not symbol.isLocalParam}
    if not set(configured).issubset(parameters):
        raise ValueError('Retained configuration names a missing or local parameter')
    modules = []

    def visit(node):
        if str(node.kind).rsplit('.', 1)[-1] == 'ModuleDeclaration' and node.header.name.valueText == top:
            modules.append(node)

    tree.root.visit(visit)
    if len(modules) != 1:
        raise ValueError('Default parameter review needs one exact target declaration')
    module = modules[0]
    position = module.endmodule.range.start.offset
    data = source.encode()
    if data[position:position + len(b'endmodule')] != b'endmodule':
        raise ValueError('Parameter probe requires the exact original endmodule token')
    source_sha256 = hashlib.sha256(data).hexdigest()
    probes, names = [], {}
    for index, (name, expression) in enumerate(sorted(configured.items())):
        parameter = parameters[name]
        if (IDENTIFIER.fullmatch(name) is None or parameter.isType or not parameter.type.isIntegral
                or parameter.value.hasUnknown()):
            raise ValueError('Only known integral public parameter defaults are reviewed')
        if type(expression) is int:
            expression = str(expression)
        if (type(expression) is not str or not expression.strip()
                or EXPRESSION.fullmatch(expression) is None):
            raise ValueError('Retained parameter expression is outside the reviewed constant grammar')
        probe = '__rtl_benchls_default_probe_' + source_sha256[:12] + '_' + str(index)
        if instance.body.find(probe) is not None:
            raise ValueError('Default parameter probe collides with retained source')
        names[name] = probe
        probes.append('localparam type(' + name + ') ' + probe + ' = (' + expression + ');')
    review_source = (data[:position] + ('\n' + '\n'.join(probes) + '\n').encode() + data[position:]).decode()
    _, review_compilation, reviewed = elaborate(review_source, top)
    resolved = {}
    for name, probe_name in names.items():
        original = parameters[name]
        probe = reviewed.body.find(probe_name)
        if (probe is None or probe.value.hasUnknown() or str(probe.type) != str(original.type)
                or str(probe.value) != str(original.value)):
            raise ValueError('Retained parameter is not the elaborated source default: ' + name)
        resolved[name] = {'type': str(original.type), 'value': str(original.value),
                          'retained_expression': configured[name]}
    return {
        'schema': 'rtl_benchls.retained_default_parameters.v1', 'top': top,
        'source_sha256': source_sha256, 'retained_parameters': configured,
        'resolved_parameters': resolved, 'compiler_version': sv.__version__,
        'compiler_probe_sha256': hashlib.sha256(review_source.encode()).hexdigest(),
        'overrides_applied': False, 'source_bytes_changed': False,
    }
