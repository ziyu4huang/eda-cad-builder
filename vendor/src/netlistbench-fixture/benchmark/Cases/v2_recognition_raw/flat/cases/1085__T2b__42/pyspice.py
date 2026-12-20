from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1085')

circuit.M('4', 'net38', 'vb1', 'vdd', 'vdd', 'pmos', l='180n', w='3.84u')
circuit.M('3', 'net38', 'net37', 'vdd', 'vdd', 'pmos', l='130n', w='1.44u')
circuit.M('2', 'net37', 'net37', 'vdd', 'vdd', 'pmos', l='360n', w='720n')
circuit.R('0', 'vdd', 'net33', '100k')
circuit.R('2', 'net34', 'vss', '82k')
circuit.M('5', 'net33', 'net34', 'vss', 'vss', 'nmos', l='180n', w='5.76u')
circuit.M('0', 'net37', 'net33', 'net34', 'vss', 'nmos', l='130n', w='960n')
circuit.M('1', 'net38', 'net34', 'vss', 'vss', 'nmos', l='1u', w='5.76u')
circuit.L('2', 'net38', 'vout1', '22n')
circuit.L('1', 'vin1', 'net33', '3.3n')

