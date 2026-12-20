from PySpice.Spice.Netlist import Circuit

circuit = Circuit('708')

circuit.C('0', 'net026', 'vout1', '500f')
circuit.M('3', 'net3', 'net3', 'net021', 'vss', 'nmos', l='180n', w='2.88u')
circuit.M('2', 'net021', 'net021', 'vss', 'vss', 'nmos', l='360n', w='960n')
circuit.M('18', 'vout1', 'vb2', 'vss', 'vss', 'nmos', l='130n', w='7.68u')
circuit.M('0', 'net026', 'net3', 'vb2', 'vss', 'nmos', l='130n', w='360n')
circuit.M('1', 'net3', 'vb1', 'vdd', 'vdd', 'pmos', l='500n', w='1.44u')
circuit.M('17', 'vout1', 'vb1', 'vdd', 'vdd', 'pmos', l='250n', w='1.92u')

