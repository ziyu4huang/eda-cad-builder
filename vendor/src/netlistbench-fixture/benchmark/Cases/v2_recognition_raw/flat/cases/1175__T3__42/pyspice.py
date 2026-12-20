from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1175')

circuit.M('1', 'vout1', 'vout2', 'vdd', 'vdd', 'pmos', l='1u', w='360n')
circuit.M('0', 'vout2', 'vout1', 'vdd', 'vdd', 'pmos', l='1u', w='5.76u')
circuit.L('1', 'net18', 'vout1', '3.3n')
circuit.L('0', 'vout2', 'net18', '68n')
circuit.C('1', 'vcont1', 'vout1', '100f')
circuit.C('0', 'vcont1', 'vout2', '2p')
circuit.M('4', 'net9', 'vb1', 'vss', 'vss', 'nmos', l='360n', w='5.76u')
circuit.M('3', 'vout1', 'vout2', 'net9', 'vss', 'nmos', l='250n', w='720n')
circuit.M('2', 'vout2', 'vout1', 'net9', 'vss', 'nmos', l='1u', w='720n')

