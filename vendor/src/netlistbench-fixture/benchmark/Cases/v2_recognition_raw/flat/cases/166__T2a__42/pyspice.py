from PySpice.Spice.Netlist import Circuit

circuit = Circuit('166')

circuit.R('0', 'vout1', 'vss', '2.7k')
circuit.C('0', 'vout1', 'vss', '5p')
circuit.M('0', 'net9', 'vin1', 'vss', 'vss', 'nmos', l='130n', w='960n')
circuit.M('2', 'vout1', 'net9', 'vdd', 'vdd', 'pmos', l='1u', w='7.68u')
circuit.M('1', 'net9', 'net9', 'vdd', 'vdd', 'pmos', l='250n', w='7.68u')

