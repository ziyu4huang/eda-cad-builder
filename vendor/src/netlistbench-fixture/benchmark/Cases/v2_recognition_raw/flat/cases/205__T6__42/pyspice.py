from PySpice.Spice.Netlist import Circuit

circuit = Circuit('205')

circuit.M('1', 'net04', 'vin1', 'vss', 'vss', 'nmos', l='250n', w='3.84u')
circuit.M('0', 'vout1', 'vb2', 'net04', 'vss', 'nmos', l='250n', w='360n')
circuit.M('2', 'net04', 'vb1', 'vdd', 'vdd', 'pmos', l='1u', w='3.84u')
circuit.R('0', 'vdd', 'vout1', '180')

