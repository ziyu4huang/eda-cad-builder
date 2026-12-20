from PySpice.Spice.Netlist import Circuit

circuit = Circuit('343')

circuit.M('0', 'vout1', 'vb1', 'vss', 'vss', 'nmos', l='1u', w='480n')
circuit.C('2', 'vout1', 'vss', '2p')
circuit.C('1', 'vout1', 'net014', '1p')
circuit.C('0', 'vdd', 'vin1', '5p')
circuit.M('1', 'vout1', 'vin1', 'vdd', 'vdd', 'pmos', l='130n', w='1.44u')
circuit.M('3', 'net03', 'net03', 'vdd', 'vdd', 'pmos', l='180n', w='2.88u')
circuit.M('4', 'ib1', 'ib1', 'net03', 'vdd', 'pmos', l='360n', w='7.68u')
circuit.M('2', 'net014', 'ib1', 'vin1', 'vdd', 'pmos', l='500n', w='1.92u')

