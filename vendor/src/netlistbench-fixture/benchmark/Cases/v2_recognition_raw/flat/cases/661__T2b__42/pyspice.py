from PySpice.Spice.Netlist import Circuit

circuit = Circuit('661')

circuit.M('5', 'vdd', 'ib2', 'net012', 'vss', 'nmos', l='250n', w='360n')
circuit.M('4', 'ib2', 'net16', 'vss', 'vss', 'nmos', l='360n', w='720n')
circuit.M('2', 'net18', 'net18', 'vss', 'vss', 'nmos', l='360n', w='960n')
circuit.M('3', 'net16', 'net18', 'vss', 'vss', 'nmos', l='250n', w='480n')
circuit.M('1', 'net18', 'vout1', 'ib1', 'vdd', 'pmos', l='130n', w='480n')
circuit.M('0', 'net16', 'vin1', 'ib1', 'vdd', 'pmos', l='360n', w='5.76u')
circuit.R('1', 'net012', 'vout1', '1.5k')
circuit.C('0', 'vout1', 'vss', '5p')

