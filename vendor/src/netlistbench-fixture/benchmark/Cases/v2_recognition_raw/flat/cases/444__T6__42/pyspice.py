from PySpice.Spice.Netlist import Circuit

circuit = Circuit('444')

circuit.R('1', 'vdd', 'vout2', '820')
circuit.R('0', 'vdd', 'vout1', '820')
circuit.M('2', 'vout2', 'vin2', 'net3', 'net13', 'nmos', l='250n', w='3.84u')
circuit.M('3', 'vout1', 'vin1', 'net3', 'net13', 'nmos', l='180n', w='720n')
circuit.M('1', 'ib1', 'ib1', 'net13', 'net13', 'nmos', l='250n', w='3.84u')
circuit.M('0', 'net3', 'ib1', 'net13', 'net13', 'nmos', l='360n', w='3.84u')
circuit.L('0', 'vss', 'net13', '22n')

