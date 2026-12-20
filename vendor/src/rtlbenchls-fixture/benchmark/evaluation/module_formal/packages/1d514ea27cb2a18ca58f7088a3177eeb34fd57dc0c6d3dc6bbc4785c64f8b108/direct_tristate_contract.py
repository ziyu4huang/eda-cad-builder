"""Inspect settled one-bit tri-state drivers and resolved readback at RTL defaults."""

from hashlib import sha256
import json
import re


class UnsupportedCircuit(ValueError):
    """The source needs a proof outside the ordinary combinational drive contract."""


def require(condition, reason):
    if not condition:
        raise UnsupportedCircuit(reason)


def observation_digest(rows):
    return sha256(json.dumps(rows, separators=(',', ':')).encode()).hexdigest()


def ordinary_drive(symbol):
    try:
        return symbol.driveStrength == (None, None)
    except TypeError:
        # The bundled Slang bindings do not expose explicit strength enums.
        return False


def ordinary_net(symbol):
    return (str(symbol.kind) == 'SymbolKind.Net' and symbol.netType.name in ('wire', 'tri')
            and symbol.initializer is None and symbol.delay is None and symbol.chargeStrength is None
            and ordinary_drive(symbol))


def pin_path(expression, sv, root):
    while str(expression.kind) == 'ExpressionKind.Conversion' and expression.type.bitWidth == expression.operand.type.bitWidth:
        expression = expression.operand
    if str(expression.kind) == 'ExpressionKind.ElementSelect':
        # The original parameterized ADI implementation drives bit zero of
        # both one-bit nets at its released default.
        selection = expression.selector.eval(sv.ast.EvalContext(root.body)).value
        require(isinstance(selection, sv.SVInt) and not selection.hasUnknown and int(selection) == 0
                and expression.value.type.bitWidth == 1, 'An assignment changes the entire released pin')
        expression = expression.value
    require(str(expression.kind) == 'ExpressionKind.NamedValue' and expression.type.bitWidth == 1,
            'A whole ordinary one-bit net is required')
    return expression.symbol.hierarchicalPath


def source_graph(text, sv, top, enable, data, pad, sense):
    text_without_comments = re.sub(r'//[^\n]*|/\*.*?\*/', '', text, flags=re.S)
    require(not re.search(r'\x60|\(\*|\b(?:bind|force|release|alias)\b', text_without_comments),
            'Directives, attributes and source side effects are outside this combinational contract')
    tree = sv.syntax.SyntaxTree.fromText(text)
    configuration = sv.ast.CompilationOptions()
    configuration.topModules = {top}
    compilation = sv.ast.Compilation(sv.Bag([configuration]))
    compilation.addSyntaxTree(tree)
    roots = compilation.getRoot().topInstances
    require(str(tree.root.kind) == 'SyntaxKind.ModuleDeclaration'
            and tree.root.header.name.valueText == top and len(roots) == 1
            and not any(item.isError() for item in (*tree.diagnostics, *compilation.getAllDiagnostics())),
            'The original single top module and default port contract must elaborate')
    root = roots[0]
    require(str(root.definition.unconnectedDrive) == 'UnconnectedDrive.None_', 'Implicit pull drives differ')
    ports = {port.name: port for port in root.body.portList}
    directions = {enable: 'In', data: 'In', pad: 'InOut'}
    if sense is not None:
        directions[sense] = 'Out'
    require(set(ports) == set(directions)
            and all(str(port.direction) == f'ArgumentDirection.{directions[name]}' and port.isNetPort
                    and ordinary_net(port.internalSymbol) and port.type.isIntegral and port.type.isFourState
                    and port.type.bitWidth == 1 and str(port.type.fixedRange) == '[0:0]'
                    and port.internalExpr is None and port.initializer is None
                    for name, port in ports.items()), 'The complete ordinary default port interface changed')
    path = {name: port.internalSymbol.hierarchicalPath for name, port in ports.items()}
    drivers = {}
    right_sides = {}
    net_paths = set()
    hazards = {'SymbolKind.Instance', 'SymbolKind.PrimitiveInstance', 'SymbolKind.ProceduralBlock',
               'SymbolKind.Subroutine', 'SymbolKind.NetAlias', 'SymbolKind.SpecifyBlock', 'SymbolKind.Variable'}

    def collect(node):
        kind = str(node.kind)
        if kind == 'SymbolKind.GenerateBlock' and node.isUninstantiated:
            return sv.ast.VisitAction.Skip
        require(kind not in hazards, f'State, a child or a nonordinary drive is present ({kind})')
        if kind == 'SymbolKind.Net':
            require(ordinary_net(node), 'Nonordinary wire strength or semantics change the resolution')
            net_paths.add(node.hierarchicalPath)
        if kind == 'SymbolKind.ContinuousAssign':
            require(node.delay is None and ordinary_drive(node), 'Timed or nonordinary drive strength')
            left = pin_path(node.assignment.left, sv, root)
            require(left not in drivers and left not in {path[enable], path[data]},
                    'Every local target must have one driver and inputs are read-only')
            references = set()

            def dependencies(child):
                child_kind = str(child.kind)
                require(child_kind not in ('ExpressionKind.HierarchicalValue', 'ExpressionKind.Call'),
                        'Nonlocal or effectful expression')
                if child_kind == 'ExpressionKind.NamedValue':
                    symbol = child.symbol
                    if str(symbol.kind) != 'SymbolKind.Parameter':
                        references.add(symbol.hierarchicalPath)

            right = node.assignment.right
            right.visit(dependencies)
            drivers[left] = references
            right_sides[left] = right

    root.body.visit(collect)
    aliases = {}
    if sense is not None:
        output, pad_path = path[sense], path[pad]
        require(output in right_sides and pin_path(right_sides[output], sv, root) == pad_path,
                'The readback must return the complete resolved physical pin')
        aliases[sense] = pad
        drivers.pop(output)
    require(path[pad] in drivers and set(drivers) <= net_paths, 'An ordinary local pad driver must exist')
    established = {path[enable], path[data]}
    pending = dict(drivers)
    while pending:
        ready = {name for name, reads in pending.items() if reads <= established}
        require(ready, 'The driver cone reads the resolved pin, contains feedback, or uses undriven signals')
        established.update(ready - {path[pad]})
        pending = {name: reads for name, reads in pending.items() if name not in ready}
    return {'top': top, 'port_directions': directions, 'output_aliases': aliases,
            'ordinary_drivers': len(drivers), 'default_port_bits': 1}

