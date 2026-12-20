from PySpice.Spice.Netlist import Circuit

circuit = Circuit('413')

circuit.M('1', 'vout1', 'net32', 'vss', 'vss', 'nmos', l='360n', w='360n')
circuit.M('0', 'net32', 'vout1', 'vss', 'vss', 'nmos', l='1u', w='7.68u')
circuit.R('1', 'vdd', 'vout1', '1.5k')
circuit.R('0', 'vdd', 'net32', '820')
circuit.C('1', 'vdd', 'vout1', '100f')
circuit.C('0', 'vdd', 'net32', '50f')
circuit.L('1', 'vdd', 'vout1', '22n')
circuit.L('0', 'vdd', 'net32', '3.3n')

