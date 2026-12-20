from PySpice.Spice.Netlist import Circuit

circuit = Circuit('198')

circuit.M('0', 'vout1', 'vin1', 'net5', 'vss', 'nmos', l='130n', w='7.68u')
circuit.R('2', 'vout1', 'net5', '150')
circuit.R('1', 'net5', 'vss', '4.7k')
circuit.R('0', 'vdd', 'vout1', '560')

