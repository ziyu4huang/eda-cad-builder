"""Lower acyclic combinational source to a four-value model."""

from collections import defaultdict
from dataclasses import dataclass
import re

from direct_tristate_contract import ordinary_drive, ordinary_net, require


VALUES = '01xz'
REDUCTIONS = {
    'BitwiseAnd': ('bit_and', "2'd1", False),
    'BitwiseOr': ('bit_or', "2'd0", False),
    'BitwiseXor': ('bit_xor', "2'd0", False),
    'BitwiseNand': ('bit_and', "2'd1", True),
    'BitwiseNor': ('bit_or', "2'd0", True),
    'BitwiseXnor': ('bit_xor', "2'd0", True),
    'LogicalNot': ('bit_or', "2'd0", True),
}
RELATIONS = {'LessThan', 'LessThanEqual', 'GreaterThan', 'GreaterThanEqual'}
SHIFTS = {'LogicalShiftLeft', 'LogicalShiftRight', 'ArithmeticShiftLeft', 'ArithmeticShiftRight'}
EQUALITIES = {
    'Equality': ('bit_compare', False),
    'Inequality': ('bit_compare', True),
    'CaseEquality': ('bit_case_compare', False),
    'CaseInequality': ('bit_case_compare', True),
}
FUNCTIONS = """
    localparam [1:0] ZERO=0, ONE=1, UNKNOWN=2, RELEASED=3;

    function automatic [1:0] bit_not(input [1:0] value);
        bit_not = value == ZERO ? ONE : value == ONE ? ZERO : UNKNOWN;
    endfunction
    function automatic [1:0] bit_and(input [1:0] left, right);
        bit_and = left == ZERO || right == ZERO ? ZERO :
                  left == ONE && right == ONE ? ONE : UNKNOWN;
    endfunction
    function automatic [1:0] bit_or(input [1:0] left, right);
        bit_or = left == ONE || right == ONE ? ONE :
                 left == ZERO && right == ZERO ? ZERO : UNKNOWN;
    endfunction
    function automatic [1:0] bit_xor(input [1:0] left, right);
        bit_xor = left >= UNKNOWN || right >= UNKNOWN ? UNKNOWN :
                  left == right ? ZERO : ONE;
    endfunction
    function automatic [1:0] bit_compare(input [1:0] left, right);
        bit_compare = left >= UNKNOWN || right >= UNKNOWN ? UNKNOWN :
                      left == right ? ONE : ZERO;
    endfunction
    function automatic [1:0] bit_case_compare(input [1:0] left, right);
        bit_case_compare = left == right ? ONE : ZERO;
    endfunction
    function automatic [1:0] bit_is_binary(input [1:0] value);
        bit_is_binary = value < UNKNOWN ? ONE : ZERO;
    endfunction
    function automatic [1:0] bit_select(input [1:0] select, on_true, on_false);
        bit_select = select == ZERO ? on_false : select == ONE || on_true == on_false ? on_true : UNKNOWN;
    endfunction
    function automatic [1:0] resolve(input [1:0] left, right);
        resolve = left == RELEASED ? right : right == RELEASED || left == right ? left : UNKNOWN;
    endfunction
"""


@dataclass(frozen=True)
class Projection:
    interface: dict
    nets: dict
    drivers: dict
    expressions: tuple
    order: tuple
    output_assignments: tuple = ()

    def pins(self, direction):
        return [bit for name, (mode, _) in self.interface.items() if mode == direction for bit in self.nets[name]]

    def emit(self, name):
        inputs, outputs = self.pins('input'), self.pins('output')
        lines = [f'module {name}(input wire [{2*len(inputs)-1}:0] drives, output wire [{2*len(outputs)-1}:0] pins);',
                 FUNCTIONS]
        lines.extend(f'    wire [1:0] {bit};' for bits in self.nets.values() for bit in bits)
        for index, bit in enumerate(inputs):
            high = 2*(len(inputs)-index)-1
            lines.append(f'    assign {bit} = drives[{high}-:2];')
        for expression, code in self.expressions:
            lines.append(f'    wire [1:0] {expression} = {code};')
        for bit in self.order:
            drivers = iter(self.drivers[bit])
            resolved = next(drivers)
            for driver in drivers:
                resolved = f'resolve({resolved}, {driver})'
            lines.append(f'    assign {bit} = {resolved};')
        lines.append('    assign pins = {' + ', '.join(outputs) + '};')
        return '\n'.join([*lines, 'endmodule', ''])


def source_projection(raw, sv, top, *, allow_processes=False):
    def name_of(symbol):
        require(re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*', symbol.name), 'Use an ordinary local wire name')
        return symbol.name

    def active_items(scope):
        for symbol in scope:
            if str(symbol.kind) == 'SymbolKind.GenerateBlock':
                if not symbol.isUninstantiated:
                    yield from active_items(symbol)
            else:
                yield symbol

    def gather():
        for symbol in items:
            kind = str(symbol.kind)
            if kind == 'SymbolKind.Net':
                packed = symbol.type.fixedRange
                require(ordinary_net(symbol) and symbol.type.isFourState and not symbol.type.isSigned
                        and packed.left == packed.upper,
                        'Only ordinary unsigned nets with descending packed indices are supported')
                name = name_of(symbol)
                nets[name] = tuple(f'wire_{name}_{index}' for index in range(packed.width - 1, -1, -1))
            elif allow_processes and kind == 'SymbolKind.Variable':
                packed = symbol.type.fixedRange
                require(symbol.type.isIntegral and symbol.type.isFourState and packed.left == packed.upper
                        and symbol.initializer is None and str(symbol.lifetime) == 'VariableLifetime.Static',
                        'Use uninitialized four-state combinational variables with descending indices')
                name = name_of(symbol)
                bits = tuple(f'wire_{name}_{index}' for index in range(packed.width - 1, -1, -1))
                nets[name] = bits
                variables.update(bits)
            else:
                # Parameter and function bodies may be used to elaborate
                # widths. Runtime function calls are rejected below.
                supported = {'SymbolKind.Port', 'SymbolKind.ContinuousAssign', 'SymbolKind.Parameter',
                             'SymbolKind.Subroutine'}
                if allow_processes:
                    supported.add('SymbolKind.ProceduralBlock')
                require(kind in supported, f'Unsupported module item {kind}')
        for port in root.body.portList:
            direction = str(port.direction).rsplit('.', 1)[-1]
            require(direction in {'In', 'Out'} and (port.isNetPort or allow_processes) and port.internalExpr is None
                    and port.initializer is None and name_of(port.internalSymbol) == port.name,
                    'Preserve every original ordinary input and output wire')
            interface[port.name] = ('input' if direction == 'In' else 'output', len(nets[port.name]))

    def selection(expression):
        kind = str(expression.kind)
        if kind == 'ExpressionKind.NamedValue':
            name = name_of(expression.symbol)
            require(expression.symbol.hierarchicalPath == f'{top}.{name}', 'Use only local nets')
            return nets[name]
        if kind == 'ExpressionKind.RangeSelect':
            bits = selection(expression.value)
            packed = expression.value.type.fixedRange
            high, low = int(expression.left.constant.value), int(expression.right.constant.value)
            require(str(expression.selectionKind).endswith('.Simple') and packed.left == packed.upper
                    and packed.lower <= low <= high <= packed.upper,
                    'Keep the exact constant range selection')
            return bits[packed.upper - high:packed.upper - low + 1]
        if kind == 'ExpressionKind.ElementSelect':
            bits = selection(expression.value)
            packed = expression.value.type.fixedRange
            index = int(expression.selector.constant.value)
            require(packed.left == packed.upper and packed.lower <= index <= packed.upper,
                    'Only constant in-range net indices are supported')
            return (bits[packed.upper - index],)
        require(kind == 'ExpressionKind.Concatenation', f'Unsupported net selection {kind}')
        return tuple(bit for operand in expression.operands for bit in selection(operand))

    def expression_wire(code):
        name = f'logic_{len(expressions)}'
        expressions.append((name, code))
        return name

    def reduce_bits(bits, operation, identity):
        result = identity
        for bit in bits:
            result = expression_wire(f'{operation}({result}, {bit})')
        return result

    def all_binary(operands):
        known = "2'd1"
        for operand in operands:
            for bit in operand:
                known = expression_wire(f'bit_and({known}, bit_is_binary({bit}))')
        return known

    def arithmetic(lhs, rhs, subtract):
        # The result is entirely unknown when either operand contains X or Z.
        known = all_binary((lhs, rhs))
        carry = "2'd1" if subtract else "2'd0"
        result = []
        for left, right in zip(reversed(lhs), reversed(rhs), strict=True):
            if subtract:
                right = expression_wire(f'bit_not({right})')
            different = expression_wire(f'bit_xor({left}, {right})')
            summed = expression_wire(f'bit_xor({different}, {carry})')
            result.append(expression_wire(f"bit_select({known}, {summed}, 2'd2)"))
            carry = expression_wire(f'bit_or(bit_and({left}, {right}), bit_and({different}, {carry}))')
        return tuple(reversed(result))

    def relation(lhs, rhs, operator, signed):
        if operator in {'GreaterThan', 'GreaterThanEqual'}:
            lhs, rhs = rhs, lhs
        known = all_binary((lhs, rhs))
        less = "2'd1" if operator in {'LessThanEqual', 'GreaterThanEqual'} else "2'd0"
        for index, (left, right) in enumerate(zip(reversed(lhs), reversed(rhs), strict=True)):
            if signed and index == len(lhs) - 1:
                # In signed order a set sign bit sorts before a cleared one.
                left = expression_wire(f'bit_not({left})')
                right = expression_wire(f'bit_not({right})')
            equal = expression_wire(f'bit_compare({left}, {right})')
            smaller = expression_wire(f'bit_and(bit_not({left}), {right})')
            less = expression_wire(f'bit_select({equal}, {less}, {smaller})')
        return expression_wire(f"bit_select({known}, {less}, 2'd2)")

    def shift(lhs, rhs, operator, signed):
        width = len(lhs)
        right = operator in {'LogicalShiftRight', 'ArithmeticShiftRight'}
        fill = lhs[0] if operator == 'ArithmeticShiftRight' and signed else "2'd0"
        known = all_binary((rhs,))
        result = lhs
        for index, select in enumerate(reversed(rhs)):
            distance = min(1 << index, width)
            padding = (fill,) * distance
            shifted = padding + result[:-distance] if right else result[distance:] + padding
            result = tuple(expression_wire(f'bit_select({select}, {advanced}, {prior})')
                           for advanced, prior in zip(shifted, result, strict=True))
        return tuple(expression_wire(f"bit_select({known}, {bit}, 2'd2)") for bit in result)

    def integer_bits(value, width):
        if value.hasUnknown:
            bits = ''.join(str(value[index]) for index in range(width - 1, -1, -1))
        else:
            masked = int(value) & ((1 << width) - 1)
            bits = f'{masked:0{width}b}'
        require(len(bits) == width and set(bits) <= set(VALUES), 'Use a fixed-width four-state literal')
        return tuple(f"2'd{VALUES.index(bit)}" for bit in bits)

    def lower(expression, reads, values):
        kind = str(expression.kind).rsplit('.', 1)[-1]
        if kind == 'NamedValue' and str(expression.symbol.kind) == 'SymbolKind.Parameter':
            require(expression.type.isIntegral, 'Use the elaborated fixed-width integral parameter')
            return integer_bits(expression.symbol.value.value, expression.type.bitWidth)
        if kind in {'NamedValue', 'ElementSelect', 'RangeSelect'}:
            selected = selection(expression)
            reads.update(bit for bit in selected if bit not in values)
            return tuple(values.get(bit, bit) for bit in selected)
        if kind in {'IntegerLiteral', 'UnbasedUnsizedIntegerLiteral'}:
            return integer_bits(expression.value, expression.type.bitWidth)
        if kind == 'Conversion':
            require(expression.type.isFourState or not expression.operand.type.isFourState,
                    'Reject four-state to two-state conversions')
            operand = lower(expression.operand, reads, values)
            width = expression.type.bitWidth
            sign = operand[0] if expression.operand.type.isSigned else "2'd0"
            return (sign,) * max(0, width - len(operand)) + operand[-width:]
        if kind == 'Concatenation':
            return tuple(bit for operand in expression.operands for bit in lower(operand, reads, values))
        if kind == 'Replication':
            count = int(expression.count.constant.value)
            payload = lower(expression.concat, reads, values)
            require(count > 0 and count * len(payload) == expression.type.bitWidth,
                    'Use the exact elaborated replication width')
            return payload * count
        if kind == 'UnaryOp':
            operator = str(expression.op).rsplit('.', 1)[-1]
            operand = lower(expression.operand, reads, values)
            if operator == 'BitwiseNot':
                return tuple(expression_wire(f'bit_not({bit})') for bit in operand)
            if operator == 'Minus':
                return arithmetic(("2'd0",) * len(operand), operand, subtract=True)
            require(operator in REDUCTIONS, f'Unsupported unary operator {operator}')
            operation, identity, invert = REDUCTIONS[operator]
            reduced = reduce_bits(operand, operation, identity)
            return (expression_wire(f'bit_not({reduced})') if invert else reduced,)
        if kind == 'BinaryOp':
            operator = str(expression.op).rsplit('.', 1)[-1]
            lhs, rhs = lower(expression.left, reads, values), lower(expression.right, reads, values)
            if operator in {'Add', 'Subtract'}:
                return arithmetic(lhs, rhs, subtract=operator == 'Subtract')
            if operator in SHIFTS:
                return shift(lhs, rhs, operator, expression.left.type.isSigned)
            if operator in RELATIONS:
                signed = expression.left.type.isSigned and expression.right.type.isSigned
                return (relation(lhs, rhs, operator, signed),)
            if operator in {'LogicalAnd', 'LogicalOr'}:
                left, right = (reduce_bits(bits, 'bit_or', "2'd0") for bits in (lhs, rhs))
                operation = 'bit_and' if operator == 'LogicalAnd' else 'bit_or'
                return (expression_wire(f'{operation}({left}, {right})'),)
            if operator in EQUALITIES:
                operation, invert = EQUALITIES[operator]
                terms = [expression_wire(f'{operation}({left}, {right})')
                         for left, right in zip(lhs, rhs, strict=True)]
                result = reduce_bits(terms, 'bit_and', "2'd1")
                return (expression_wire(f'bit_not({result})') if invert else result,)
            operations = {
                'BinaryAnd': 'bit_and', 'BinaryOr': 'bit_or', 'BinaryXor': 'bit_xor',
                'BinaryXnor': 'bit_xor',
            }
            require(operator in operations, f'Unsupported binary operator {operator}')
            operation = operations[operator]
            changed = tuple(expression_wire(f'{operation}({left}, {right})') for left, right in zip(lhs, rhs, strict=True))
            if operator == 'BinaryXnor':
                return tuple(expression_wire(f'bit_not({bit})') for bit in changed)
            return changed
        require(kind == 'ConditionalOp' and len(expression.conditions) == 1 and expression.conditions[0].pattern is None,
                f'Unsupported expression {kind}')
        conditions = lower(expression.conditions[0].expr, reads, values)
        condition = conditions[0] if len(conditions) == 1 else reduce_bits(conditions, 'bit_or', "2'd0")
        lhs, rhs = lower(expression.left, reads, values), lower(expression.right, reads, values)
        return tuple(expression_wire(f'bit_select({condition}, {left}, {right})')
                     for left, right in zip(lhs, rhs, strict=True))

    def merge(select, on_true, on_false):
        require(on_true.keys() == on_false.keys(), 'Every procedural target must be assigned on every path')
        return {bit: expression_wire(f'bit_select({select}, {value}, {on_false[bit]})')
                if value != on_false[bit] else value for bit, value in on_true.items()}

    def execute(statement, values, reads):
        if statement is None or str(statement.kind) == 'StatementKind.Empty':
            return values
        kind = str(statement.kind).rsplit('.', 1)[-1]
        if kind == 'Block':
            require(str(statement.blockKind) == 'StatementBlockKind.Sequential'
                    and statement.blockSymbol is None, 'Use an ordinary sequential statement block')
            return execute(statement.body, values, reads)
        if kind == 'List':
            for child in statement.list:
                values = execute(child, values, reads)
            return values
        if kind == 'Conditional':
            require(str(statement.check) == 'UniquePriorityCheck.None_'
                    and len(statement.conditions) == 1 and statement.conditions[0].pattern is None,
                    'Use an ordinary procedural if statement')
            bits = lower(statement.conditions[0].expr, reads, values)
            truth = reduce_bits(bits, 'bit_or', "2'd0")
            # Procedural if takes the false branch for an unknown condition.
            select = expression_wire(f"bit_case_compare({truth}, 2'd1)")
            on_true = execute(statement.ifTrue, values.copy(), reads)
            on_false = execute(statement.ifFalse, values.copy(), reads)
            return merge(select, on_true, on_false)
        if kind == 'Case':
            require(str(statement.condition) == 'CaseStatementCondition.Normal'
                    and str(statement.check) == 'UniquePriorityCheck.None_',
                    'Use an ordinary procedural case and exact four-state matching')
            selector = lower(statement.expr, reads, values)
            result = execute(statement.defaultCase, values.copy(), reads)
            for item in reversed(statement.items):
                matches = []
                for pattern in item.expressions:
                    key = lower(pattern, reads, values)
                    terms = [expression_wire(f'bit_case_compare({left}, {right})')
                             for left, right in zip(selector, key, strict=True)]
                    matches.append(reduce_bits(terms, 'bit_and', "2'd1"))
                select = reduce_bits(matches, 'bit_or', "2'd0")
                result = merge(select, execute(item.stmt, values.copy(), reads), result)
            return result
        require(kind == 'ExpressionStatement' and str(statement.expr.kind) == 'ExpressionKind.Assignment',
                f'Unsupported combinational statement {kind}')
        assignment = statement.expr
        require(not assignment.isNonBlocking and not assignment.isCompound and assignment.timingControl is None,
                'Use untimed blocking writes in a combinational process')
        targets = selection(assignment.left)
        require(set(targets) <= variables - input_bits and len(set(targets)) == len(targets),
                'Procedural targets must be distinct local variables')
        incoming = lower(assignment.right, reads, values)
        values.update(zip(targets, incoming, strict=True))
        if str(assignment.left.kind) == 'ExpressionKind.NamedValue':
            name = assignment.left.symbol.name
            if interface.get(name, (None, 0))[0] == 'output':
                span = assignment.right.sourceRange
                output_assignments.append((name, span.start.offset, span.end.offset))
        return values

    tree = sv.syntax.SyntaxTree.fromText(raw)
    compilation = sv.ast.Compilation()
    compilation.addSyntaxTree(tree)
    root, = compilation.getRoot().topInstances
    require(str(tree.root.kind) == 'SyntaxKind.ModuleDeclaration' and root.name == top
            and str(root.definition.unconnectedDrive) == 'UnconnectedDrive.None_'
            and not any(diag.isError() for diag in (*tree.diagnostics, *compilation.getAllDiagnostics())),
            'The exact standalone top and ordinary Verilog net contract must elaborate')
    nets, interface, expressions = {}, {}, []
    variables, output_assignments = set(), []
    drivers, dependencies = defaultdict(list), defaultdict(set)
    items = tuple(active_items(root.body))
    gather()
    input_bits = {bit for name, (direction, _) in interface.items() if direction == 'input' for bit in nets[name]}
    for symbol in items:
        kind = str(symbol.kind)
        reads = set()
        if kind == 'SymbolKind.ProceduralBlock':
            body = symbol.body
            process = str(symbol.procedureKind)
            if process == 'ProceduralBlockKind.Always':
                require(str(body.kind) == 'StatementKind.Timed'
                        and str(body.timing.kind) == 'TimingControlKind.ImplicitEvent',
                        'Use a combinational always @* sensitivity list')
                body = body.stmt
            else:
                require(process == 'ProceduralBlockKind.AlwaysComb', 'Use an always_comb process')
            values = execute(body, {}, reads).items()
            if process == 'ProceduralBlockKind.Always':
                require(reads, 'An always @* process needs an external dependency to trigger')
        elif kind == 'SymbolKind.ContinuousAssign':
            require(symbol.delay is None and ordinary_drive(symbol) and symbol.assignment.timingControl is None,
                    'No additional delay or drive strengths are supported')
            targets = selection(symbol.assignment.left)
            incoming = lower(symbol.assignment.right, reads, {})
            values = zip(targets, incoming, strict=True)
        else:
            continue
        for dst, value in values:
            require(dst not in input_bits, 'Original inputs remain read-only')
            require(dst not in variables or not drivers[dst], 'Combinational variables need exactly one writer')
            dependencies[dst].update(reads)
            drivers[dst].append(value)
    require(set(drivers) | input_bits == {bit for bits in nets.values() for bit in bits},
            'Every local bit and output must have a source driver')
    ready, pending, order = set(input_bits), dict(dependencies), []
    while pending:
        layer = [bit for bit, reads in pending.items() if reads <= ready]
        require(layer, 'Feedback or undefined dependency in a continuous driver')
        for bit in layer:
            ready.add(bit)
            order.append(bit)
            del pending[bit]
    return Projection(interface, nets, dict(drivers), tuple(expressions), tuple(order), tuple(output_assignments))
