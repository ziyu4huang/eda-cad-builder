from PySpice.Spice.Netlist import Circuit

circuit = Circuit('453')

circuit.M('2', 'net3', 'vb1', 'vdd', 'vdd', 'pmos', l='180n', w='720n')
circuit.M('0', 'net3', 'net3', 'vdd', 'vdd', 'pmos', l='130n', w='5.76u')
circuit.M('1', 'vout1', 'vb1', 'vin1', 'vss', 'nmos', l='180n', w='7.68u')
circuit.R('0', 'net3', 'vout1', '6.8k')

