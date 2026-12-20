from PySpice.Spice.Netlist import Circuit

circuit = Circuit('170')

circuit.M('1', 'vdd', 'vout1', 'ib1', 'vss', 'nmos', l='500n', w='2.88u')
circuit.M('0', 'vout1', 'ib1', 'vss', 'vss', 'nmos', l='720n', w='360n')
circuit.R('1', 'vdd', 'vout1', '180')
circuit.R('0', 'vin1', 'ib1', '3.9k')

