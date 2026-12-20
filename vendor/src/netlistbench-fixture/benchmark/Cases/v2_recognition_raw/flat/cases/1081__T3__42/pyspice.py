from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1081')

circuit.M('1', 'net16', 'net6', 'net15', 'vss', 'nmos', l='250n', w='1.44u')
circuit.M('0', 'vout1', 'vb1', 'net16', 'vss', 'nmos', l='500n', w='5.76u')
circuit.L('4', 'vin1', 'net6', '1n')
circuit.L('3', 'net12', 'vss', '33n')
circuit.L('2', 'net15', 'net12', '1n')
circuit.L('1', 'vdd', 'vb1', '22n')
circuit.L('0', 'vb1', 'vout1', '6.8n')
circuit.C('0', 'net6', 'net12', '10f')

