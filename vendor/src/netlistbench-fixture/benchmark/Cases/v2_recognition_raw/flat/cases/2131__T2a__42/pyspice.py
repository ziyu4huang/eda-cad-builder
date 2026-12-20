from PySpice.Spice.Netlist import Circuit

circuit = Circuit('2131')

circuit.M('0', 'vout1', 'net12', 'vss', 'vss', 'nmos', l='360n', w='960n')
circuit.M('1', 'net12', 'net12', 'vss', 'vss', 'nmos', l='360n', w='3.84u')
circuit.M('2', 'vout1', 'vin2', 'net10', 'net14', 'pmos', l='130n', w='2.88u')
circuit.M('3', 'net12', 'vin1', 'net10', 'net14', 'pmos', l='130n', w='480n')
circuit.M('4', 'net10', 'net1004', 'vdd', 'vdd', 'pmos', l='130n', w='7.68u')
circuit.M('5', 'net1004', 'vb1', 'vss', 'vss', 'nmos', l='360n', w='7.68u')
circuit.M('6', 'vb1', 'vb1', 'vss', 'vss', 'nmos', l='1u', w='960n')
circuit.M('7', 'neta', 'net1007', 'vss', 'vss', 'nmos', l='1u', w='480n')
circuit.M('8', 'net1004', 'net1004', 'vdd', 'vdd', 'pmos', l='360n', w='720n')
circuit.M('9', 'vb1', 'neta', 'vdd', 'vdd', 'pmos', l='130n', w='360n')
circuit.M('10', 'neta', 'neta', 'vdd', 'vdd', 'pmos', l='720n', w='2.88u')
circuit.R('0', 'vdd', 'net1007', '100')
circuit.M('11', 'net1007', 'net1007', 'vss', 'vss', 'nmos', l='130n', w='720n')

