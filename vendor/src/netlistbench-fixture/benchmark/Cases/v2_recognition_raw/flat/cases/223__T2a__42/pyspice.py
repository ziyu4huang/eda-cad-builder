from PySpice.Spice.Netlist import Circuit

circuit = Circuit('223')

circuit.R('0', 'net2', 'vout1', '12k')
circuit.R('1', 'net2', 'vdd', '33k')
circuit.C('0', 'vout1', 'vss', '500f')
circuit.M('2', 'net2', 'vin1', 'vss', 'vss', 'nmos', l='500n', w='3.84u')

