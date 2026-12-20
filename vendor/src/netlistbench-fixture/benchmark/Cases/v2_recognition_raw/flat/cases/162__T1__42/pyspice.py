from PySpice.Spice.Netlist import Circuit

circuit = Circuit('162')

circuit.C('0', 'vout1', 'vss', '1p')
circuit.M('1', 'vdd', 'vout1', 'vout1', 'vss', 'nmos', l='500n', w='480n')
circuit.M('0', 'vout1', 'vin1', 'vss', 'vss', 'nmos', l='180n', w='960n')
circuit.R('0', 'vdd', 'vout1', '15k')

