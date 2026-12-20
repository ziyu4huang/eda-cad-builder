from PySpice.Spice.Netlist import Circuit

circuit = Circuit('278')

circuit.R('1', 'net17', 'vout1', '22k')
circuit.R('0', 'vin1', 'net17', '47k')
circuit.M('1', 'vout1', 'net17', 'vdd', 'vdd', 'pmos', l='360n', w='480n')
circuit.M('0', 'vout1', 'net17', 'vss', 'vss', 'nmos', l='250n', w='5.76u')

