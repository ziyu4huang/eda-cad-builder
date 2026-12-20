from PySpice.Spice.Netlist import Circuit

circuit = Circuit('484')

circuit.L('0', 'vdd', 'vout2', '3.3n')
circuit.L('1', 'net013', 'vss', '4.7n')
circuit.L('3', 'vdd', 'vout1', '3.3n')
circuit.L('2', 'net011', 'vss', '1n')
circuit.M('0', 'net012', 'vin2', 'net013', 'vss', 'nmos', l='360n', w='1.44u')
circuit.M('3', 'vout1', 'vdd', 'net010', 'vss', 'nmos', l='360n', w='2.88u')
circuit.M('1', 'net010', 'vin1', 'net011', 'vss', 'nmos', l='1u', w='5.76u')
circuit.M('2', 'vout2', 'vdd', 'net012', 'vss', 'nmos', l='1u', w='360n')

