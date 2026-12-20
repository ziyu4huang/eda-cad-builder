from PySpice.Spice.Netlist import Circuit

circuit = Circuit('179')

circuit.M('2', 'vout1', 'net6', 'vdd', 'vdd', 'pmos', l='360n', w='960n')
circuit.R('0', 'vb1', 'net7', '270')
circuit.R('1', 'net6', 'vout1', '39k')
circuit.M('0', 'net11', 'vin1', 'vss', 'vss', 'nmos', l='500n', w='1.44u')
circuit.M('1', 'vout1', 'net7', 'net11', 'vss', 'nmos', l='1u', w='960n')
circuit.C('1', 'vss', 'net6', '500f')
circuit.C('0', 'net7', 'vout1', '5p')

