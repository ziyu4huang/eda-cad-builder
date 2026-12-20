from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1162')

circuit.M('1', 'net15', 'net14', 'vss', 'vss', 'nmos', l='720n', w='2.88u')
circuit.L('2', 'net12', 'net15', '15n')
circuit.L('1', 'net14', 'net16', '33n')
circuit.L('0', 'net16', 'net15', '6.8n')
circuit.C('3', 'net12', 'net14', '100f')
circuit.C('2', 'net12', 'net15', '1p')
circuit.C('1', 'net14', 'net16', '20f')
circuit.C('0', 'net16', 'net15', '1p')
circuit.M('0', 'net16', 'net12', 'vdd', 'vdd', 'pmos', l='130n', w='1.44u')

