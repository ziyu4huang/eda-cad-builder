from PySpice.Spice.Netlist import Circuit

circuit = Circuit('521')

circuit.M('3', 'vout1', 'vin1', 'ib1', 'vss', 'nmos', l='720n', w='5.76u')
circuit.M('5', 'vout2', 'vin2', 'ib1', 'vss', 'nmos', l='720n', w='1.44u')
circuit.R('2', 'vdd', 'vout1', '100')
circuit.R('3', 'vdd', 'vout2', '820')
circuit.L('2', 'vdd', 'vout1', '2n')
circuit.L('3', 'vdd', 'vout2', '10n')
circuit.C('1', 'vdd', 'vout2', '500f')
circuit.C('0', 'vdd', 'vout1', '100f')

