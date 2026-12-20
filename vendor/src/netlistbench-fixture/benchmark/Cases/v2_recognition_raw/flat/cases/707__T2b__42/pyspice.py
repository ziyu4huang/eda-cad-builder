from PySpice.Spice.Netlist import Circuit

circuit = Circuit('707')

circuit.C('0', 'net013', 'vout1', '2p')
circuit.M('0', 'net013', 'vb2', 'vin1', 'vss', 'nmos', l='1u', w='3.84u')
circuit.M('18', 'vout1', 'vin1', 'vss', 'vss', 'nmos', l='360n', w='720n')
circuit.M('17', 'vout1', 'vb1', 'vdd', 'vdd', 'pmos', l='720n', w='1.92u')

